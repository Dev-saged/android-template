import 'dart:convert';
import 'dart:io';

import 'package:app/update/update_checker.dart';
import 'package:app/update/update_installer.dart';
import 'package:app/update/update_manager.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeInstaller implements UpdateInstaller {
  FakeInstaller(this.root);
  final Directory root;
  bool allowed = true;
  bool valid = true;
  final installed = <String>[];
  late void Function(bool, String) ended;

  @override
  void listen(void Function(bool aborted, String message) onEnded) => ended = onEnded;
  @override
  Future<String> dir() async => root.path;
  @override
  Future<bool> canInstall() async => allowed;
  @override
  Future<bool> openSettings() async => true;
  @override
  Future<bool> verify(String path, String sha256) async => valid && File(path).existsSync();
  @override
  Future<void> install(String path) async => installed.add(path);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = null;

  final bytes = List<int>.generate(200000, (i) => i % 251);
  late Directory root;
  late HttpServer server;
  late FakeInstaller installer;
  late List<String?> ranges;
  late int dropFirst;

  setUp(() async {
    HttpOverrides.global = null;
    root = Directory.systemTemp.createTempSync('upd');
    installer = FakeInstaller(root);
    ranges = [];
    dropFirst = 0;
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((req) async {
      final range = req.headers.value('range');
      ranges.add(range);
      final from = range == null ? 0 : int.parse(range.split('=')[1].replaceAll('-', ''));
      final res = req.response;
      if (from >= bytes.length) {
        res.statusCode = 416;
        return res.close();
      }
      if (range != null) res.statusCode = 206;
      if (dropFirst-- > 0) {
        final socket = await res.detachSocket(writeHeaders: false);
        socket.write('HTTP/1.1 ${range == null ? 200 : 206} OK\r\ncontent-length: ${bytes.length - from}\r\n\r\n');
        socket.add(bytes.sublist(from, from + 50000));
        await socket.flush();
        return socket.destroy();
      }
      res.contentLength = bytes.length - from;
      res.add(bytes.sublist(from));
      await res.close();
    });
  });

  tearDown(() async {
    await server.close(force: true);
    root.deleteSync(recursive: true);
  });

  UpdateManager manager({int current = 1, bool offline = false}) => UpdateManager(
        checker: UpdateChecker(
          currentCode: current,
          fetch: (_) async =>
              offline ? throw const SocketException('offline') : jsonEncode({'version': '0.2.0', 'code': 12, 'notes': ''}),
        ),
        installer: installer,
        retryDelay: Duration.zero,
      );

  Future<UpdateManager> ready({int current = 1}) async {
    final m = manager(current: current);
    await m.start();
    m.info = UpdateInfo(version: '0.2.0', code: 12, apkUrl: 'http://127.0.0.1:${server.port}/a.apk', notes: '');
    return m;
  }

  File apk() => File('${root.path}/v0.2.0-12.apk');

  test('downloads, verifies and hands the file to the installer', () async {
    final m = await ready();
    expect(m.stage, UpdateStage.available);
    await m.download();
    expect(m.stage, UpdateStage.installing);
    expect(apk().readAsBytesSync(), bytes);
    expect(installer.installed, [apk().path]);
  });

  test('a dropped connection resumes from the saved part', () async {
    dropFirst = 2;
    final m = await ready();
    await m.download();
    expect(ranges, [null, 'bytes=50000-', 'bytes=100000-']);
    expect(apk().readAsBytesSync(), bytes);
  });

  test('gives up after several drops, keeps the part, then continues', () async {
    final m = await ready();
    await server.close(force: true);
    File('${apk().path}.part').writeAsBytesSync(bytes.sublist(0, 1000));
    await m.download();
    expect(m.stage, UpdateStage.failed);
    expect(File('${apk().path}.part').lengthSync(), 1000);
  });

  test('a complete saved part is not downloaded again', () async {
    final m = await ready();
    File('${apk().path}.part').writeAsBytesSync(bytes);
    await m.download();
    expect(m.stage, UpdateStage.installing);
  });

  test('an invalid file is deleted and never installed', () async {
    installer.valid = false;
    final m = await ready();
    await m.download();
    expect(m.stage, UpdateStage.failed);
    expect(root.listSync(), isEmpty);
    expect(installer.installed, isEmpty);
  });

  test('missing permission asks once, then installs on return', () async {
    installer.allowed = false;
    final m = await ready();
    await m.download();
    expect(m.stage, UpdateStage.permission);
    await m.resumed();
    expect(m.stage, UpdateStage.permission);
    installer.allowed = true;
    await m.resumed();
    expect(m.stage, UpdateStage.installing);
  });

  test('cancelled install stays ready, refused install deletes the file', () async {
    final m = await ready();
    await m.download();
    installer.ended(true, '3');
    await pumpEventQueue();
    expect(m.stage, UpdateStage.ready);
    expect(apk().existsSync(), isTrue);
    installer.ended(false, '4 conflict');
    await pumpEventQueue();
    expect(m.stage, UpdateStage.failed);
    expect(apk().existsSync(), isFalse);
  });

  test('after the update the file is deleted at the next start', () async {
    apk().writeAsBytesSync(bytes);
    File('${root.path}/v0.1.0-5.apk.part').writeAsBytesSync([1]);
    final m = manager(current: 12);
    await m.start();
    expect(m.stage, UpdateStage.idle);
    expect(root.listSync(), isEmpty);
  });

  test('a downloaded version is offered even when offline', () async {
    apk().writeAsBytesSync(bytes);
    final m = manager(offline: true);
    await m.start();
    expect(m.stage, UpdateStage.ready);
    expect(m.info!.version, '0.2.0');
  });

  test('cancel stops the download without an error', () async {
    final m = await ready();
    final running = m.download();
    m.cancel();
    await running;
    expect(m.stage, UpdateStage.available);
    expect(installer.installed, isEmpty);
  });
}
