import 'package:app/app.dart';
import 'package:app/schema/module_schema.dart';
import 'package:app/ui/icons/app_icons.dart';
import 'package:app/ui/shell/app_shell.dart';
import 'package:app/config/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Empty implements ModuleRepository {
  @override
  Future<List<RowData>> load(ModuleSchema schema) async => const [];
}

void main() {
  testWidgets('app builds RTL with home content', (tester) async {
    await tester.pumpWidget(const App());
    await tester.pump(const Duration(seconds: 1));
    final dir = Directionality.of(tester.element(find.byType(AppShell)));
    expect(dir, TextDirection.rtl);
    expect(find.text('الرئيسية'), findsWidgets);
  });

  testWidgets('list shows skeleton then rows', (tester) async {
    await tester.pumpWidget(const App());
    await tester.tap(find.text('العناصر').last);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('محمد أبو سالم'), findsNothing);
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('محمد أبو سالم'), findsOneWidget);
  });

  testWidgets('empty repository shows designed empty state', (tester) async {
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('ar'),
      theme: AppTheme.build(Brightness.light),
      home: AppShell(repository: _Empty()),
    ));
    await tester.tap(find.text('العناصر').last);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(itemsSchema.emptyHint), findsOneWidget);
  });

  testWidgets('with animations disabled content appears without delay', (tester) async {
    await tester.pumpWidget(const MediaQuery(
      data: MediaQueryData(disableAnimations: true),
      child: App(),
    ));
    await tester.pump();
    expect(find.textContaining('مرحباً'), findsOneWidget);
  });

  testWidgets('directional icons mirror in RTL only', (tester) async {
    Future<bool> mirrored(TextDirection d) async {
      await tester.pumpWidget(Directionality(textDirection: d, child: const AppIcon(AppIconData.back)));
      return find.byType(Transform).evaluate().any((e) {
        final t = e.widget as Transform;
        return t.transform.storage[0] < 0;
      });
    }

    expect(await mirrored(TextDirection.rtl), isTrue);
    expect(await mirrored(TextDirection.ltr), isFalse);
  });
}
