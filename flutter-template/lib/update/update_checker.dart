import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../config/brand_config.dart';

/// رقم البناء يُمرَّر وقت البناء: --dart-define=VERSION_CODE=n
const int currentVersionCode = int.fromEnvironment('VERSION_CODE', defaultValue: 0);

class UpdateInfo {
  const UpdateInfo({required this.version, required this.code, required this.apkUrl, required this.notes, this.sha256 = ''});

  final String version;
  final int code;
  final String apkUrl;
  final String notes;
  final String sha256;
}

/// يقرأ version.json من آخر Release (يرفعه build.yml) ويقارن رقم البناء. أي فشل = لا تحديث، بلا انهيار.
class UpdateChecker {
  const UpdateChecker({this.currentCode = currentVersionCode, this.fetch = _fetch});

  final int currentCode;
  final Future<String> Function(Uri url) fetch;

  static Uri get _jsonUrl =>
      Uri.parse('https://github.com/${BrandConfig.githubRepo}/releases/latest/download/version.json');

  Future<UpdateInfo?> check() async {
    try {
      final body = await fetch(_jsonUrl).timeout(const Duration(seconds: 8));
      return parse(body, currentCode, BrandConfig.githubRepo);
    } catch (_) {
      return null;
    }
  }

  static UpdateInfo? parse(String body, int currentCode, String repo) {
    final json = jsonDecode(body);
    if (json is! Map<String, dynamic>) return null;
    final code = json['code'];
    final version = json['version'];
    if (code is! int || version is! String || code <= currentCode) return null;
    final apk = json['apk'];
    final tag = 'v$version';
    final file = apk is String && apk.isNotEmpty ? apk : '${repo.split('/').last}-$tag.apk';
    final notes = json['notes'];
    final sha = json['sha256'];
    return UpdateInfo(
      version: version,
      code: code,
      apkUrl: 'https://github.com/$repo/releases/download/$tag/$file',
      notes: notes is String ? notes : '',
      sha256: sha is String ? sha : '',
    );
  }

  static Future<String> _fetch(Uri url) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
    try {
      final req = await client.getUrl(url);
      final res = await req.close();
      if (res.statusCode != 200) throw HttpException('status ${res.statusCode}');
      return await res.transform(utf8.decoder).join();
    } finally {
      client.close(force: true);
    }
  }
}
