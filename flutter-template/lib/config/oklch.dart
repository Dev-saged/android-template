import 'dart:math' as math;
import 'dart:ui' show Color;

/// لون OKLCH: l بين 0 و1، c الكروما، h الدرجة. التحويل إلى sRGB بدالة نقية قابلة للاختبار.
class Oklch {
  const Oklch(this.l, this.c, this.h, [this.alpha = 1]);

  final double l;
  final double c;
  final double h;
  final double alpha;

  Color toColor() {
    final hr = h * math.pi / 180;
    final a = c * math.cos(hr);
    final b = c * math.sin(hr);
    final l_ = l + 0.3963377774 * a + 0.2158037573 * b;
    final m_ = l - 0.1055613458 * a - 0.0638541728 * b;
    final s_ = l - 0.0894841775 * a - 1.2914855480 * b;
    final lc = l_ * l_ * l_;
    final mc = m_ * m_ * m_;
    final sc = s_ * s_ * s_;
    final r = 4.0767416621 * lc - 3.3077115913 * mc + 0.2309699292 * sc;
    final g = -1.2684380046 * lc + 2.6097574011 * mc - 0.3413193965 * sc;
    final bl = -0.0041960863 * lc - 0.7034186147 * mc + 1.7076147010 * sc;
    return Color.fromARGB(
      (alpha * 255).round().clamp(0, 255),
      _gamma(r),
      _gamma(g),
      _gamma(bl),
    );
  }

  static int _gamma(double v) {
    final x = v.clamp(0.0, 1.0);
    final s = x <= 0.0031308 ? 12.92 * x : 1.055 * math.pow(x, 1 / 2.4) - 0.055;
    return (s * 255).round().clamp(0, 255);
  }
}

/// نسبة التباين WCAG بين لونين (للاختبار: >= 4.5 للنص العادي).
double contrastRatio(Color a, Color b) {
  double lum(Color c) {
    double ch(double v) =>
        v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
    return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
  }

  final la = lum(a);
  final lb = lum(b);
  final hi = math.max(la, lb);
  final lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}
