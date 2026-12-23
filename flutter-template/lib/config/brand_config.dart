import 'oklch.dart';

/// ألوان زوج [فاتح، داكن] لكل رمز.
class BrandTone {
  const BrandTone(this.light, this.dark);
  final Oklch light;
  final Oklch dark;
}

/// المكان الوحيد للاسم والألوان والعملة والوحدات والمستودع. عميل جديد = تعديل هذا الملف فقط.
class BrandConfig {
  const BrandConfig._();

  static const String appName = '{{PROJECT_NAME}}';
  static const String githubRepo = 'Dev-saged/{{PROJECT_NAME}}';
  static const String currency = '₪';

  /// null = خط النظام. ضع اسم عائلة خط مرفق في assets ثم أضفه في pubspec.yaml.
  static const String? fontFamily = null;

  static const List<String> enabledModules = ['items'];

  static const BrandTone primary = BrandTone(Oklch(0.50, 0.12, 195), Oklch(0.78, 0.12, 195));
  static const BrandTone onPrimary = BrandTone(Oklch(0.99, 0.01, 195), Oklch(0.22, 0.04, 195));
  static const BrandTone surface = BrandTone(Oklch(0.98, 0.006, 90), Oklch(0.21, 0.012, 230));
  static const BrandTone card = BrandTone(Oklch(1.0, 0.0, 90), Oklch(0.26, 0.015, 230));
  static const BrandTone ink = BrandTone(Oklch(0.24, 0.02, 230), Oklch(0.95, 0.01, 90));
  static const BrandTone mute = BrandTone(Oklch(0.47, 0.02, 230), Oklch(0.75, 0.015, 230));
  static const BrandTone line = BrandTone(Oklch(0.90, 0.01, 230), Oklch(0.34, 0.015, 230));
  static const BrandTone accent = BrandTone(Oklch(0.62, 0.15, 55), Oklch(0.80, 0.13, 70));
  static const BrandTone danger = BrandTone(Oklch(0.50, 0.19, 25), Oklch(0.74, 0.15, 25));
  static const BrandTone ok = BrandTone(Oklch(0.48, 0.12, 150), Oklch(0.78, 0.14, 150));
}
