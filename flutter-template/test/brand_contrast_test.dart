import 'package:app/config/brand_config.dart';
import 'package:app/config/oklch.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Oklch', () {
    test('white and black map to sRGB extremes', () {
      expect(const Oklch(1, 0, 0).toColor().toARGB32(), 0xFFFFFFFF);
      expect(const Oklch(0, 0, 0).toColor().toARGB32(), 0xFF000000);
    });

    test('contrast of black on white is 21', () {
      expect(contrastRatio(const Oklch(0, 0, 0).toColor(), const Oklch(1, 0, 0).toColor()), closeTo(21, 0.01));
    });
  });

  group('BrandConfig contrast >= 4.5', () {
    void pair(String name, BrandTone fg, BrandTone bg) {
      test('$name light', () => expect(contrastRatio(fg.light.toColor(), bg.light.toColor()), greaterThanOrEqualTo(4.5)));
      test('$name dark', () => expect(contrastRatio(fg.dark.toColor(), bg.dark.toColor()), greaterThanOrEqualTo(4.5)));
    }

    pair('ink on surface', BrandConfig.ink, BrandConfig.surface);
    pair('ink on card', BrandConfig.ink, BrandConfig.card);
    pair('mute on surface', BrandConfig.mute, BrandConfig.surface);
    pair('mute on card', BrandConfig.mute, BrandConfig.card);
    pair('onPrimary on primary', BrandConfig.onPrimary, BrandConfig.primary);
    pair('primary on surface', BrandConfig.primary, BrandConfig.surface);
    pair('danger on surface', BrandConfig.danger, BrandConfig.surface);
  });
}
