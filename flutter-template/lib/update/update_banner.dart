import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_theme.dart';
import '../config/brand_config.dart';
import '../ui/icons/app_icons.dart';
import '../ui/motion/motion.dart';
import '../ui/motion/press_scale.dart';
import 'update_manager.dart';

/// شريط التحديث: يظهر عند وجود نسخة أحدث، وينزّلها ويثبّتها من داخل التطبيق.
class UpdateBanner extends StatefulWidget {
  const UpdateBanner({super.key, this.manager});

  final UpdateManager? manager;

  @override
  State<UpdateBanner> createState() => _UpdateBannerState();
}

class _UpdateBannerState extends State<UpdateBanner> {
  late final UpdateManager _manager = widget.manager ?? UpdateManager();
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(onResume: _manager.resumed);
  bool _dismissed = false;

  @override
  void initState() {
    super.initState();
    _lifecycle;
    if (widget.manager == null) _manager.start();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    if (widget.manager == null) _manager.dispose();
    super.dispose();
  }

  void _close() {
    if (_manager.stage == UpdateStage.downloading) {
      _manager.cancel();
    } else {
      setState(() => _dismissed = true);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _manager,
        builder: (context, _) => AnimatedSize(
          duration: context.motionEnabled ? MotionSpecs.swap : Duration.zero,
          curve: MotionSpecs.enterCurve,
          child: _dismissed || _manager.stage == UpdateStage.idle
              ? const SizedBox(width: double.infinity)
              : _card(context),
        ),
      );

  Widget _card(BuildContext context) {
    final m = _manager;
    final b = context.brand;
    final theme = Theme.of(context);
    final version = '\u2066${m.info?.version ?? ''}\u2069';
    final percent = '\u2066${(m.progress * 100).floor()}%\u2069';
    final (title, hint, label, action) = switch (m.stage) {
      UpdateStage.downloading => ('يُنزَّل الإصدار $version', percent, null, null),
      UpdateStage.ready => ('الإصدار $version جاهز', 'يُحذف ملف التنزيل بعد التثبيت', 'تثبيت', m.install),
      UpdateStage.permission => (
          'اسمح بالتثبيت مرة واحدة',
          'فعّل الإذن لتطبيق ${BrandConfig.appName} ثم ارجع، ويكتمل وحده',
          'السماح',
          m.openSettings,
        ),
      UpdateStage.installing => ('يُثبَّت الإصدار $version', 'يُغلق التطبيق ويعود بالنسخة الجديدة', null, null),
      UpdateStage.failed => ('لم يكتمل التحديث', m.error, 'إعادة', m.download),
      _ => ('إصدار جديد $version متاح', '', 'تحديث', m.download),
    };
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 4, 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppIcon(AppIconData.download, color: theme.colorScheme.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Semantics(
                  liveRegion: m.stage != UpdateStage.downloading,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleSmall?.copyWith(color: b.ink)),
                      if (hint.isNotEmpty)
                        Text(hint,
                            style: theme.textTheme.bodySmall
                                ?.copyWith(color: b.mute, fontFeatures: const [FontFeature.tabularFigures()])),
                    ],
                  ),
                ),
              ),
              if (label != null) _action(context, label, action!),
              if (m.stage != UpdateStage.installing)
                IconButton(
                  tooltip: m.stage == UpdateStage.downloading ? 'إيقاف التنزيل' : 'إخفاء',
                  onPressed: _close,
                  icon: AppIcon(AppIconData.close, size: 20, color: b.mute),
                ),
            ],
          ),
          if (m.stage == UpdateStage.downloading) _bar(context, m.progress),
          if (m.stage == UpdateStage.failed && (m.info?.apkUrl ?? '').isNotEmpty)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: _action(context, 'التنزيل من المتصفح',
                  () => launchUrl(Uri.parse(m.info!.apkUrl), mode: LaunchMode.externalApplication)),
            ),
        ],
      ),
    );
  }

  Widget _action(BuildContext context, String label, VoidCallback onTap) => PressScale(
        onTap: onTap,
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text(label,
                style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700)),
          ),
        ),
      );

  Widget _bar(BuildContext context, double value) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(0, 4, 8, 4),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: value == 0 ? null : value,
            minHeight: 6,
            backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
          ),
        ),
      );
}
