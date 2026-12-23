import 'package:material_ui/material_ui.dart';

import '../../config/app_theme.dart';
import '../../config/brand_config.dart';
import '../../schema/module_schema.dart';
import '../../update/update_banner.dart';
import '../engine/generic_list.dart';
import '../icons/app_icons.dart';
import '../motion/animated_number.dart';
import '../motion/motion.dart';
import '../motion/staggered.dart';

/// هيكل التنقل: ثلاث وجهات (الحد 5). الصفحة تتبدّل بتلاشٍ قصير، والاهتزاز خفيف عند التبديل.
class AppShell extends StatefulWidget {
  const AppShell({super.key, this.repository = const SampleRepository()});

  final ModuleRepository repository;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const _Home(key: ValueKey('home')),
      GenericList(key: const ValueKey('items'), schema: itemsSchema, repository: widget.repository),
      const _Settings(key: ValueKey('settings')),
    ];
    final titles = ['الرئيسية', itemsSchema.title, 'الإعدادات'];
    return Scaffold(
      appBar: AppBar(title: Text(titles[_index]), centerTitle: false),
      body: Column(
        children: [
          const UpdateBanner(),
          Expanded(
            child: AnimatedSwitcher(
              duration: context.motionEnabled ? MotionSpecs.swap : Duration.zero,
              child: pages[_index],
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) {
          Haptics.tick(context);
          setState(() => _index = i);
        },
        destinations: const [
          NavigationDestination(icon: AppIcon(AppIconData.home), label: 'الرئيسية'),
          NavigationDestination(icon: AppIcon(AppIconData.list), label: 'العناصر'),
          NavigationDestination(icon: AppIcon(AppIconData.settings), label: 'الإعدادات'),
        ],
      ),
    );
  }
}

class _Home extends StatelessWidget {
  const _Home({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final b = context.brand;
    final kpis = <(String, int, String)>[
      ('عناصر اليوم', 12, ''),
      ('المبلغ', 2375, ' ${BrandConfig.currency}'),
      ('قيد المتابعة', 4, ''),
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        StaggeredEntrance(
          index: 0,
          child: Text('مرحباً في ${BrandConfig.appName}',
              style: theme.textTheme.headlineSmall?.copyWith(color: b.ink, fontWeight: FontWeight.w700)),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < kpis.length; i++)
          StaggeredEntrance(
            index: i + 1,
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: b.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: b.line),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(kpis[i].$1, style: theme.textTheme.titleMedium?.copyWith(color: b.mute)),
                  AnimatedNumber(value: kpis[i].$2, suffix: kpis[i].$3, style: theme.textTheme.headlineMedium?.copyWith(color: b.ink)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Settings extends StatelessWidget {
  const _Settings({super.key});

  @override
  Widget build(BuildContext context) {
    final b = context.brand;
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        StaggeredEntrance(
          index: 0,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: b.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: b.line)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(BrandConfig.appName, style: theme.textTheme.titleLarge?.copyWith(color: b.ink)),
                const SizedBox(height: 4),
                Text('الإصدار يظهر من رقم البناء وقت الإنتاج', style: theme.textTheme.bodyMedium?.copyWith(color: b.mute)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
