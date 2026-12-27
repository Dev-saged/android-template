import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../config/app_theme.dart';

/// حدود النظام: لا يُرسم شيء تحت شريط الحالة ولا تحت أزرار/إيماءات التنقل.
/// لكل شريط حزام صلب، والشاشات تحته تأخذ MediaQuery بلا هوامش علوية/سفلية فلا تتضاعف.
/// يوضع مرة واحدة في MaterialApp.builder فيشمل الصفحات والأوراق والحوارات.
class SystemBarsFrame extends StatelessWidget {
  const SystemBarsFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final b = context.brand;
    // الحزام العلوي أغمق من لون العلامة ليظهر الحدّ مع رأس التطبيق.
    final statusBand = Color.lerp(theme.colorScheme.primary, theme.colorScheme.shadow, 0.6)!;
    final navBand = b.card;
    final top = mq.padding.top;
    // مع لوحة المفاتيح تصير padding.bottom صفراً فيختفي الحزام ولا يتضاعف الهامش.
    final bottom = mq.padding.bottom;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: statusBand,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: navBand,
        systemNavigationBarDividerColor: b.line,
        systemNavigationBarIconBrightness: dark ? Brightness.light : Brightness.dark,
        systemNavigationBarContrastEnforced: false,
      ),
      child: ColoredBox(
        color: theme.scaffoldBackgroundColor,
        child: Column(
          children: [
            Container(height: top, color: statusBand),
            Expanded(
              child: MediaQuery(
                data: mq
                    .removePadding(removeTop: true, removeBottom: true)
                    .removeViewPadding(removeTop: true, removeBottom: true),
                child: SafeArea(top: false, bottom: false, child: child),
              ),
            ),
            Container(
              height: bottom,
              decoration: BoxDecoration(
                color: navBand,
                border: bottom > 0 ? Border(top: BorderSide(color: b.line)) : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
