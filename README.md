# Weight Manager

An open-source, cross-platform weight management app built with **Flutter (Dart)** —
one codebase that runs natively on **iOS, Android, Windows, macOS and Linux**, and in
the **browser** (deployable as static files to **Cloudflare Pages / Workers**).

## Product principles

- **No sign-in, no sign-up, no accounts, no onboarding wall.** Open the app and use it.
  The first screen is the dashboard with a prominent quick weight-entry field: type
  today's weight, tap Save, done.
- **Local storage only.** No database, no backend, no analytics. Every record lives on
  the device (platform preferences on native, `localStorage` on web) and can be
  exported/imported as a single JSON file at any time.
- **Profile is optional.** Height/age/activity only power BMI and calorie estimates.
  Logging, history, trends and charts work fully without entering any profile info.
- **Simple core, rich extras.** Daily weight + dashboard + trends are the core loop.
  Goals, water, activity, reminders, streaks and badges are available but secondary.

## Features

- **Quick daily entry** on the dashboard; full form for back-dating, editing, notes,
  and **multiple timings per day** (morning / afternoon / evening / night / custom).
- **Dashboard**: current weight, 7-day and 30-day change, day streak, BMI (when the
  optional profile exists), trend chart, goal progress, water & steps quick-add,
  daily motivational quote, achievement badges.
- **History** grouped by day with edit/delete.
- **Trends (Insights)**: line chart with 7 / 30 / 90-day / all ranges and a dashed
  goal line, 7-day average, observed rate of change (least-squares regression),
  min/max, logging consistency, best streak.
- **Goals**: target weight + date, required weekly pace with safe-rate guidance
  (0.25–1.0 kg/week), projected finish date at your current pace, calorie target
  (Mifflin–St Jeor BMR → TDEE) when a profile exists.
- **Habits**: water intake tracker with daily goal; activity/step log.
- **Reminders**: multiple configurable daily reminder times via local notifications
  on native platforms (graceful no-op on web — no push server by design).
- **International-ready**: metric/imperial units everywhere (data stored canonically
  in kg/cm/ml), locale-aware date/time formatting, ARB-based localization
  (English + Tamil included), ten selectable color themes with
  light/dark/system modes, accessible tap targets and
  semantics labels, responsive layout (bottom nav on phones, rail on desktop/web).

## Screenshots

Phone screenshots with sample data (six weeks of daily weigh-ins). New to the
app? The **[User Guide](docs/USER_GUIDE.md)** walks through every screen.

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/01-dashboard.png" width="220" alt="Dashboard"><br><b>Home</b> — log today's weight in one tap; current weight, streak, 7/30-day change and BMI at a glance.</td>
    <td align="center"><img src="docs/screenshots/02-log.png" width="220" alt="Weight log"><br><b>Log</b> — history grouped by day, multiple timings per day, edit or delete any entry.</td>
    <td align="center"><img src="docs/screenshots/03-trends.png" width="220" alt="Trends"><br><b>Trends</b> — chart with goal line, 7-day average, current rate and consistency.</td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/04-goals.png" width="220" alt="Goals"><br><b>Goals</b> — progress ring, required pace with safe-rate guidance, projected finish.</td>
    <td align="center"><img src="docs/screenshots/05-themes.png" width="220" alt="Theme picker"><br><b>Themes</b> — ten color themes, each in light and dark, applied instantly.</td>
    <td align="center"><img src="docs/screenshots/06-settings.png" width="220" alt="Settings"><br><b>Settings</b> — daily reminders, habit goals, and full control of your local data.</td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/07-celebration.png" width="220" alt="Celebration"><br><b>Celebrations</b> — confetti and encouragement on every log; bigger for badges and milestones.</td>
    <td align="center"><img src="docs/screenshots/08-dashboard-dark.png" width="220" alt="Dark mode"><br><b>Dark mode</b> — every theme works in light, dark, or system mode.</td>
    <td align="center"><img src="docs/screenshots/09-dashboard-sunset.png" width="220" alt="Sunset theme"><br><b>Sunset theme</b> — one of ten looks, from Ocean blue to Mono black-and-white.</td>
  </tr>
</table>

Regenerate these screenshots any time with
`flutter test tool/screenshots_test.dart` (see the harness header for details).

## Architecture

Clean architecture with feature-first presentation and atomic-design widgets.
Dependencies point inward only: `presentation → domain ← data`.

```
lib/
  main.dart                  # entry: loads local storage, runs the app
  app.dart                   # MaterialApp: themes, locales, shell
  core/
    constants/               # storage keys, defaults, safety bounds
    di/providers.dart        # Riverpod providers = dependency-injection root
    errors/                  # typed failures
    theme/                   # design tokens, breakpoints, M3 themes
    utils/                   # unit conversion, dates, ids, file writer
  domain/                    # pure Dart, no Flutter/platform imports*
    entities/                # UserProfile, WeightEntry, Goal, habits, settings
    repositories/            # abstract contracts (dependency inversion)
    services/                # BMI/BMR/TDEE, goal maths, streaks, stats,
                             # motivation/badges, reminder contract
  data/
    datasources/             # shared_preferences JSON store (only storage)
    repositories/            # local-storage implementations + export/import
    services/                # flutter_local_notifications scheduler
  features/                  # presentation only, one folder per feature
    dashboard/  weight_log/  insights/  goals/  profile/  settings/
  shared/widgets/            # atomic design
    atoms/                   # AppButton, AppTextField, StatCard, ProgressRing…
    molecules/               # QuickWeightEntry, WeightEntryTile, ReminderTile…
    organisms/               # WeightChart, GoalProgressCard, BadgesRow
    templates/               # AppShell (adaptive nav) + AdaptivePage
  l10n/                      # ARB files (en, ta) + generated localizations
test/                        # unit tests (health maths, streaks, goals, units)
                             # + widget smoke tests (dashboard-first, no login)
```

\* One deliberate exception: `AppSettings` references Flutter's `ThemeMode` enum.

### SOLID, concretely

- **S** — each repository/service/widget has one job (e.g. `StreakService` only
  computes streaks; `LocalWeightRepository` only persists weigh-ins).
- **O** — new storage backends, reminder channels or locales are added by
  implementing an interface / adding an ARB file, not by editing existing code.
- **L** — every repository implementation honours its contract; the web reminder
  scheduler is a true no-op substitute for the native one.
- **I** — small, segregated contracts (`ProfileRepository`, `WeightRepository`, …)
  instead of one god-interface.
- **D** — presentation and domain depend on abstractions in `domain/repositories`;
  Riverpod providers in `core/di` wire the concrete local-storage implementations.

State management is **Riverpod** (`Notifier`s per aggregate, persisted on every
mutation). Models use hand-written JSON serialization — no code generation.

## Design system

**Mobile-first is the primary design principle.** The primary users are
mobile users, so every layout and interaction decision must satisfy the
phone experience first; tablet and desktop layouts adapt from the mobile
design, never the other way around. When a trade-off arises between form
factors, mobile wins.

The UI follows **Material Design 3**, cross-checked against **Apple Human
Interface Guidelines** (touch targets, safe areas, hierarchy) and
**WCAG 2.2 AA** (contrast, target size, resize-text, non-color cues).

**Tokens** (`lib/core/theme/design_tokens.dart`) are the single source of
truth — widgets never hard-code colors, spacing, radii, or sizes:

- *Color*: full M3 role set generated from the selected theme's seed
  (`ColorScheme.fromSeed`), so foreground/background role pairs meet AA
  contrast in both light and dark themes by construction.
- *Type*: explicit M3 type scale (display → label) in `app_theme.dart`;
  emphasis comes from size/role, not ad-hoc bolding.
- *Spacing*: 8pt grid (4pt sub-grid). *Shape*: M3 corner scale
  (4/8/12/16/28/full). *Elevation*: M3 levels, cards at level 1 with
  tonal surface containers.
- *Targets*: every interactive component enforces a 48dp minimum
  (Material guidance, HIG 44pt, WCAG target size).
- *Motion*: M3 durations/curves (150–500ms, emphasized easing;
  celebrations up to ~2.4s). Motivational animation is a feature,
  not decoration: saving a weigh-in fires a non-blocking celebration
  (draw-in checkmark, theme-colored confetti, encouragement —
  bigger for badge unlocks and goal reached), numbers count to
  their new values, the goal ring sweeps, the trend line draws in
  and morphs between ranges, the streak flame pulses when extended,
  badges pop with a shine sweep on unlock, the water bar fills,
  habit goals flip to a drawn check, lists cascade in (capped at
  ~8 items), empty states float gently, and primary buttons scale
  slightly under the finger. All of it is transform/opacity-only,
  hand-rolled (no animation packages), and never delays logging.
  One gate decides everything (`MotionScope` in
  `lib/core/theme/motion.dart`): platform reduced-motion **or**
  Settings → Animations off collapses every animation to instant
  or fade-only — celebrations keep their message, confetti never
  renders.

**Color themes** (`lib/core/theme/app_themes.dart`): ten selectable
themes, picked in Settings → Theme from a swatch grid (two columns on
phones, more on wider screens; each card previews the theme in both
brightnesses). Theme choice is independent of the light/dark/system
mode — every theme works in every mode — applies instantly, and is
persisted in local settings. The themes are original color directions
inspired by widely used app design languages (generic names, no brand
names or logos); each is a seed color generating the full M3 light and
dark schemes, with role overrides only where the identity needs them
(near-black dark surfaces for Midnight/Cinema, true greys for Mono).
All role pairs were verified numerically against WCAG 2.2 AA in both
brightnesses (worst text pair 5.8:1 light, 7.2:1 dark):

| Theme | Direction | Seed |
|---|---|---|
| Ocean | Messaging-app azure blue | `#1B9BD8` |
| Forest | Chat-app teal-green (default; original brand color) | `#0E7C66` |
| Sunset | Photo-app warm coral-orange | `#EF6234` |
| Midnight | Music-app near-black + vivid green (dark) | `#1EB85C` |
| Cinema | Streaming near-black + red (dark) | `#D92B2B` |
| Sky | Social-app bright royal blue | `#2E7CF6` |
| Coral | Travel-app coral pink | `#EE4A7E` |
| Violet | Streaming purple | `#7B3FE4` |
| Mono | Minimal black/white monochrome | `#3D3D3D` |
| Citrus | Fresh yellow-green | `#84C225` |

**Responsive layout** uses M3 window size classes, defined once in
`lib/core/theme/breakpoints.dart` (no magic widths in pages):

| Class | Width | Navigation | Layout |
|---|---|---|---|
| Compact | < 600dp | Bottom navigation bar | Single column, 16dp margins |
| Medium | 600–840dp | Navigation rail (labels) | Two-column dashboard/insights, 24dp margins |
| Expanded | > 840dp | Extended rail | Multi-column, 32dp margins, content capped per role |

Content max widths are role-based: forms 720dp, lists 840dp,
dashboard/insights 1200dp, bottom sheets 640dp — so tablets and
desktops use their space while text keeps a readable measure
(`AdaptivePage` template applies padding, cap, and safe areas).

**Accessibility specifics**: merged semantics for stat cards and the
chart (spoken latest/min/max summary), heading semantics on section
titles, visible labels on every input (never placeholder-only),
direction icons + signed values instead of color-only change cues,
dashed + labelled goal line with a text legend, grids and rows that
reflow at 200% text scaling instead of clipping, and a visible
keyboard focus color for web/desktop.

## Getting started

Prerequisites: [Flutter SDK](https://docs.flutter.dev/get-started/install)
(stable, Dart 3) and the toolchains for the platforms you target
(Android Studio / Xcode on macOS / Visual Studio for Windows desktop).

> **First step after cloning:** the platform folders in this repo contain the
> essential hand-written config (manifests, Gradle, Podfiles, web entry). Run
> the following once to regenerate any missing platform scaffolding (icons,
> runner projects, etc.). It does **not** touch `lib/`, `test/` or `pubspec.yaml`:
>
> ```bash
> flutter create --platforms=android,ios,web,windows,macos,linux .
> flutter pub get
> ```
>
> ⚠️ `flutter create` may overwrite hand-written platform config
> (AndroidManifest notification receivers, Gradle desugaring, iOS
> Podfile/`Info.plist`/`AppDelegate.swift`) with template versions.
> Back those files up first and restore them after — exact commands,
> plus the full Android/iOS verification checklist and troubleshooting
> table, are in
> [docs/PLATFORM_VERIFICATION.md](docs/PLATFORM_VERIFICATION.md).

Then run on any target:

```bash
flutter run                 # connected device / emulator
flutter run -d chrome       # web
flutter run -d windows      # Windows desktop (on Windows)
flutter run -d macos        # macOS desktop (on macOS)
flutter run -d linux        # Linux desktop (on Linux)
```

Run the tests and analyzer:

```bash
flutter analyze
flutter test
```

Verified 2026-12-17 on Flutter 3.50.3 / Dart 3.14.3 (Linux):
`flutter pub get` resolves, `flutter analyze` reports 0 errors
(53 info-level lints, mostly the `material.dart` deprecation notice
new in Flutter 3.47+), all 36 tests pass, and
`flutter build web --release` succeeds. Native Android/iOS builds and
on-device checks are still pending — see
[docs/PLATFORM_VERIFICATION.md](docs/PLATFORM_VERIFICATION.md).

## Building & publishing

```bash
flutter build apk --release          # Android APK (sideload / direct)
flutter build appbundle --release    # Android App Bundle (Play Store)
flutter build ios --release          # iOS (requires macOS + Xcode + signing)
flutter build ipa --release          # iOS archive for App Store / TestFlight
flutter build windows --release      # Windows desktop
flutter build macos --release        # macOS desktop
flutter build linux --release        # Linux desktop
flutter build web --release          # Web (static files in build/web)
```

Before publishing, change the placeholder application/bundle ID
(`com.example.weight_management_app`) in `android/app/build.gradle.kts`,
`ios/Runner.xcodeproj` and the Windows notification settings in
`lib/data/services/local_reminder_scheduler.dart`, add your signing config,
and replace the launcher icons.

## Deploying the web build to Cloudflare

The web build is fully static — no server code, no database — so it fits
Cloudflare's free static hosting:

**Cloudflare Pages (simplest):**

```bash
flutter build web --release
npx wrangler pages deploy build/web --project-name weight-manager
```

Or connect your Git repo in the Cloudflare dashboard with build command
`flutter build web --release` and output directory `build/web`
(you'll need Flutter available in the build image, e.g. via a setup step).

**Cloudflare Workers (static assets):** add a `wrangler.toml`:

```toml
name = "weight-manager"
compatibility_date = "2026-01-01"

[assets]
directory = "./build/web"
```

then `flutter build web --release && npx wrangler deploy`.

Notes: each visitor's data stays in their own browser `localStorage`;
reminders are saved on web but cannot fire in the background (that would
require a push server, which this app intentionally does not have).
The web build is an installable PWA (`web/manifest.json`).

## Data & privacy

- Stored keys (all JSON, all local): profile, weight entries, goal, water
  entries, activity entries, settings — see `lib/core/constants/app_constants.dart`.
- **Export** (Settings → Your data) produces one versioned JSON document;
  **Import** restores it on any device/platform; **Delete all data** wipes
  every key. Nothing is ever transmitted anywhere by the app itself.
- Health figures (BMI, BMR, TDEE, calorie targets, pace guidance) are
  population-level estimates for guidance, not medical advice.

## Adding a language

1. Copy `lib/l10n/app_en.arb` to `lib/l10n/app_<code>.arb` and translate.
2. Run `flutter gen-l10n` (also runs automatically on build).
3. Add the language to the picker in
   `lib/features/settings/presentation/settings_page.dart`.

## Contributing

Issues and pull requests are welcome. Please keep the architecture rules:
domain stays pure Dart, storage stays local-only, and the dashboard-first,
no-account experience is non-negotiable. Run `flutter analyze && flutter test`
before submitting.

## License

MIT — see [LICENSE](LICENSE).
