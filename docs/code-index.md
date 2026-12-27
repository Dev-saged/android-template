# code-index (يُولَّد تلقائياً — لا تقرأه كاملاً)

> الاستعمال: `Grep "اسم_الرمز" docs/code-index.md` ثم Read بنطاق أسطر من الملف الناتج.

<!-- repomap:auto:start (tools/repomap.py — لا تعدّل يدوياً) -->
## Code index (auto)
> 49 ملفاً · 4185 سطراً. للتفاصيل: Grep باسم الرمز ثم Read بنطاق أسطر، لا تقرأ الملفات الكبيرة كاملة.
> الأكبر: ui_audit.py 271 · update_manager.dart 216 · screens.py 208 · update_manager_test.dart 189 · apply-to-all-repos.yml 181 · app_icons.dart 163 · generic_list.dart 157 · UpdateChannel.kt 156

### ./
- CLAUDE.md (67)
- README.md (25)
- version.json (5)
### .github/workflows/
- apply-to-all-repos.yml (181)
- build.yml (104)
- new-project.yml (126)
- repomap.yml (41)
- screens.yml (110)
- unpack-zip.yml (79)
### docs/
- repo-map.md (40)
### flutter-template/
- CLAUDE.md (60)
- analysis_options.yaml (13)
- pubspec.yaml (23)
- version.json (6)
### flutter-template/.github/workflows/
- build.yml (133)
### flutter-template/docs/
- repo-map.md (25)
### flutter-template/lib/
- app.dart (27): App
- main.dart (9)
### flutter-template/lib/config/
- app_theme.dart (104): BrandColors, BrandColorsX, AppTheme
- brand_config.dart (34): BrandTone, BrandConfig
- oklch.dart (55): Oklch
### flutter-template/lib/schema/
- module_schema.dart (66): FieldType, FieldDef, ModuleSchema, RowData, ModuleRepository, SampleRepository
### flutter-template/lib/ui/
- system_bars.dart (62): SystemBarsFrame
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
- update_banner.dart (155): UpdateBanner
- update_checker.dart (71): UpdateInfo, UpdateChecker
- update_installer.dart (25): UpdateInstaller
- update_manager.dart (216): UpdateStage, UpdateManager
### flutter-template/native/android/
- MainActivity.kt (12): MainActivity
- UpdateChannel.kt (156): UpdateChannel, UpdateInstallReceiver
### flutter-template/test/
- brand_contrast_test.dart (32)
- screens_test.dart (118)
- shell_test.dart (67)
- update_checker_test.dart (34)
- update_manager_test.dart (189): FakeInstaller
### flutter-template/tools/
- bootstrap.py (108): snake, generate, patch_gradle, patch_manifest, patch_native, main
### tools/
- repomap.py (151): files, symbols, build, main
- screens.py (208): run, shell, nodes, bounds, tabs, emulator, slug +2
- test_screens.py (64): node, Tabs, Publish
- test_ui_audit.py (144): project, TemplateSigns, SharedComponents, ReducedMotion, FalsePositives
- ui_audit.py (271): waived, code_files, chunks, call_rx, movers, indeterminate, missing_desc +5
<!-- repomap:auto:end -->
