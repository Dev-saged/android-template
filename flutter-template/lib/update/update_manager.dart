import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'update_checker.dart';
import 'update_installer.dart';

enum UpdateStage { idle, available, downloading, ready, permission, installing, failed }

/// التحديث كاملاً: تنزيل يُستأنف بعد انقطاع النت، فحص الملف، التثبيت، ثم حذف الملف.
class UpdateManager extends ChangeNotifier {
  UpdateManager({
    this.checker = const UpdateChecker(),
    UpdateInstaller? installer,
    this.retryDelay = const Duration(seconds: 3),
  }) : _installer = installer ?? UpdateInstaller() {
    _installer.listen(_installEnded);
  }

  final UpdateChecker checker;
  final UpdateInstaller _installer;
  final Duration retryDelay;

  static const _attempts = 4;
  static final _name = RegExp(r'^v(.+)-(\d+)\.apk(\.part)?$');

  UpdateStage stage = UpdateStage.idle;
  UpdateInfo? info;
  double progress = 0;
  String error = '';

  HttpClient? _client;
  int _run = 0;
  bool _disposed = false;

  void _set(UpdateStage next, {String error = ''}) {
    if (_disposed) return;
    stage = next;
    this.error = error;
    notifyListeners();
  }

  /// عند فتح التطبيق: يحذف ملفات النسخ المثبّتة، ويعرض نسخة نُزّلت سابقاً حتى بلا إنترنت.
  Future<void> start() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    final saved = await _cleanUp();
    final found = await checker.check();
    if (_disposed) return;
    if (found != null) {
      info = found;
      await _cleanUp(keep: found.code);
      final file = await _file(found);
      _set(file != null && file.existsSync() && await _valid(file, found) ? UpdateStage.ready : UpdateStage.available);
    } else if (saved != null) {
      info = saved;
      _set(UpdateStage.ready);
    }
  }

  Future<UpdateInfo?> _cleanUp({int? keep}) async {
    UpdateInfo? saved;
    try {
      for (final f in Directory(await _installer.dir()).listSync().whereType<File>()) {
        final m = _name.firstMatch(f.uri.pathSegments.last);
        final code = m == null ? 0 : int.parse(m.group(2)!);
        if (code <= checker.currentCode || (keep != null && code != keep)) {
          f.deleteSync();
        } else if (m!.group(3) == null && code > (saved?.code ?? 0)) {
          final candidate = UpdateInfo(version: m.group(1)!, code: code, apkUrl: '', notes: '');
          if (await _valid(f, candidate)) saved = candidate;
        }
      }
    } catch (_) {
      return saved;
    }
    return saved;
  }

  Future<File?> _file(UpdateInfo i) async {
    try {
      return File('${await _installer.dir()}/v${i.version}-${i.code}.apk');
    } catch (_) {
      return null;
    }
  }

  Future<bool> _valid(File f, UpdateInfo i) async {
    try {
      return await _installer.verify(f.path, i.sha256);
    } catch (_) {
      return false;
    }
  }

  Future<void> download() async {
    final i = info;
    if (i == null || stage == UpdateStage.downloading) return;
    if (i.apkUrl.isEmpty) return start();
    final run = ++_run;
    bool stopped() => _disposed || run != _run;
    progress = 0;
    _set(UpdateStage.downloading);
    final file = await _file(i);
    if (file == null) return _set(UpdateStage.failed, error: 'التثبيت من داخل التطبيق غير متاح على هذا الجهاز');
    final part = File('${file.path}.part');
    for (var n = 1; ; n++) {
      try {
        await _fetch(Uri.parse(i.apkUrl), part, stopped);
        break;
      } catch (e) {
        if (stopped()) return;
        final full = e is FileSystemException && e.osError?.errorCode == 28;
        if (full) {
          if (part.existsSync()) part.deleteSync();
          return _set(UpdateStage.failed, error: 'لا توجد مساحة كافية على الجهاز');
        }
        if (n == _attempts) return _set(UpdateStage.failed, error: 'انقطع الاتصال، وسيُكمل من حيث توقف');
        await Future<void>.delayed(retryDelay * n);
        if (stopped()) return;
      }
    }
    if (stopped()) return;
    if (!await _valid(part, i)) {
      if (part.existsSync()) part.deleteSync();
      return _set(UpdateStage.failed, error: 'الملف غير سليم، أعد التنزيل');
    }
    part.renameSync(file.path);
    _set(UpdateStage.ready);
    await install();
  }

  Future<void> _fetch(Uri url, File part, bool Function() stopped) async {
    final client = _client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      var done = part.existsSync() ? part.lengthSync() : 0;
      final req = await client.getUrl(url);
      if (done > 0) req.headers.set(HttpHeaders.rangeHeader, 'bytes=$done-');
      final res = await req.close().timeout(const Duration(seconds: 30));
      // 416: الجزء المحفوظ كامل أصلاً، والفحص بعده يقرر سلامته.
      if (res.statusCode == HttpStatus.requestedRangeNotSatisfiable) return;
      final resumed = res.statusCode == HttpStatus.partialContent;
      if (!resumed && res.statusCode != HttpStatus.ok) throw HttpException('HTTP ${res.statusCode}');
      if (!resumed) done = 0;
      final total = res.contentLength > 0 ? done + res.contentLength : 0;
      final out = part.openSync(mode: resumed ? FileMode.append : FileMode.write);
      try {
        await for (final chunk in res.timeout(const Duration(seconds: 30))) {
          out.writeFromSync(chunk);
          done += chunk.length;
          final next = total > 0 ? done / total : 0.0;
          if (next - progress >= 0.01 || next < progress) {
            progress = next;
            if (!stopped()) notifyListeners();
          }
        }
      } finally {
        out.closeSync();
      }
      if (total > 0 && done != total) throw const HttpException('incomplete');
    } finally {
      client.close(force: true);
    }
  }

  void cancel() {
    if (stage != UpdateStage.downloading) return;
    _run++;
    _client?.close(force: true);
    _set(UpdateStage.available);
  }

  Future<void> install() async {
    final i = info;
    if (i == null) return;
    try {
      if (!await _installer.canInstall()) return _set(UpdateStage.permission);
      final file = (await _file(i))!;
      if (!await _valid(file, i)) {
        if (file.existsSync()) file.deleteSync();
        return _set(UpdateStage.failed, error: 'الملف غير سليم، أعد التنزيل');
      }
      _set(UpdateStage.installing);
      await _installer.install(file.path);
    } catch (_) {
      _set(UpdateStage.failed, error: 'تعذّر فتح مثبّت النظام');
    }
  }

  Future<void> openSettings() => _installer.openSettings();

  /// العودة من إعدادات الإذن تُكمل التثبيت وحدها، والعودة من شاشة التأكيد تُعيد زر التثبيت.
  Future<void> resumed() async {
    if (stage == UpdateStage.permission) {
      if (await _installer.canInstall()) await install();
    } else if (stage == UpdateStage.installing) {
      _set(UpdateStage.ready);
    }
  }

  Future<void> _installEnded(bool aborted, String message) async {
    final i = info;
    if (aborted || i == null) return _set(UpdateStage.ready);
    final file = await _file(i);
    if (file != null && file.existsSync()) file.deleteSync();
    _set(UpdateStage.failed, error: 'رفض النظام التثبيت ($message)');
  }

  @override
  void dispose() {
    _disposed = true;
    _client?.close(force: true);
    super.dispose();
  }
}
