import 'package:material_ui/material_ui.dart';

import 'brand_config.dart';

/// ألوان العلامة بعد اختيار الوضع؛ تُقرأ من الثيم بدل قيم ثابتة في الواجهات.
@immutable
class BrandColors extends ThemeExtension<BrandColors> {
  const BrandColors({
    required this.card,
    required this.ink,
    required this.mute,
    required this.line,
    required this.accent,
    required this.ok,
    required this.danger,
  });

  final Color card;
  final Color ink;
  final Color mute;
  final Color line;
  final Color accent;
  final Color ok;
  final Color danger;

  @override
  BrandColors copyWith({Color? card, Color? ink, Color? mute, Color? line, Color? accent, Color? ok, Color? danger}) =>
      BrandColors(
        card: card ?? this.card,
        ink: ink ?? this.ink,
        mute: mute ?? this.mute,
        line: line ?? this.line,
        accent: accent ?? this.accent,
        ok: ok ?? this.ok,
        danger: danger ?? this.danger,
      );

  @override
  BrandColors lerp(ThemeExtension<BrandColors>? other, double t) {
    if (other is! BrandColors) return this;
    return BrandColors(
      card: Color.lerp(card, other.card, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      mute: Color.lerp(mute, other.mute, t)!,
      line: Color.lerp(line, other.line, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      ok: Color.lerp(ok, other.ok, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
    );
  }
}

extension BrandColorsX on BuildContext {
  BrandColors get brand => Theme.of(this).extension<BrandColors>()!;
}

class AppTheme {
  const AppTheme._();

  static ThemeData build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    Color pick(BrandTone t) => (dark ? t.dark : t.light).toColor();
    final scheme = ColorScheme(
      brightness: brightness,
      primary: pick(BrandConfig.primary),
      onPrimary: pick(BrandConfig.onPrimary),
      secondary: pick(BrandConfig.accent),
      onSecondary: pick(BrandConfig.onPrimary),
      error: pick(BrandConfig.danger),
      onError: pick(BrandConfig.onPrimary),
      surface: pick(BrandConfig.surface),
      onSurface: pick(BrandConfig.ink),
      outline: pick(BrandConfig.line),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      fontFamily: BrandConfig.fontFamily,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      extensions: [
        BrandColors(
          card: pick(BrandConfig.card),
          ink: pick(BrandConfig.ink),
          mute: pick(BrandConfig.mute),
          line: pick(BrandConfig.line),
          accent: pick(BrandConfig.accent),
          ok: pick(BrandConfig.ok),
          danger: pick(BrandConfig.danger),
        ),
      ],
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: pick(BrandConfig.card),
        indicatorColor: scheme.primary.withValues(alpha: 0.14),
        iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(
              color: s.contains(WidgetState.selected) ? scheme.primary : pick(BrandConfig.mute),
            )),
        height: 68,
      ),
    );
  }
}
