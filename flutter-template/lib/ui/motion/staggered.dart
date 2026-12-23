import 'package:material_ui/material_ui.dart';

import 'motion.dart';

/// دخول متتابع: يظهر العنصر بتلاشٍ وانزلاق خفيف بعد index * 40ms.
class StaggeredEntrance extends StatefulWidget {
  const StaggeredEntrance({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: MotionSpecs.enter);
  late final Animation<double> _t = CurvedAnimation(parent: _c, curve: MotionSpecs.enterCurve);
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!context.motionEnabled) {
      _c.value = 1;
      return;
    }
    final steps = widget.index.clamp(0, MotionSpecs.maxStaggerItems);
    Future<void>.delayed(MotionSpecs.stagger * steps, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _t,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: _t.value,
        child: Transform.translate(offset: Offset(0, (1 - _t.value) * 24), child: child),
      ),
    );
  }
}
