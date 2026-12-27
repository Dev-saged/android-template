import 'package:material_ui/material_ui.dart';

import 'config/app_theme.dart';
import 'config/brand_config.dart';
import 'ui/shell/app_shell.dart';
import 'ui/system_bars.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: BrandConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(Brightness.light),
      darkTheme: AppTheme.build(Brightness.dark),
      themeMode: ThemeMode.system,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => SystemBarsFrame(child: child ?? const SizedBox.shrink()),
      home: const AppShell(),
    );
  }
}
