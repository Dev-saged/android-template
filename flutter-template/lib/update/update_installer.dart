import 'package:flutter/services.dart';

/// واجهة الجزء الأصلي من التحديث (native/android/UpdateChannel.kt).
class UpdateInstaller {
  UpdateInstaller();

  static const channel = MethodChannel('app/update');

  /// تُستدعى إن لم يكتمل التثبيت: أُلغي من المستخدم أو فشل بسبب.
  void listen(void Function(bool aborted, String message) onEnded) {
    channel.setMethodCallHandler((call) async {
      if (call.method != 'ended') return;
      final args = call.arguments as Map<Object?, Object?>;
      onEnded(args['aborted'] == true, '${args['message'] ?? ''}');
    });
  }

  Future<String> dir() async => (await channel.invokeMethod<String>('dir'))!;
  Future<bool> canInstall() async => await channel.invokeMethod<bool>('canInstall') ?? false;
  Future<bool> openSettings() async => await channel.invokeMethod<bool>('openSettings') ?? false;
  Future<bool> verify(String path, String sha256) async =>
      await channel.invokeMethod<bool>('verify', {'path': path, 'sha256': sha256}) ?? false;
  Future<void> install(String path) => channel.invokeMethod<bool>('install', {'path': path});
}
