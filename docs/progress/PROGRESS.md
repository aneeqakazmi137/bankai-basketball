# BANKAI BASKETBALL — Progress Log

This log tracks development milestones and tasks in BANKAI BASKETBALL per `AGENTS.md` section 21.

---

## [2026-11-21] Phase 0: GitHub Connection & Safe Git Workflow Setup
- **Role**: Project Architect
- **Milestone**: M0 / Setup
- **PRD Reference**: Sections 10, 19, 22
- **Summary**: Inspected workspace, verified root documents (`AGENTS.md` and `PRD.md`), established strict manual Git execution policy, prepared local repo on `main` and `development`.
- **Files**: `AGENTS.md`, `PRD.md` added to `.gitignore`.
- **Status**: Completed.

---

## [2026-11-21] Phase 1: Flutter Foundation & App Scaffold
- **Role**: Project Architect
- **Milestone**: M0, M1 (Foundations), M2 (Navigation Shell)
- **PRD Reference**: Sections 10 (Navigation), 12 (Design System), 19 (Architecture & Tech Stack), 22 (Project Structure)
- **Summary**: Initialized Flutter project with package name `com.bankai.bankai_basketball`. Added approved dependencies (`flutter_riverpod`, `go_router`, `drift`, `drift_flutter`, `sqlite3_flutter_libs`, `path_provider`, `uuid`, `intl`, `drift_dev`, `build_runner`). Created project folder architecture, theme tokens with brand colors (Ice Silver, Deep Aubergine, Marigold), GoRouter with `StatefulShellRoute.indexedStack`, 5 placeholder tabs (Home, Train, Challenges, Progress, Profile), and foundational Drift database setup.
- **Verification**: `dart format` clean (15 files), `flutter analyze` clean (0 errors, 0 warnings), `flutter test` clean (1/1 passed), Drift `build_runner` code generation succeeded (29 outputs).
- **Status**: Completed.

---

## [2026-11-21] Phase 2: UI Foundation & Design System
- **Role**: UI/UX Designer & Flutter Frontend Developer
- **Milestone**: M1 (Design System), M9 (Home Dashboard Skeleton)
- **PRD Reference**: Sections 11.1 (Home Spec), 12 (UI/UX Design System)
- **Summary**: Implemented design tokens for typography (Display, Headline, Title, Body, Labels) and 4 dp spacing grid. Built reusable UI component suite (`BankaiPrimaryButton`, `BankaiSecondaryButton`, `BankaiCard`, `BankaiHeroCard`, `BankaiSectionHeader`, `BankaiStatTile`, `BankaiProgressBar`, `BankaiChip`, `BankaiEmptyState`). Built the full responsive Home dashboard skeleton (max width 600 dp) featuring the Welcome/XP section, Today's Workout hero card, 3 training summary stat tiles, weekly activity 7-day strip, active challenge preview, and recent workout cards. Polished the 5-tab navigation bar with distinct active indicators and updated all tab placeholder screens.
- **Verification**: `dart format` clean (24 files), `flutter analyze` clean (0 errors, 0 warnings), `flutter test` clean (1/1 passed covering Home sections and 5-tab navigation).
- **Status**: Completed.

---

## [2026-11-22] Phase 3: Train Tab — Drill Library, Filtering, Drill Details & Custom Workout Builder
- **Role**: Training Library Developer & Flutter Frontend Developer
- **Milestone**: M3 (Content Loaders), M5 (Training Library UI), M13 (Custom Workout Builder)
- **PRD Reference**: Sections 11.2 (Train Screen Spec), 11.4 (Drill Details), 11.5 (Workout Builder Bottom Sheet), 13 (Content Library Schema)
- **Summary**: Implemented complete, functional Train tab.
  1. **Drill Library & Data**: Built `Drill` and `WorkoutBuilderItem` models, `assets/content/drills.json` (13 basketball drills across shooting, ball handling, finishing, defense, athleticism, conditioning), and `DrillRepository` with offline fallback catalog.
  2. **Filtering & Search**: Riverpod `drillSearchQueryProvider`, `selectedCategoryFilterProvider`, `selectedDifficultyFilterProvider`, and derived `filteredDrillsProvider`.
  3. **Drill Detail Screen**: Subroute `/train/drill/:id` in `lib/app/router.dart` displaying equipment, targets, coaching tips, instructions, and "Add to Builder" action.
  4. **Workout Builder**: `WorkoutBuilderNotifier` for adding/toggling/reordering/removing drills, dynamic duration calculation, floating dock (`WorkoutBuilderBottomBar`), and modal bottom sheet (`WorkoutBuilderSheet`) with `ReorderableListView` and set adjusters.
- **Verification**:
  - `flutter analyze`: `No issues found!` (0 errors, 0 warnings).
  - `test/features/train/drill_providers_test.dart`: 10/10 passed.
  - `test/widget_test.dart`: 1/1 passed (Home, 5-tab navigation, Train search, category filter, drill details navigation, and workout builder sheet flow).
- **Status**: Completed.

---

## [2026-11-22] Phase 4: Workout Execution & Workout Engine
- **Role**: Workout Engine Developer
- **Milestone**: M6 (Workout Engine), M7 (In-Memory Session Lifecycle)
- **PRD Reference**: Sections 11.6 (Workout Runner Spec), 11.7 (Workout Summary), 14 (Workout System & Runner Architecture)
- **Summary**: Implemented the complete guided workout execution engine and runner UI.
  1. **Domain Models**: Built `Workout`, `WorkoutItem`, `DrillResult`, and `WorkoutSessionResult` models.
  2. **State Machine (`WorkoutRunner`)**: Pure Dart state machine managing lifecycle phases (`preview` -> `drillActive` <-> `resting` -> `finished`/`paused`). Handles timestamp-based countdowns (`DateTime` targets), rep completion, on-the-fly drill modifications (`WorkoutModifySheet`), rest extensions (`+15s`), and early exits (`WorkoutEndDialog`).
  3. **State Management**: Built `WorkoutRunnerNotifier` (`workoutRunnerProvider`) using the Riverpod 3.x Notifier pattern with ticker pulse and haptic feedback triggers.
  4. **Runner UI Suite**: Built `WorkoutRunnerScreen`, `RunnerProgressBar`, `RunnerTimerDisplay`, `RunnerRestView`, and `WorkoutSummaryScreen`.
  5. **Navigation**: Registered top-level `/workout/runner` and `/workout/summary` routes in `lib/app/router.dart`. Integrated "START WORKOUT" from Workout Builder Sheet and "START DRILL" from Drill Details Screen to initialize and launch the runner.
- **Verification**:
  - `flutter analyze`: `No issues found!` (0 errors, 0 warnings).
  - `test/features/workout/workout_runner_test.dart`: 11/11 passed.
  - `test/features/train/drill_providers_test.dart`: 10/10 passed.
  - `test/widget_test.dart`: 1/1 passed (includes full builder-to-runner lifecycle).
  - Total test suite: 22/22 tests passed.
- **Status**: Completed.

---

## [2026-12-12] Visual Redesign: "Midnight Practice Gym / Courtside Scoreboard"
- **Role**: UI/UX Designer
- **Milestone**: M1 (Design System), plus visual pass over M4, M5, M6, M7, M8, M9, M10, M11, M12, M13
- **PRD Reference**: Sections 12.1 to 12.4 (design system, typography, themes, accessibility), 11.1 to 11.9 (screen specs)
- **Summary**: Rebuilt the visual language around court geometry and scoreboard numerals. Court baselines, paint wash and a marigold tick replace uniform bordered cards; content sits on hairlines with open spacing. Marigold is the only light source, Barlow Condensed carries numerals and displays, Inter carries body copy.
  1. **Tokens and themes**: Rewrote `app_colors.dart` with court/brand tokens, `app_typography.dart` with the two family scale, `app_theme.dart` with M3 light and dark component themes (buttons, inputs, dialogs, sheets, snackbars, nav, chips).
  2. **Shared widgets**: `BankaiCard` gained a painted accent stripe and `BankaiHeroCard` a forced dark inner theme; added `BankaiStepButton`; restyled buttons, chips, stat tiles, section headers, progress bar, empty state and court line decoration. Added the scoreboard bottom nav in `lib/app/shell_scaffold.dart`.
  3. **Fonts**: Bundled Inter 400/500/600/700 and Barlow Condensed 500/600/700/800 with their OFL licences under `assets/fonts/` and registered them in `pubspec.yaml` (PRD 12.3 offline requirement).
  4. **Screens**: Home, Train and all train subviews, workout runner (preview, active, paused, rest, timer, progress), summary, end dialog, shooting log sheet, modify sheet, Challenges, Progress and session detail, Profile, edit profile, settings, achievements and XP rules.
  5. **Tests touched**: only `test/features/progress/dashboard_screens_test.dart` scroll helpers were adjusted to reach the redesigned home sections; every pinned string, key and interaction used by existing tests was preserved.
- **Verification**:
  - `dart format lib test`: clean.
  - `flutter analyze`: 4 pre-existing `prefer_initializing_formals` infos in the owner's `lib/data/repositories/workout_completion_service.dart` (untracked file, not edited); 0 errors and 0 warnings otherwise.
  - `flutter test --concurrency=1`: 118/118 passed.
  - Render check: a temporary golden harness loaded the bundled fonts and rendered Home (dark and light), Train, Challenges, Progress, Profile, Settings, drill detail, workout detail and the app shell at 390x844 logical pixels. All nine screen renders completed with no overflow or paint exceptions; the harness and its PNGs were deleted afterwards. Screenshot review could not be done visually in this environment.
  - Not run: `flutter build apk --debug`, blocked by a Gradle/AGP error in `jni_flutter` unrelated to this work; `flutter run -d windows`, no desktop project configured.
- **Status**: Completed, uncommitted.

---

## [2026-12-12] Android Launcher Icon & APK Build
- **Role**: UI/UX Designer
- **Milestone**: M1 (Design System)
- **PRD Reference**: Section 12 (UI/UX Design System)
- **Summary**: Replaced Android launcher icons at all five mipmap densities with versions generated from the owner's `basketballicon.jpg`; retained the JPEG as the source asset.
- **Verification**: `flutter build apk --debug` succeeded; output: `build/app/outputs/flutter-apk/app-debug.apk`.
- **Status**: Completed.

---

## [2026-12-13] Content Simplification & Screen Polish
- **Role**: UI/UX Designer (with Training Library, Challenges and Progress edits)
- **Milestone**: M5 content, M9 to M12 screen polish
- **PRD Reference**: Section 12 (design system), 11.2, 11.8, 11.9, 11.10, 13 (content), 17.2 (no fake metrics)
- **Summary**:
  1. **Content**: Replaced 42 drills with 14 curated drills in three tiers (5 beginner, 4 intermediate, 3 advanced, plus 2 single drills that keep Passing and Athleticism covered). Replaced 13 workouts with 4: Quick Warmup (8 min), Beginner Fundamentals (15 min), Scoring & Handles (20 min), Game Conditioning (24 min). Updated `assets/content/drills.json`, `assets/content/workouts.json`, `defaultDrillCatalog` and `defaultWorkoutCatalog` to stay in sync.
  2. **Train**: Only one discovery section shows per tab (skill grid on Drills, recommended rail on Workouts), so cards sit near the top. The second filter chip row now hides behind one MORE pill.
  3. **Progress**: New `ProgressEmptyState` preview (ghost bars and activity dots, no fake numbers) with a START TRAINING button that goes to `/train`.
  4. **Challenges**: Cards show a coaching cue plus a START DRILL action that opens the matched drill detail route (`challenge_drill_hint.dart` map). Removed the duplicated period footer.
  5. **Profile**: List bottom padding now clears the bottom navigation bar.
  6. **Theme**: `appBarTheme.systemOverlayStyle` set per brightness so status bar icons stay dark on the light Ice Silver background.
- **Verification**:
  - `dart format lib test/...`: clean on the final pass. One pass reformatted `test/widget_test.dart` after its edit.
  - `flutter analyze`: no new issues from this work. Existing: 4 `prefer_initializing_formals` infos in `workout_completion_service.dart`; 5 errors in the untracked scratch file `test/tmp_text_scale_test.dart`, which was already broken and is not part of this change.
  - `flutter test test/features/train test/features/progress`: 37/37 passed. `flutter test test/app_integration_test.dart test/domain test/data test/features/workout`: 69/69 passed. `flutter test test/widget_test.dart`: passed after updating drill names to the new catalog.
  - Not run: device run or screenshots, no device or desktop target in this environment.
- **Status**: Completed, uncommitted.

### Follow-up: cones filter removed and D: disk setup
- Removed the CONES pill from the Train equipment filters; no curated drill needs cones.
- New `run_tests.bat` runs format, analyze and test with `TMP`, `TEMP`, `PUB_CACHE` and `GRADLE_USER_HOME` on `D:`. The same env was used for the verified runs below.
- Verified on the Android emulator (`bankai_pixel`, debug APK): Home, Train (14 drills, one filter row, MORE row has no CONES), Progress empty state, Challenges cue and START DRILL to drill detail, Profile bottom clear of the nav bar.
- `flutter test test/features/train test/features/progress test/widget_test.dart`: 38 passed with the D: temp folder.
- Blocker: `C:` has about 1.6 GB free, which starves the Windows page file. The Dart compiler and the emulator both die from memory errors while C: stays full.

---

## [2026-12-13] Personalized Onboarding & Smart Training Plan
- **Role**: Flutter Frontend Developer (with Training Library and Profile edits)
- **Milestone**: M4 onboarding, M5 training library, M9 Home
- **PRD Reference**: FR-01 to FR-04, FR-11, FR-14, AC-01; AGENTS sections 4, 8, 9
- **Summary**:
  1. **Onboarding**: `OnboardingScreen` is now a seven step journey: Welcome, Name, Position, Goals, Weaknesses, Training Focus, Plan. Each question step has a Back button, a `STEP n OF 7` indicator, per step Skip, and answers stay in state when the player moves backwards. The footer button is always visible.
  2. **Collected data**: username and emblem, position (single select, optional), skill level, weekly session goal, goals (multi select of the 8 categories), weaknesses (multi select of 9), training focus (multi select of 8). `kGoalOptions`, `kWeaknessOptions`, `kFocusOptions` and `kPositionOptions` live in `lib/features/onboarding/models/onboarding_options.dart`.
  3. **Persistence**: `PlayerProfile` gained `weaknesses` and `focusCategories`. Drift `Profiles` gained `weaknesses` and `focus_categories` (JSON text), schema version 1 to 2 with `onUpgrade` adding both columns through `Migrator.addColumn`. No table is dropped and no existing row is rewritten.
  4. **Plan engine**: `TrainingPlanBuilder` (pure Dart, `lib/domain/rules/training_plan_builder.dart`) scores every catalog drill: weakness 6, goal 4, focus 3, position 2, difficulty fit 4/2/-8, keyword bonus 3. It keeps at most two drills per category, forces at least three categories when the catalog allows it, and ranks workouts with the existing `WorkoutRecommender`. Output is a `TrainingPlan` (welcome line, priorities, drills, workouts, estimated minutes).
  5. **Generated plan screen**: tapping BUILD MY PLAN waits for the real drill and workout assets (5 s timeout), builds the plan, and shows it in the same screen. Nothing is saved until START TRAINING, so an abandoned flow leaves no half profile. The router then sends the player to Home.
  6. **Home**: today's workout now comes from the plan, with a RECOMMENDED chip, and a compact priority strip under the player header.
  7. **Train**: the Drills tab shows a RECOMMENDED FOR YOU rail built from the plan; browsing and filters are unchanged.
  8. **Profile**: shows position, goals, working-on weaknesses and training focus. `EditProfileScreen` can change weaknesses and training focus; the plan recomputes because `personalizedTrainingPlanProvider` reads the profile.
- **Verification**:
  - `dart format` on every touched file: no changes after the final pass.
  - `flutter analyze`: no new issues. Existing: 4 `prefer_initializing_formals` infos, and 5 errors in the untracked scratch file `test/tmp_text_scale_test.dart` that was already broken.
  - `flutter test test/features test/domain test/data test/widget_test.dart test/app_integration_test.dart`: 130 passed.
  - New tests: `test/domain/rules/training_plan_builder_test.dart` (8 cases: PG/SG/C matching, skipped answers, difficulty respect, no duplicates, category spread, determinism, empty catalog); `test/data/profile_onboarding_persistence_test.dart` (save/load round trip and a real schema 1 to 2 upgrade on a temporary SQLite file); onboarding widget tests cover step navigation, name validation, single select position, multi select goals and weaknesses, back preserving answers, skip-everything path, save on START TRAINING, and editing preferences.
  - `flutter build apk --debug`: succeeded (incremental rerun 33.6 s after the first cold build).
  - Not run: emulator or device walkthrough, no device was attached while the tests ran, so the new onboarding screens were not seen on screen.
- **Status**: Completed, uncommitted.

---

## [2026-12-13] Cleaner UI: removed redundant description lines
- **Role**: UI/UX Designer (with small edits in Home, Train, Profile and Onboarding widgets)
- **Milestone**: visual cleanup pass
- **PRD Reference**: section 12 design system, NFR readability; AGENTS section 5 rules 7 and 8
- **Summary**:
  1. Removed the short description sentence under the title where the title already tells the user what the screen or card is. No text content, data, colour or layout token changed.
  2. `DrillCard` and `WorkoutCard` now show category, name and meta only. The two line description was removed.
  3. Home: removed the today's workout description inside the hero card, the line under "Complete your first workout", and the line under "No workouts logged yet".
  4. Train: removed the category description in the `CategoryDetailScreen` hero, and the drill and workout description in the two detail heroes.
  5. Profile: removed the sentence under "Complete Your Player Profile".
  6. Onboarding welcome: removed the intro paragraph and the sub lines in the three numbered rows. `_IntroHighlightRow` no longer takes `subtitle` or `secondaryColor`.
  7. Kept descriptions that carry real information: challenge goals, XP rules, settings export and reset warnings, achievements, and empty state hints.
- **Files changed**: `lib/features/train/widgets/drill_card.dart`, `lib/features/train/widgets/workout_card.dart`, `lib/features/train/screens/category_detail_screen.dart`, `lib/features/train/screens/drill_detail_screen.dart`, `lib/features/train/screens/workout_detail_screen.dart`, `lib/features/home/screens/home_screen.dart`, `lib/features/profile/screens/profile_screen.dart`, `lib/features/onboarding/screens/onboarding_screen.dart`
- **Verification**:
  - `dart format --set-exit-if-changed`: no changes.
  - `flutter analyze`: no new issues. Existing: 4 `prefer_initializing_formals` infos, and 5 errors in the untracked scratch file `test/tmp_text_scale_test.dart` that was already broken.
  - `flutter test test/features/train test/features/progress test/features/profile test/widget_test.dart`: 51 passed.
  - Not run: emulator or device walkthrough. The new spacing was not seen on screen.
- **Status**: Completed, uncommitted.

---

## [2026-12-13] Visual enhancement: photography, plan loader, motion
- **Role**: UI/UX Designer (visual pass only, no logic changes)
- **Milestone**: visual polish between M9 and M14
- **PRD Reference**: section 12 design system, AC-01 onboarding, NFR offline
- **Summary**:
  1. **Photography**: added 18 real Pexels photos as local WebP (1200x800 banners, 640x480 tiles, 652 KB total, quality 68 to 72). Sources and licenses are in `assets/images/photos/CREDITS.md`. New `AppImages` maps position codes and category ids to files.
  2. **New widgets**: `BankaiPhoto` (bundled image plus plum scrim and fade-in), `BankaiReveal` (fade and lift entrance with stagger, off when the platform asks for reduced motion), and `PlanBuildingView` (rotating basketball inside a progress ring, crossfading messages, phase dots).
  3. **Where photos appear**: onboarding welcome hero, the five position cards, a three-photo strip on the goals step, the Today's Workout hero on Home, the drill, category and workout detail heroes, drill list cards (thumbnail) and the skill category grid (thumbnail).
  4. **Plan generation**: `BUILD MY PLAN` now shows `PlanBuildingView` and drives four real phases: reading the drill catalog, reading the workout catalog, then running `TrainingPlanBuilder`. Each phase holds 420 ms minimum so the labels are readable. No fake AI claims and no hidden long delay. Plan rows reveal with a stagger.
  5. **Motion**: router detail routes use a 260 ms fade and lift page transition, primary and secondary buttons scale to 0.98 while pressed, onboarding option cards scale and animate over 160 ms, and Home sections fade in with a stagger.
  6. `BankaiHeroCard` gained optional `imageAsset` and `imageAlignment`.
- **Files changed**: created `lib/core/constants/app_images.dart`, `lib/core/widgets/bankai_photo.dart`, `lib/core/widgets/bankai_reveal.dart`, `lib/features/onboarding/widgets/plan_building_view.dart`, `assets/images/photos/*.webp`, `assets/images/photos/CREDITS.md`; modified `pubspec.yaml`, `lib/app/router.dart`, `lib/core/widgets/bankai_card.dart`, `lib/core/widgets/bankai_buttons.dart`, `lib/features/onboarding/screens/onboarding_screen.dart`, `lib/features/onboarding/widgets/onboarding_selection.dart`, `lib/features/onboarding/widgets/training_plan_preview.dart`, `lib/features/home/screens/home_screen.dart`, `lib/features/train/screens/category_detail_screen.dart`, `lib/features/train/screens/drill_detail_screen.dart`, `lib/features/train/screens/workout_detail_screen.dart`, `lib/features/train/widgets/drill_card.dart`, `lib/features/train/widgets/skill_category_grid.dart`.
- **Verification**:
  - `dart format`: applied.
  - `flutter analyze`: no new issues. Existing: 4 `prefer_initializing_formals` infos and 5 errors in the untracked scratch file `test/tmp_text_scale_test.dart`.
  - `flutter test test/features test/domain test/data test/widget_test.dart test/app_integration_test.dart`: 130 passed.
  - `flutter build apk --debug`: see the task report.
  - Not run: device or emulator walkthrough, so the new images and motion were not seen on screen.
- **Status**: Completed, uncommitted.

---

## [2026-12-13] Lightweight release build
- **Role**: Project Architect (build configuration only, no app logic change)
- **Milestone**: M14 release preparation
- **PRD Reference**: NFR performance, section 22 release build under 40 MB
- **Summary**:
  1. Release builds now run R8 code shrinking and resource shrinking (`isMinifyEnabled`, `isShrinkResources` in `android/app/build.gradle.kts`) with keep rules in `android/app/proguard-rules.pro` for the Flutter engine and plugins.
  2. Removed the unused `cupertino_icons` dependency.
  3. Subset the eight bundled fonts (Inter and Barlow Condensed) to Latin, punctuation, currency, arrow and symbol ranges. Font folder went from 2.1 MB to 1.4 MB with the same glyphs the app shows.
  4. Built per ABI release APKs, so each device downloads only its own native code.
- **Files changed**: modified `android/app/build.gradle.kts`, `pubspec.yaml`, `pubspec.lock`, `docs/progress/PROGRESS.md`; created `android/app/proguard-rules.pro`.
- **Verification**:
  - `flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols`: succeeded. arm64 20.4 MB, armeabi-v7a 17.8 MB, x86_64 21.8 MB.
  - `flutter build apk --release --obfuscate --split-debug-info=build/symbols`: succeeded, universal APK 56.4 MB.
  - `flutter analyze`: no new issues.
  - Installed the x86_64 release APK on the `bankai_pixel` emulator and launched it: cold start 6.5 s, no crash in logcat, Home screen rendered with fonts and photos. The minified build was checked, not the arm64 build.
- **Status**: Completed, uncommitted.

---

## [2026-12-20] Flutter 3.50 compatibility and validation cleanup
- **Role**: Project Architect
- **Milestone**: PR branch validation / M14 quality check
- **PRD Reference**: AGENTS sections 4, 6, 22; PRD is intentionally not tracked in this branch.
- **Summary**: Replaced deprecated Flutter Material imports with the official `material_ui` package, declared its existing resolved version directly, formatted the branch, and adjusted `WorkoutCompletionService` constructor initialization without changing its public named arguments.
- **Verification**: `dart format --set-exit-if-changed .` clean; `flutter analyze` reports no issues; `flutter test` passed all 130 tests; `flutter build apk --debug` succeeded.
- **Status**: Completed in the local validation worktree; not pushed.
