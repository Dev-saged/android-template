# repo-map — {{PROJECT_NAME}}

> أول ما تفتح: هذا الملف ثم `.claude/session-handoff.md`. ابحث عن الرموز بـ `Grep` في `docs/code-index.md` (يُولَّد تلقائياً) ولا تقرأ ملفاً فوق 300 سطر كاملاً.
> بلا قيد حجم وبلا كود؛ حدّثه بعد كل تغيير.

## Quick index (ميزة → ملف → ابحث بـ)
- (يُملأ مع بناء الميزات)

## Decisions
- (القرار، السبب)

## Solved bugs (never reintroduce)
- (العَرَض، السبب الجذري، الإصلاح)

## Open issues
- (لا شيء)

## UI motion kit (v0.2.0)
- `.claude/skills/compose-ui-motion/` (SKILL.md + kit/*.kt, placeholder package com.example.app) and `tools/ui_audit.py`; CLAUDE.md UI gate line; `apply-to-all-repos.yml` spreads them to old repos (manual run, needs GH_PAT). Kit Kotlin is not compiled here (no Android SDK): compile in a real project.

## Flutter template (v0.3.0)
- `flutter-template/` = قالب Flutter كامل (lib، اختبارات، build.yml، CLAUDE.md، مهارة flutter-ui-motion). `new-project.yml` بخيار kind=flutter يستبدل تخطيط المستودع به وينسخ tools/repomap.py وtools/ui_audit.py وworkflows الفهرسة والفك. تم التحقق محلياً: analyze + 26 اختباراً + APK release (minSdk 26، INTERNET، التسمية)؛ لم يُشغَّل new-project.yml فعلياً بعد.
- tools/repomap.py يدعم رموز Dart؛ tools/ui_audit.py يدقّق Kotlin وDart.

## Working rules (v0.3.1)
- قسم `## Working rules` في CLAUDE.md وflutter-template/CLAUDE.md هو المرجع عند التعارض مع سطر أقدم؛ apply-to-all-repos.yml ينسخه من CLAUDE.md إلى بقية المستودعات (بين عنواني Working rules وEdit rules، فلا تغيّر الترتيب).

## Composition check (v0.4.0)
- قسما Composition check وDesign tools متطابقان في compose-ui-motion وflutter-ui-motion؛ أي تعديل يُكتب في الاثنين. الوسم `compose-ui-motion-v2` هو ما يقرر التحديث في apply-to-all-repos.yml: ارفع رقمه عند كل تغيير.

## signature-ui (v0.5.0)
- `.claude/skills/signature-ui/SKILL.md` ونسخته المطابقة في flutter-template: عدّل الأولى ثم انسخها، وارفع وسم `signature-ui-v1` هنا وفي apply-to-all-repos.yml ليصل التحديث للمشاريع. سجل البصمات في الدماغ: `features/app-fingerprints.md`.

## Curated skills (v0.6.0)
- `ponytail` و`break-ui` في `.claude/skills` ونسختهما في flutter-template (عدّل الأولى وانسخها، وارفع رقم الوسم هنا وفي apply-to-all-repos.yml). سبب اختيارهما من 25 إضافة: `features/plugins.md` في الدماغ.

## In-app update + screens gallery (v0.7.0)
- تحديث Flutter: `flutter-template/lib/update/` + `flutter-template/native/android/` ينسخها `bootstrap.py` داخل حزمة MainActivity (آمن للتكرار). الملفات في files/updates باسم `v<إصدار>-<بناء>.apk`، وتُحذف عند أول فتح بعد التثبيت. build.yml يضيف sha256 إلى version.json.
- صور الشاشات: `tools/screens.py` و`.github/workflows/screens.yml` (الوسم `screens-managed-v1`: ارفع رقمه في الملفين وفي apply-to-all-repos.yml عند أي تعديل). اختبارات ترسم الشاشات إن وُجدت، وإلا محاكٍ بلا إنترنت يضغط شريط التنقل فقط. منفصل عن build.yml فلا يوقفه. مجرَّب فعلياً على لَمَّة (محاكي) وبرق (اختبارات). الاختبارات: `tools/test_screens.py`.
