# code-index (يُولَّد تلقائياً — لا تقرأه كاملاً)

> الاستعمال: `Grep "اسم_الرمز" docs/code-index.md` ثم Read بنطاق أسطر من الملف الناتج.

<!-- repomap:auto:start (tools/repomap.py — لا تعدّل يدوياً) -->
## Code index (auto)
> 39 ملفاً · 2867 سطراً. للتفاصيل: Grep باسم الرمز ثم Read بنطاق أسطر، لا تقرأ الملفات الكبيرة كاملة.
> الأكبر: ui_audit.py 256 · apply-to-all-repos.yml 177 · app_icons.dart 163 · generic_list.dart 157 · repomap.py 151 · test_ui_audit.py 144 · app_shell.dart 138 · new-project.yml 126

### ./
- CLAUDE.md (55)
- README.md (25)
- version.json (5)
### .github/workflows/
- apply-to-all-repos.yml (177)
- build.yml (104)
- new-project.yml (126)
- repomap.yml (41)
- unpack-zip.yml (79)
### docs/
- repo-map.md (33)
### flutter-template/
- CLAUDE.md (58)
- analysis_options.yaml (13)
- pubspec.yaml (23)
- version.json (6)
### flutter-template/.github/workflows/
- build.yml (124)
### flutter-template/docs/
- repo-map.md (23)
### flutter-template/lib/
- app.dart (25): App
- main.dart (9)
### flutter-template/lib/config/
- app_theme.dart (101): BrandColors, BrandColorsX, AppTheme
- brand_config.dart (34): BrandTone, BrandConfig
- oklch.dart (55): Oklch
### flutter-template/lib/schema/
- module_schema.dart (66): FieldType, FieldDef, ModuleSchema, RowData, ModuleRepository, SampleRepository
### flutter-template/lib/ui/engine/
- generic_detail.dart (73): GenericDetail
- generic_list.dart (157): GenericList
### flutter-template/lib/ui/icons/
- app_icons.dart (163): AppIconData, AppIcon
### flutter-template/lib/ui/motion/
- animated_number.dart (29): AnimatedNumber
- motion.dart (34): MotionSpecs, MotionContext, Haptics
- press_scale.dart (58): PressScale
- skeleton.dart (63): Skeleton
- staggered.dart (54): StaggeredEntrance
### flutter-template/lib/ui/shell/
- app_shell.dart (138): AppShell
### flutter-template/lib/update/
- update_banner.dart (78): UpdateBanner
- update_checker.dart (68): UpdateInfo, UpdateChecker
### flutter-template/test/
- brand_contrast_test.dart (32)
- shell_test.dart (67)
- update_checker_test.dart (34)
### flutter-template/tools/
- bootstrap.py (86): snake, generate, patch_gradle, patch_manifest, main
### tools/
- repomap.py (151): files, symbols, build, main
- test_ui_audit.py (144): project, TemplateSigns, SharedComponents, ReducedMotion, FalsePositives
- ui_audit.py (256): waived, code_files, chunks, call_rx, movers, indeterminate, missing_desc +5
<!-- repomap:auto:end -->
