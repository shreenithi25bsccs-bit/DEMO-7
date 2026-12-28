# HobbyHunt — Implementation Plan

## Goal

**Statement:** A hobby discovery app for people who feel stuck or bored. A short interest quiz suggests hobbies, each with a seven-day beginner challenge and a cheap starter list, and users log how each activity made them feel to find what they enjoy most.

**Outcome:** Bored or stuck users discover hobbies they enjoy through a short interest quiz. Seven-day beginner challenges, cheap starter lists and mood logging show what suits them.

**Prompt 1 (scope constraint):** Keep the app simple and friendly with **only three main activities — Drawing, Mandala Art, Makeup Artist** — and make all three easy and fun to use. No extra hobbies, no login, no ads, no purchases, no network dependency.

## Screens & Bottom Navigation

Bottom navigation (4 tabs): **Home · Quiz · Play · Mood**

| Screen | One-line purpose |
|---|---|
| `HomeScreen` | Warm greeting, "How are you feeling today?" mood check-in, 3 big friendly activity cards (Drawing, Mandala Art, Makeup Artist) and current 7-day challenge progress. |
| `QuizScreen` | 4 quick, playful questions (mood/energy, time, budget comfort, creative vibe) → one of the 3 activities with a friendly reason and a "Start my 7-day challenge" button. |
| `ChallengeScreen` | The chosen activity's 7-day beginner challenge (one 5–10 min task per day), cheap starter list with tick-off items, and quick "How did it feel?" mood logging after each day. |
| `StudioScreen` | Easy, fun creative play for the selected activity, switching between `DrawingCanvas`, `MandalaCanvas` and `MakeupCanvas`, plus a small "My creations" strip. |
| `MoodScreen` | Simple mood history and a friendly "What suits you" ranking of the 3 activities based on logged feelings, so users see what actually lifts their mood. |

## Data Model & Local Persistence (offline-first)

All state lives on-device; no accounts, no API calls.

- `Hobby` — static catalog of exactly 3 items: `drawing`, `mandala`, `makeup` (name, tagline, emoji, accent color, quiz weights, 7 `ChallengeDay`s, 3–4 `StarterItem`s with approximate low cost, and a studio prompt per day).
- `ChallengeDay` — `day (1..7)`, `title`, `minutes`, `funPrompt`, `tip`.
- `StarterItem` — `name`, `approxCost`, `note`, `owned`.
- `QuizAnswer` — `questionId`, `optionId`; scoring sums option weights across the 3 hobbies and picks the top match (tie-break by most recent mood / friendly default).
- `MoodEntry` — `id`, `hobbyId`, `day`, `score (1..5)`, `emoji`, `tags`, `note`, `createdAt`.
- `ChallengeProgress` — `hobbyId`, `active`, `completedDays (Set<int>)`, `startedAt`.
- `SavedCreation` — `id`, `hobbyId`, `pngBase64`, `createdAt` (capped to the last 12 creations to stay small).

**Persistence:** `shared_preferences` with JSON serialization via a single `HobbyHuntStore` (`load()` / `save()`), wrapped in `ChangeNotifier` + `Provider` (or `InheritedNotifier`) so every screen updates immediately. Creations are stored as compressed base64 PNG data in the same store — works identically on Android and Web with no platform-specific file plugin. `flutter test` uses a fake/mock `SharedPreferences` instance.

## Theme & Folder Structure

Material 3, light + dark, system-following with a simple toggle on Home. Warm, calm, friendly palette seeded from soft teal with coral/lavender accents; rounded cards, generous spacing, emoji + Material icons, large tap targets, encouraging micro-copy.

```
IMPLEMENTATION_PLAN.md
Source-Code/
  pubspec.yaml
  test/
    quiz_test.dart
    progress_and_mood_test.dart
    studio_test.dart
  lib/
    main.dart
    app.dart                     # MaterialApp, light/dark ThemeData, AppShell
    theme/app_theme.dart
    data/
      models.dart                # MoodEntry, QuizAnswer, ChallengeProgress, SavedCreation
      hobbies.dart               # 3 hobbies, 4 quiz questions, 7-day tasks, starter lists
      store.dart                 # offline-first HobbyHuntStore + shared_preferences
    widgets/
      app_shell.dart             # bottom navigation (Home, Quiz, Play, Mood)
      hobby_card.dart
      challenge_day_tile.dart
      starter_list_card.dart
      mood_emoji_picker.dart
      creations_strip.dart
    screens/
      home_screen.dart
      quiz_screen.dart
      challenge_screen.dart
      studio_screen.dart
      mood_screen.dart
    studio/
      drawing_canvas.dart        # touch/pointer drawing: palette, brush size, undo, clear, save
      mandala_canvas.dart        # radial symmetry (6/8/12-fold), palettes, undo, clear, save
      makeup_canvas.dart         # friendly face template, eyeshadow/blush/lips/liner swatches, save
```

## Milestones M1 … M6

Each milestone is a working, commit-ready increment: `flutter analyze` → 0 errors, `flutter test` → passes, one real Chrome screenshot.

| Milestone | Delivers | Screenshot | Verification |
|---|---|---|---|
| **M1** | Flutter project (`flutter create . --project-name hobbyhunt --org com.example --platforms=android,web`), Material 3 light/dark theme, 4-tab bottom nav shell, 3-hobby catalog + offline store, friendly Home screen | `assets/screenshots/01-home.png` | `flutter analyze`, `flutter test` (catalog has exactly 3 hobbies, store round-trip) |
| **M2** | 4-question interest quiz, transparent scoring to Drawing / Mandala Art / Makeup Artist, result card with reason and "Start 7-day challenge" CTA | `assets/screenshots/02-quiz.png` | `flutter analyze`, `flutter test` (quiz scoring for all 3 outcomes) |
| **M3** | 7-day beginner challenge per hobby, cheap starter list with tick-off, day completion, mood logging after an activity, challenge progress on Home | `assets/screenshots/03-challenge.png` | `flutter analyze`, `flutter test` (day completion, starter toggle, mood save) |
| **M4** | **Drawing** studio: easy finger/pointer canvas, 8 cheerful colors, 3 brush sizes, undo, clear, save to creations | `assets/screenshots/04-drawing.png` | `flutter analyze`, `flutter test` (studio switch + save) |
| **M5** | **Mandala Art** studio: 6/8/12-fold radial symmetry brush, calming palettes, undo, clear, save | `assets/screenshots/05-mandala.png` | `flutter analyze`, `flutter test` (symmetry painter smoke test) |
| **M6** | **Makeup Artist** studio: one-tap looks (eyeshadow, blush, lipstick, liner) + color swatches + save; Mood screen "What suits you" ranking + final polish | `assets/screenshots/06-makeup.png` | `flutter analyze`, `flutter test` (look apply/clear, mood ranking), final analyze/test |

**Screenshot rule:** `flutter run -d chrome --web-port=8080`, Chrome focused and maximized, whole primary screen captured to `assets/screenshots/NN-short-name.png` in order. If a capture fails, record "screenshot not captured" — never fabricate or reuse one.

**Commit rhythm:** 2 commits per checkpoint via `commit-progression-changelog-builder` (change + `docs(changelog): record progression for <hash>`), with the screenshot referenced in the changelog entry. Target ≥ 20 commits total across Step 1, Step 2, Step 3, M1–M6 and Step 5.

## Verification at Each Milestone

```powershell
cd Source-Code
flutter analyze
flutter test
```
Real output is pasted at every milestone; no milestone advances with analyzer errors or failing tests.

## Risks / Open Questions

1. **Git remote mismatch (blocking for Step 3 push):** `origin` currently points to `https://github.com/SOCS-Elite-WR-2027/Common-Template.git`. The supplied `https://github.com/shreenithi25bsccs-bit` is a profile URL, not a repo URL. Please provide the exact HobbyHunt repository URL before any push — never invent one, and never push app code to the template repo.
2. **Android device testing:** `adb` is missing on this machine. Screenshots and verification use Chrome web (`flutter run -d chrome --web-port=8080`); release APK/AAB builds still run in Step 5.
3. **Untracked files in working tree:** `setup/keylogger/Windows/klog_main.exe` and two keylogger logs from 2026-12-28 were present at Step 1. They are not part of this app — do not stage them without explicit approval.
4. **Canvas on Web + Android:** use `CustomPainter` + `GestureDetector` only (no native canvas plugin) so all three studios work offline on both targets. Cap saved creations to keep `shared_preferences` small.
5. **Commit checkpoints:** nothing is staged, committed or pushed without your explicit reply. Step 2 (this plan) awaits your approval before any app code is written.
