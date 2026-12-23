# {{PROJECT_NAME}} — خريطة المستودع (Flutter)

## الميزات ← الملفات
- العلامة والألوان: lib/config/brand_config.dart (OKLCH) · الثيم: lib/config/app_theme.dart · التحويل: lib/config/oklch.dart
- الهيكل والتنقل: lib/ui/shell/app_shell.dart
- محرك الوحدات: lib/schema/module_schema.dart + lib/ui/engine/generic_list.dart, generic_detail.dart
- الحركة: lib/ui/motion/ (StaggeredEntrance, PressScale, Skeleton, AnimatedNumber, Haptics, MotionSpecs)
- الأيقونات: lib/ui/icons/app_icons.dart · التحديث: lib/update/
- البناء: tools/bootstrap.py (يولّد android/ios ويعدّل التوقيع وminSdk 26) + .github/workflows/build.yml

## قرارات
- Flutter للمشاريع الجديدة (قرار ساجد 2026-12-23)، والمشاريع القديمة تبقى على Kotlin + Compose.
- Material عبر package:material_ui (الحزمة القديمة flutter/material.dart مُهمَلة في Flutter 3.50).
- لا حزمة حالة ولا تخزين محلي حتى تطلبهما ميزة؛ drift عند الحاجة لقاعدة بيانات.

## Solved bugs (never reintroduce)
- (العَرَض، السبب الجذري، الإصلاح)

## Open issues
- التحديث داخل التطبيق يفتح رابط الـAPK في المتصفح؛ التنزيل والتثبيت من داخل التطبيق (مجلد منظم يُحذف بعد التثبيت) لم يُنفَّذ بعد.
- الخط: BrandConfig.fontFamily = null حتى ترفع ساجد خطوطه المرخّصة وتُضاف إلى assets.
- iOS: المجلد يُولَّد لكنه لا يُبنى في CI قبل إعداد runner ماك.
