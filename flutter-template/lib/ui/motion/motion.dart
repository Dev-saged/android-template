import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// قيم الحركة الموحدة. لا حركة تتجاوز 500ms.
class MotionSpecs {
  const MotionSpecs._();

  static const Duration press = Duration(milliseconds: 120);
  static const Duration enter = Duration(milliseconds: 320);
  static const Duration swap = Duration(milliseconds: 260);
  static const Duration stagger = Duration(milliseconds: 40);
  static const int maxStaggerItems = 12;
  static const Curve enterCurve = Curves.easeOutCubic;
  static const Curve spring = Curves.easeOutBack;
}

extension MotionContext on BuildContext {
  /// false عندما يختار المستخدم "إزالة الحركات" في النظام.
  bool get motionEnabled => !MediaQuery.disableAnimationsOf(this);
}

/// اهتزاز خفيف للحفظ والحذف والنجاح فقط؛ يتوقف مع إزالة الحركات.
class Haptics {
  const Haptics._();

  static void tick(BuildContext context) {
    if (context.motionEnabled) HapticFeedback.selectionClick();
  }

  static void confirm(BuildContext context) {
    if (context.motionEnabled) HapticFeedback.mediumImpact();
  }
}
