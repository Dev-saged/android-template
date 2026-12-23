import 'package:material_ui/material_ui.dart';

import 'motion.dart';

/// رقم يعدّ تصاعدياً إلى قيمته؛ أرقام جدولية (tnum) وعزل LTR داخل النص العربي.
class AnimatedNumber extends StatelessWidget {
  const AnimatedNumber({super.key, required this.value, this.style, this.prefix = '', this.suffix = ''});

  final num value;
  final TextStyle? style;
  final String prefix;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    final base = (style ?? Theme.of(context).textTheme.headlineMedium)!
        .copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: context.motionEnabled ? const Duration(milliseconds: 480) : Duration.zero,
      curve: MotionSpecs.enterCurve,
      builder: (context, v, _) => Directionality(
        textDirection: TextDirection.ltr,
        child: Text('$prefix${v.round()}$suffix', style: base),
      ),
    );
  }
}
