# {{PROJECT_NAME}} — خريطة المستودع (Flutter)

## الميزات ← الملفات
- العلامة والألوان: lib/config/brand_config.dart (OKLCH) · الثيم: lib/config/app_theme.dart · التحويل: lib/config/oklch.dart
- الهيكل والتنقل: lib/ui/shell/app_shell.dart
- محرك الوحدات: lib/schema/module_schema.dart + lib/ui/engine/generic_list.dart, generic_detail.dart
- الحركة: lib/ui/motion/ (StaggeredEntrance, PressScale, Skeleton, AnimatedNumber, Haptics, MotionSpecs)
- الأيقونات: lib/ui/icons/app_icons.dart · التحديث: lib/update/ (update_checker يقرأ version.json، update_manager الحالات والتنزيل المستأنف والتنظيف، update_banner العرض، update_installer القناة) + native/android/*.kt (الفحص والتثبيت، ينسخها bootstrap.py)
- صور الشاشات: test/screens_test.dart (سطر في screens لكل شاشة جديدة) + tools/screens.py ← فرع screens في GitHub
- البناء: tools/bootstrap.py (يولّد android/ios ويعدّل التوقيع وminSdk 26) + .github/workflows/build.yml

## قرارات
- Flutter للمشاريع الجديدة (قرار ساجد 2026-12-23)، والمشاريع القديمة تبقى على Kotlin + Compose.
- Material عبر package:material_ui (الحزمة القديمة flutter/material.dart مُهمَلة في Flutter 3.50).
- لا حزمة حالة ولا تخزين محلي حتى تطلبهما ميزة؛ drift عند الحاجة لقاعدة بيانات.

## Solved bugs (never reintroduce)
- أيقونة التبويب المحدد شبه مخفية: Material يلوّنها بـonSecondaryContainer غير المعرّف في لوحتنا؛ iconTheme صريح في app_theme.dart.

## Open issues
- التحديث داخل التطبيق يحتاج أن يكون الـRelease عاماً: في مستودع خاص يعود GitHub بـ404 فلا يظهر تحديث.
- التثبيت من داخل التطبيق لم يُجرَّب بعد على جهاز حقيقي (الاختبارات وبناء الـAPK فقط).
- الخط: BrandConfig.fontFamily = null حتى ترفع ساجد خطوطه المرخّصة وتُضاف إلى assets.
- iOS: المجلد يُولَّد لكنه لا يُبنى في CI قبل إعداد runner ماك.
