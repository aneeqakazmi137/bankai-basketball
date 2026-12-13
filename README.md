# BANKAI BASKETBALL

**An offline basketball training coach in your pocket. Answer a few questions, get a plan that fits your game, and train with a guided timer.**

> No account. No internet. No fees. Your data never leaves your phone.

---

## The Idea

Most training apps ask you to pay, sign up, or watch videos before you can do one drill. BANKAI BASKETBALL works in the opposite way:

- You answer short questions about your position, level, goals, weaknesses, and training time.
- The app builds your plan on your phone. It does not send your data to a server. There is no server.
- You train with a guided runner. It counts down each drill, paces your rest, and saves your result.

This is a university semester project for Mobile Application Development. It is offline-first, free to run, and simple enough to explain in a viva.

## What You Can Do

### Get your personal plan
- Seven-step onboarding: name, position, goals, weaknesses, training focus, and plan preview.
- A short loading screen linked to the real work: read drills, read workouts, build your plan.
- Change your goals or weaknesses in Profile later. Your plan rebuilds itself.

### Train with a guide
- **14 drills** in 8 skills: ball handling, shooting, finishing, passing, footwork, defense, athleticism, conditioning.
- **4 workouts:** Quick Warmup (8 min), Beginner Fundamentals (15 min), Scoring & Handles (20 min), Game Conditioning (24 min).
- **Custom builder:** pick your own drills and sets.
- **Guided runner:** countdown, rest timer, pause, skip, modify, finish early. It resumes if you leave mid-workout.
- **Personal picks:** Home shows today's workout from your plan. Train shows a Recommended for You rail.

### Stay consistent
- XP, levels, daily streaks, achievements, and daily/weekly challenges.
- Progress screen with real data only: minutes, weekly activity, category breakdown, and session history.
- Light and dark themes, with real court photography.

## How It Works

    Your answers -> TrainingPlanBuilder -> Your plan
                                               |
                                               v
                              Home + Train recommendations
                                               |
                                               v
                                  Guided workout runner
                                               |
                                               v
                         XP - Level - Streak - Achievements

The code has three simple layers:

1. **Domain** (`lib/domain/`) — pure Dart rules: plan scoring, XP, levels, streaks, achievements, challenges.
2. **Data** (`lib/data/`) — Drift/SQLite database and bundled JSON content. No network layer.
3. **Features** (`lib/features/`) — screens and providers, one folder per tab.

A session is saved in one transaction. XP, level, and streak come from your saved history. The app never stores them as counters.

## Tech Stack

| Area | Choice |
|---|---|
| Framework | Flutter / Dart, Android first |
| State | flutter_riverpod |
| Navigation | go_router |
| Database | Drift on SQLite |
| Charts | fl_chart |
| Utilities | uuid, intl, wakelock_plus, share_plus, path_provider |
| Testing | flutter_test, integration_test, mocktail |

Not used: Firebase, backend, accounts, ads, analytics, crash SDKs, paid APIs, or downloads at runtime. Everything ships inside the APK.

## Project Structure

    bankai_basketball/
    |-- assets/content/      drills, workouts, challenges, achievements (JSON)
    |-- assets/fonts/        Inter + Barlow Condensed (bundled offline)
    |-- assets/images/photos/ real court photos (WebP)
    |-- lib/main.dart
    |-- lib/app/             app, router, providers, shell
    |-- lib/core/            theme, strings, shared widgets
    |-- lib/domain/          models and pure Dart rules
    |-- lib/data/            database, content loaders, repositories
    |-- lib/features/        onboarding, home, train, workout, challenges, progress, profile
    |-- test/
    |-- docs/progress/       development log

## Run It

You need the Flutter SDK, Android SDK, and a phone or emulator.

    git clone https://github.com/aneeqakazmi137/bankai-basketball.git
    cd bankai-basketball
    flutter pub get
    flutter run

Check the code:

    dart format --set-exit-if-changed .
    flutter analyze
    flutter test

Run this only after a database schema change:

    dart run build_runner build --delete-conflicting-outputs

## Build the Release APK

Release builds shrink the code and split it by CPU type. Each phone gets only the APK it needs.

Recommended, about 20 MB for most modern phones:

    flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols

Universal APK for any phone, about 56 MB:

    flutter build apk --release --obfuscate --split-debug-info=build/symbols

Find the APK in `build/app/outputs/flutter-apk/`. On most phones, install `app-arm64-v8a-release.apk`.

## Design

- **Colors:** Ice Silver `#DDE3E8`, Deep Aubergine `#3A0F34`, Marigold `#EAAA00`
- **Fonts:** Barlow Condensed for numbers and titles, Inter for body text
- **Look:** practice gym and courtside scoreboard. Real photos only. No anime characters or copyrighted artwork.

## Credits

- **Photos:** Pexels, free to use. See `assets/images/photos/CREDITS.md`.
- **Fonts:** Inter and Barlow Condensed, SIL Open Font License.
- **All drills and text:** original work for this project.

## Status

- Done: onboarding, personal plan, guided workouts, challenges, progress, profile, light/dark themes, lightweight release APKs.
- Still to do: full walkthrough of the new look on a real phone.

Development log: `docs/progress/PROGRESS.md`
