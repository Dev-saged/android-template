import 'package:app/update/update_checker.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const json = '{"version":"0.2.0","code":12,"apk":"Demo-v0.2.0.apk","notes":"ملاحظات"}';

  test('newer code returns update with release url', () {
    final u = UpdateChecker.parse(json, 11, 'Dev-saged/Demo');
    expect(u, isNotNull);
    expect(u!.version, '0.2.0');
    expect(u.apkUrl, 'https://github.com/Dev-saged/Demo/releases/download/v0.2.0/Demo-v0.2.0.apk');
  });

  test('same or older code returns null', () {
    expect(UpdateChecker.parse(json, 12, 'Dev-saged/Demo'), isNull);
    expect(UpdateChecker.parse(json, 99, 'Dev-saged/Demo'), isNull);
  });

  test('malformed json throws inside parse but check() swallows it', () async {
    final c = UpdateChecker(currentCode: 1, fetch: (_) async => 'not json');
    expect(await c.check(), isNull);
  });

  test('network failure gives null', () async {
    final c = UpdateChecker(currentCode: 1, fetch: (_) async => throw Exception('offline'));
    expect(await c.check(), isNull);
  });

  test('wrong shape gives null', () {
    expect(UpdateChecker.parse('[1,2]', 0, 'a/b'), isNull);
    expect(UpdateChecker.parse('{"version":1,"code":"x"}', 0, 'a/b'), isNull);
  });
}
