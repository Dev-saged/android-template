import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_theme.dart';
import '../ui/icons/app_icons.dart';
import '../ui/motion/motion.dart';
import '../ui/motion/press_scale.dart';
import 'update_checker.dart';

/// شريط تحديث RTL يظهر بانزلاق عند وجود نسخة أحدث، ويفتح رابط الـAPK.
class UpdateBanner extends StatefulWidget {
  const UpdateBanner({super.key, this.checker = const UpdateChecker()});

  final UpdateChecker checker;

  @override
  State<UpdateBanner> createState() => _UpdateBannerState();
}

class _UpdateBannerState extends State<UpdateBanner> {
  UpdateInfo? _info;
  bool _dismissed = false;

  @override
  void initState() {
    super.initState();
    widget.checker.check().then((v) {
      if (mounted) setState(() => _info = v);
    });
  }

  @override
  Widget build(BuildContext context) {
    final info = _info;
    final show = info != null && !_dismissed;
    final b = context.brand;
    final scheme = Theme.of(context).colorScheme;
    return AnimatedSize(
      duration: context.motionEnabled ? MotionSpecs.swap : Duration.zero,
      curve: MotionSpecs.enterCurve,
      child: !show
          ? const SizedBox(width: double.infinity)
          : Container(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: scheme.primary.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  AppIcon(AppIconData.download, color: scheme.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('إصدار جديد ${info.version} متاح',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(color: b.ink)),
                  ),
                  PressScale(
                    semanticLabel: 'تحديث',
                    onTap: () => launchUrl(Uri.parse(info.apkUrl), mode: LaunchMode.externalApplication),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      child: Text('تحديث', style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w700)),
                    ),
                  ),
                  IconButton(
                    tooltip: 'إخفاء',
                    onPressed: () => setState(() => _dismissed = true),
                    icon: AppIcon(AppIconData.close, size: 20, color: b.mute),
                  ),
                ],
              ),
            ),
    );
  }
}
