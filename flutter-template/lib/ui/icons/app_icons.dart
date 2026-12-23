import 'package:material_ui/material_ui.dart';

/// أيقونات مرسومة يدوياً على شبكة 24: نفس السمك والأطراف. الاتجاهية تنعكس في RTL.
enum AppIconData { home, list, settings, add, check, search, back, chevron, close, bell, download }

class AppIcon extends StatelessWidget {
  const AppIcon(this.icon, {super.key, this.size = 24, this.color, this.semanticLabel});

  final AppIconData icon;
  final double size;
  final Color? color;
  final String? semanticLabel;

  static bool _directional(AppIconData i) => i == AppIconData.back || i == AppIconData.chevron;

  @override
  Widget build(BuildContext context) {
    final c = color ?? IconTheme.of(context).color ?? Theme.of(context).colorScheme.onSurface;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    Widget paint = CustomPaint(size: Size.square(size), painter: _IconPainter(icon, c));
    if (rtl && _directional(icon)) {
      paint = Transform.flip(flipX: true, child: paint);
    }
    return Semantics(
      label: semanticLabel,
      image: true,
      excludeSemantics: semanticLabel != null,
      child: SizedBox.square(dimension: size, child: paint),
    );
  }
}

class _IconPainter extends CustomPainter {
  _IconPainter(this.icon, this.color);

  final AppIconData icon;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    canvas.scale(s);
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(_path(icon), p);
  }

  static Path _path(AppIconData i) {
    final path = Path();
    switch (i) {
      case AppIconData.home:
        path
          ..moveTo(4, 11)
          ..lineTo(12, 4)
          ..lineTo(20, 11)
          ..moveTo(6, 10)
          ..lineTo(6, 20)
          ..lineTo(18, 20)
          ..lineTo(18, 10)
          ..moveTo(10, 20)
          ..lineTo(10, 14)
          ..lineTo(14, 14)
          ..lineTo(14, 20);
      case AppIconData.list:
        path
          ..moveTo(9, 7)
          ..lineTo(20, 7)
          ..moveTo(9, 12)
          ..lineTo(20, 12)
          ..moveTo(9, 17)
          ..lineTo(20, 17)
          ..moveTo(4.5, 7)
          ..lineTo(5.5, 7)
          ..moveTo(4.5, 12)
          ..lineTo(5.5, 12)
          ..moveTo(4.5, 17)
          ..lineTo(5.5, 17);
      case AppIconData.settings:
        path
          ..addOval(Rect.fromCircle(center: const Offset(12, 12), radius: 3))
          ..moveTo(12, 3)
          ..lineTo(12, 6)
          ..moveTo(12, 18)
          ..lineTo(12, 21)
          ..moveTo(3, 12)
          ..lineTo(6, 12)
          ..moveTo(18, 12)
          ..lineTo(21, 12)
          ..moveTo(5.6, 5.6)
          ..lineTo(7.8, 7.8)
          ..moveTo(16.2, 16.2)
          ..lineTo(18.4, 18.4)
          ..moveTo(5.6, 18.4)
          ..lineTo(7.8, 16.2)
          ..moveTo(16.2, 7.8)
          ..lineTo(18.4, 5.6);
      case AppIconData.add:
        path
          ..moveTo(12, 5)
          ..lineTo(12, 19)
          ..moveTo(5, 12)
          ..lineTo(19, 12);
      case AppIconData.check:
        path
          ..moveTo(5, 12.5)
          ..lineTo(10, 17.5)
          ..lineTo(19, 7);
      case AppIconData.search:
        path
          ..addOval(Rect.fromCircle(center: const Offset(11, 11), radius: 6.5))
          ..moveTo(16, 16)
          ..lineTo(20, 20);
      case AppIconData.back:
        path
          ..moveTo(20, 12)
          ..lineTo(5, 12)
          ..moveTo(11, 6)
          ..lineTo(5, 12)
          ..lineTo(11, 18);
      case AppIconData.chevron:
        path
          ..moveTo(9, 6)
          ..lineTo(15, 12)
          ..lineTo(9, 18);
      case AppIconData.close:
        path
          ..moveTo(6, 6)
          ..lineTo(18, 18)
          ..moveTo(18, 6)
          ..lineTo(6, 18);
      case AppIconData.bell:
        path
          ..moveTo(6, 16)
          ..lineTo(6, 11)
          ..cubicTo(6, 7.5, 8.5, 5, 12, 5)
          ..cubicTo(15.5, 5, 18, 7.5, 18, 11)
          ..lineTo(18, 16)
          ..lineTo(20, 18)
          ..lineTo(4, 18)
          ..close()
          ..moveTo(10, 20.5)
          ..lineTo(14, 20.5);
      case AppIconData.download:
        path
          ..moveTo(12, 4)
          ..lineTo(12, 15)
          ..moveTo(7, 10.5)
          ..lineTo(12, 15.5)
          ..lineTo(17, 10.5)
          ..moveTo(5, 20)
          ..lineTo(19, 20);
    }
    return path;
  }

  @override
  bool shouldRepaint(_IconPainter old) => old.icon != icon || old.color != color;
}
