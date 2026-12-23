import 'package:material_ui/material_ui.dart';

import 'motion.dart';

/// سطح قابل للضغط: يصغر قليلاً عند اللمس مع تموّج، ويعمل بالقارئ الشاشي.
class PressScale extends StatefulWidget {
  const PressScale({
    super.key,
    required this.child,
    required this.onTap,
    this.semanticLabel,
    this.radius = 16,
    this.pressedScale = 0.97,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final double radius;
  final double pressedScale;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = context.motionEnabled;
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: AnimatedScale(
        scale: _down && enabled ? widget.pressedScale : 1,
        duration: MotionSpecs.press,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(widget.radius),
            onTap: widget.onTap,
            onHighlightChanged: _set,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
