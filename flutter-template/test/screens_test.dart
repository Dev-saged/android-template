import 'dart:io';
import 'dart:ui' as ui;

import 'package:app/app.dart';
import 'package:app/config/app_theme.dart';
import 'package:app/config/brand_config.dart';
import 'package:app/update/update_banner.dart';
import 'package:app/update/update_checker.dart';
import 'package:app/update/update_manager.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// صور كل شاشة في build/screens (فاتح وداكن وخط كبير)، ينشرها CI في فرع screens.
/// شاشة جديدة = سطر في [screens]: الاسم وما يوصل إليها.
final screens = <String, Future<void> Function(WidgetTester)>{
  '01-home': (t) async {},
  '02-items': (t) => t.tap(find.text('العناصر').last),
  '03-settings': (t) => t.tap(find.text('الإعدادات').last),
};

Future<void> _fonts() async {
  final brand = BrandConfig.fontFamily;
  if (brand != null) {
    final manifest = await rootBundle.loadStructuredData('FontManifest.json', (s) async => s);
    final paths = RegExp(r'"asset":"([^"]+)"').allMatches(manifest).map((m) => m.group(1)!);
    final loader = FontLoader(brand);
    for (final p in paths.where((p) => !p.startsWith('packages/') && !p.contains('MaterialIcons'))) {
      loader.addFont(rootBundle.load(p));
    }
    await loader.load();
  }
  final system = FontLoader('Roboto');
  for (final f in Directory('test/fonts').listSync().whereType<File>().where((f) => f.path.endsWith('.ttf'))) {
    system.addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
  }
  await system.load();
}

Future<void> _shoot(WidgetTester tester, String name) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(const ValueKey('shot')));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    File('build/screens/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(data!.buffer.asUint8List());
    image.dispose();
  });
}

Future<void> _open(WidgetTester tester, Widget app, {bool dark = false, double text = 1}) async {
  tester.view.physicalSize = const Size(780, 1688);
  tester.view.devicePixelRatio = 2;
  // شريط حالة 24dp وأزرار تنقل 48dp: اللقطات تُثبت أن لا شيء تحتهما.
  tester.view.padding = const FakeViewPadding(top: 48, bottom: 96);
  tester.platformDispatcher.platformBrightnessTestValue = dark ? Brightness.dark : Brightness.light;
  tester.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(RepaintBoundary(key: const ValueKey('shot'), child: app));
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 25; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(_fonts);

  for (final MapEntry(key: name, value: go) in screens.entries) {
    for (final (suffix, dark, text) in [('light', false, 1.0), ('dark', true, 1.0), ('large-text', false, 1.6)]) {
      testWidgets('$name $suffix', (tester) async {
        await _open(tester, const App(), dark: dark, text: text);
        await tester.pump(const Duration(seconds: 1));
        await go(tester);
        await _settle(tester);
        await _shoot(tester, '$name-$suffix');
      });
    }
  }

  for (final (suffix, text) in [('light', 1.0), ('large-text', 1.6)]) {
    testWidgets('update states $suffix', (tester) async {
      UpdateManager at(UpdateStage stage) => UpdateManager()
        ..info = const UpdateInfo(version: '1.4.0', code: 9, apkUrl: 'https://example.com/a.apk', notes: '')
        ..progress = 0.42
        ..error = 'انقطع الاتصال، وسيُكمل من حيث توقف'
        ..stage = stage;
      await _open(
        tester,
        MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppTheme.build(Brightness.light),
          home: Scaffold(
            body: SafeArea(
              child: SingleChildScrollView(
                child: Column(children: [
                  for (final s in UpdateStage.values.skip(1)) UpdateBanner(manager: at(s)),
                ]),
              ),
            ),
          ),
        ),
        text: text,
      );
      await _settle(tester);
      await _shoot(tester, '90-update-$suffix');
    });
  }
}
