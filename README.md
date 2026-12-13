# BANKAI BASKETBALL — Offline Basketball Training App

> Answer a few questions about your game. BANKAI BASKETBALL builds your training plan on the phone, guides you through each workout with a timer, and tracks your XP, streak, and challenges — with no account and no internet.

Built as a university semester project (Mobile Application Development). Android first. Runs fully offline on the phone.

---

## What it does

BANKAI BASKETBALL gives you a personal training plan and a guided way to follow it, in three parts:

| Part | What you get |
|------|-------------|
| **Personal Plan** | A plan built from your position, level, goals, weaknesses, and training focus |
| **Guided Workouts** | Ready workouts and a custom builder, run with countdown, rest timer, pause, skip, and modify |
| **Drills Library** | 14 drills in 8 skills, with search, difficulty filters, and coaching tips |
| **Progress & Rewards** | XP, levels, streaks, achievements, daily/weekly challenges, and real training history |

Every finished session is saved on the phone. Your XP, level, and streak come from that saved history.

---

## Features

- Seven-step onboarding: welcome, name and emblem, position, goals, weaknesses, training focus, plan preview
- Plan built on the device by a pure Dart rule — no server, no AI service, no waiting for a network
- Loading screen tied to the real work: read drills, read workouts, build your plan
- Guided runner: countdown, rest timer (+15s), pause, skip, modify, finish early, resume after leaving
- Custom workout builder: add drills, change sets, reorder, see the duration
- Recommended for You rail in Train, and Today's Workout on Home, both from your plan
- Challenges with a coaching cue and a START DRILL button to the matching drill
- Progress from real data only — minutes, weekly activity, category use, session history. No fake calories or fake stats
- Light and dark themes. Real court photography. Bundled fonts, no downloads
- Profile export through the system share sheet, only when you tap it

---

## Quick Start

```bash
# 1. clone the repo
git clone https://github.com/aneeqakazmi137/bankai-basketball.git
cd bankai-basketball

# 2. get packages
flutter pub get

# 3. run on a phone or emulator
flutter run
```

### Requirements

| Item | Notes |
|------|-------|
| Flutter SDK | Stable channel, Dart included |
| Android SDK | For Android builds and emulator |
| Device / emulator | Android phone, or the `bankai_pixel` emulator |

No API keys. No `.env` file. No account.

---

## How it works

```
Onboarding answers
        │
        ▼
TrainingPlanBuilder        ← pure Dart rule, runs on the phone
  scores every drill: weakness, goal, focus, position fit, difficulty fit
        │
        ▼
Your TrainingPlan          ← drills, workouts, priorities, estimated minutes
        │
        ▼
Home + Train               ← Today's Workout, Recommended for You
        │
        ▼
Workout Runner             ← countdown, rest, pause, skip, modify
        │
        ▼
WorkoutCompletionService   ← saves the session in one transaction
        │
        ▼
XP · Level · Streak · Achievements · Challenges · Progress
```

### The plan rule

```
Your profile (position, level, goals, weaknesses, focus)
   │
   ▼
Score each drill in the built-in library
   │  weakness match, goal match, focus match, position fit, difficulty fit
   ▼
Keep the best drills (spread across categories, no duplicates)
   │
   ▼
Rank the 4 ready workouts for your level
   │
   ▼
TrainingPlan shown in onboarding, then used on Home and Train
```

### Saving a workout

```
Finished or ended workout
   │
   ▼
Session result list built by the runner
   │
   ▼
WorkoutCompletionService writes everything in one transaction
   │
   ▼
XP, achievements, and challenges update from the saved session
```

---

## Tech Stack

No backend is used. All models are served from the phone itself: bundled JSON content and a local SQLite database.

| Area | Choice | Used for |
|------|--------|----------|
| Framework | Flutter / Dart | Android-first app UI |
| State | `flutter_riverpod` | Providers and notifiers |
| Navigation | `go_router` | Tabbed shell and detail routes |
| Database | Drift on SQLite | Profile, sessions, snapshots, scores |
| Charts | `fl_chart` | Progress charts |
| Utilities | `uuid`, `intl`, `wakelock_plus`, `share_plus`, `path_provider` | IDs, dates, screen wake lock, export |
| Testing | `flutter_test`, `mocktail` | Unit and widget tests |
| Build | R8 minify + resource shrink | Small release APK |

---

## Screens & Routes

| Path | Screen |
|------|--------|
| `/onboarding` | Seven-step onboarding and plan preview |
| `/home` | Home dashboard, Today's Workout, weekly strip |
| `/train` | Drill and workout library |
| `/train/category/:category` | Drills in one skill |
| `/train/drill/:id` | Drill detail |
| `/train/workout/:id` | Workout detail |
| `/workout/runner` | Guided workout runner |
| `/workout/summary` | Workout summary and XP |
| `/challenges` | Daily and weekly challenges |
| `/progress` | Progress charts and history |
| `/progress/session/:id` | One saved session |
| `/profile` | Profile, achievements, settings |
| `/profile/edit` | Edit profile and training preferences |
| `/profile/settings` | Settings, export, reset |
| `/profile/settings/xp-rules` | How XP works |

---

## Running Tests

```bash
flutter test                                        # all tests
flutter test test/domain test/data                  # rules and storage
flutter test test/features/train test/features/progress
```

Additional checks:

```bash
dart format --set-exit-if-changed .   # format clean
flutter analyze                       # no new issues
```

Regenerate database code only after a schema change:

```bash
dart run build_runner build --delete-conflicting-outputs
```

---

## Project Structure

```
lib/
  main.dart        — app entry point
  app/             — router, providers, shell scaffold
  core/            — theme tokens, strings, colors, shared widgets
  domain/          — models and pure Dart rules (plan, XP, level, streak, challenges)
  data/            — Drift database, content loaders, repositories
  features/
    onboarding/    — seven-step onboarding and plan building screen
    home/          — dashboard
    train/         — library, drill/workout detail, builder
    workout/       — runner, rest view, summary
    challenges/    — daily/weekly challenges
    progress/      — charts, history, session detail
    profile/       — profile, edit, achievements, settings, XP rules

assets/
  content/         — drills.json, workouts.json, challenge_templates.json, achievements.json
  fonts/           — Inter and Barlow Condensed, bundled offline
  images/photos/   — real court photography in WebP

test/              — unit, widget, and repository tests
docs/progress/     — development log (PROGRESS.md)
```

---

## Content

| File | Content |
|------|---------|
| `assets/content/drills.json` | 14 drills, 8 skills, 3 difficulty levels |
| `assets/content/workouts.json` | 4 workouts: 8, 15, 20, and 24 minutes |
| `assets/content/challenge_templates.json` | Daily and weekly challenge templates |
| `assets/content/achievements.json` | Achievement definitions |

Skills: ball handling, shooting, finishing, passing, footwork, defense, athleticism, conditioning.

---

## Limits

| Resource | Cap / value |
|----------|-------------|
| Drills in library | 14 |
| Ready workouts | 4 (8 to 24 minutes) |
| Release APK (arm64) | about 20 MB |
| Release APK (universal) | about 56 MB |
| Network at runtime | None |
| Account | None |

---

## Build the Release APK

```bash
# Recommended: one small APK per CPU type
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols

# Universal APK for any Android phone
flutter build apk --release --obfuscate --split-debug-info=build/symbols
```

Output: `build/app/outputs/flutter-apk/`. On most modern phones, install `app-arm64-v8a-release.apk`.

---

## Security Notes

- All data stays on the phone. The app makes no network calls.
- No API keys, tokens, passwords, or keystores are stored in the repo.
- Export happens only when you tap Share in Settings.
- Android backup is disabled for app data.

---

## Design

- **Colors:** Ice Silver `#DDE3E8` · Deep Aubergine `#3A0F34` · Marigold `#EAAA00`
- **Fonts:** Barlow Condensed for display and numbers, Inter for body text
- **Photos:** real photography from Pexels, compressed to WebP — see `assets/images/photos/CREDITS.md`
- **Motion:** fade/lift page transitions, staggered cards, press scale on buttons. Reduced motion is respected.

---

## License

MIT — see [LICENSE](LICENSE).

Third-party licenses: fonts are under the SIL Open Font License. Photos are under the Pexels License (see `assets/images/photos/CREDITS.md`).
