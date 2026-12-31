# CaregiverCare

> **Care for others, Care for yourself**

**Chest No:** 1112  
**Platform:** Android (Flutter) · also runs on the web for quick previews  
**Package ID:** `com.caregivercare.app`  
**Version:** `1.0.0` (build 1)  
**Latest Release:** `apk/caregivercare-1.0.0.apk`

---

## Description

CaregiverCare is an offline-first support app for family caregivers of elderly or ill relatives — people who often carry a heavy, continuous load with little time to look after themselves. It brings the day-to-day work of caregiving and the need for rest into one calm place: plan respite breaks, run a gentle burnout self-check, take a short relaxation pause, share care tasks with family members, and exchange support with other caregivers.

Everything is stored locally on the device, so the app works without an account or a network connection. The interface follows Material 3 with soft colors, clear typography, large touch targets and light/dark themes to stay readable and comfortable even on stressful days. Reminders are scheduled as local notifications on Android and iOS, validation and non-diagnostic wording keep the experience safe, and the community is a local demo feed (no server) so nothing personal leaves the phone.

---

## Key Features

- **Welcome & navigation** — Calm welcome screen with a five-destination shell (Home, Respite, Tasks, Community, Profile) that adapts to a bottom navigation bar on phones and a navigation rail on wide screens.
- **Home dashboard** — Time-aware greeting using your display name, wellbeing summary with latest score, upcoming breaks, today's tasks and quick relaxation shortcuts.
- **Respite planning** — Add, edit and delete respite sessions with date picker, start time, break type and optional notes; validation is built in; breaks are grouped into Upcoming, Completed and Cancelled with restore support.
- **Respite reminders** — Enable/disable local reminders, choose 15 min / 30 min / 1 hour / 1 day lead times, sound and vibration; notifications reschedule automatically whenever a break or preference changes.
- **Burnout self-check** — Five reflective questions with progress, one-tap answers, back/next navigation, automatic scoring and results with gentle suggestions and a clear non-diagnostic disclaimer.
- **Wellbeing history** — Every completed check-in is saved locally and shown as a newest-first timeline with score trends, latest/previous comparison and a supportive empty state.
- **Relaxation library** — Six guided activities with icons and durations; each opens simple steps and can launch a timer preset to its own length.
- **Relaxation timer** — Customisable 1–30 minute timer with presets, slider, start / pause / resume / reset controls, a calm progress ring and a completion message.
- **Guided breathing** — Animated breathing guide with three paces (4–4–4, 4–2–6, 4–0–4), phase instructions, cycle counting and start / pause / resume / stop controls.
- **Task management** — Create and edit tasks with title, description, date, priority and status; assign tasks to family caregivers, see who is responsible, change status inline, and filter by Pending / In Progress / Completed.
- **Shared caregiving overview** — Live team workload, per-caregiver progress and upcoming/completed activity lists computed from the real task store.
- **Community forum** — Categorised feed (Daily Care, Self-Care, Respite Tips, Questions, Support) with validated post creation, helpful and sending-care reactions, and a detail sheet with persisted supportive comments.
- **Profile, settings & privacy** — Editable display name, theme choice (System / Light / Dark), notification preferences, and privacy controls that all persist across restarts.

---

## Screenshots

| App Shell |
| :---: |
| ![App Shell](assets/screenshots/01-app-shell.png) |

---

## Technology Used

| Category | Technology / Tool |
|---|---|
| **Framework & Language** | Flutter 3.50.4 · Dart 3.14.4 |
| **UI & Design** | Material 3 (light + dark themes, responsive layout, `material_ui` package) |
| **State Management** | `ChangeNotifier` singleton stores + `ListenableBuilder` |
| **Local Storage** | `shared_preferences` with a small JSON `LocalStore` wrapper |
| **Device APIs** | `flutter_local_notifications` + `timezone` for local respite reminders |
| **Testing & Quality** | `flutter_test` (unit + widget tests), `flutter analyze`, `flutter_lints` |
| **Build & Release** | Android Gradle (Kotlin DSL), Java 17 / Android SDK 37, core library desugaring |
| **Version Control** | Git, GitHub (`commit-progression-changelog-builder` workflow) |

---

## Project Structure

```text
greatest/
├── Source-Code/              # Flutter application (run all flutter commands here)
│   ├── lib/
│   │   ├── main.dart         # Async bootstrap: open storage, hydrate stores, start reminders
│   │   ├── app.dart          # CaregiverCareApp root (theme, routing)
│   │   ├── models/           # BurnoutAssessment, RespiteSession, CareTask, CommunityPost
│   │   ├── providers/        # AppSettings, RespiteStore, TaskStore, CommunityStore, WellbeingStore
│   │   ├── services/         # LocalStore (SharedPreferences JSON), RespiteReminderService
│   │   ├── screens/          # Welcome, navigation shell, dashboard, respite, tasks, community, profile, wellbeing, relaxation
│   │   ├── theme/            # Material 3 theme and spacing tokens
│   │   └── utils/            # Formatters and ID helpers
│   ├── test/                 # Model, store and widget tests (83 tests)
│   ├── android/              # Android project (manifest, Gradle config, notification icon)
│   └── pubspec.yaml
├── apk/                      # Release APK / AAB output (not committed)
├── assets/
│   └── screenshots/          # Screenshots embedded in this README
├── setup/                    # Commit agent instructions, keylogger and template notes
├── .agents/                  # commit-progression-changelog-builder skill
├── CHANGELOG.md              # Commit-by-commit progression history
└── README.md
```

---

## Getting Started

### Prerequisites

- Flutter SDK (stable channel; built with Flutter 3.50.4 / Dart 3.14.4)
- Android Studio or the Android SDK (compile SDK 37) and a JDK 17+ for Android builds
- Git

### Run locally

```powershell
cd greatest\Source-Code
flutter pub get
flutter run                 # on a connected Android device/emulator
# or a quick browser preview:
flutter run -d chrome --web-port=8080
```

> On first launch the app seeds sample respite breaks, tasks and community posts so every screen can be explored immediately. Wellbeing history starts empty and fills as you complete self-checks. After that, all edits are persisted on-device with `shared_preferences`.

### Run tests and analysis

```powershell
cd greatest\Source-Code
flutter analyze
flutter test
```

### Build the release APK / AAB

```powershell
cd greatest\Source-Code
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\caregivercare-1.0.0.apk

flutter build appbundle --release
Copy-Item build\app\outputs\bundle\release\app-release.aab ..\apk\caregivercare-1.0.0.aab
```

Install the APK on a connected phone with:

```powershell
adb install -r greatest\apk\caregivercare-1.0.0.apk
```

The repository `.gitignore` excludes `apk/*.apk`, `apk/*.aab`, machine-specific `android/local.properties` and keylogger logs, so build artifacts stay local.

---

## Testing & Verification

| Check | Command | Result |
|---|---|---|
| Static Analysis | `flutter analyze` | No issues found |
| Unit & Widget Tests | `flutter test` | 83 tests passed |
| Release APK | `flutter build apk --release` | See [Latest Release](#latest-release) below |
| Device / Emulator Test | `flutter run` | No device or emulator was connected on the build machine; verification was done with widget tests and static analysis |

The test suite covers scoring and formatting rules, store persistence and rehydration after restart, validation, navigation, profile/theme/privacy settings, respite CRUD + reminders preferences, task CRUD + assignment + shared overview, wellbeing self-check → results → history, the relaxation library/timer/breathing exercises, and the community feed, reactions and comments.

---

## Offline Data & Privacy

- **On-device only:** settings, respite sessions, tasks, community posts/comments/reactions and wellbeing history are serialised as JSON in `SharedPreferences`. No analytics, accounts or network calls are used.
- **Local community demo:** the community feed is a local sample space so caregivers can try posting, reacting and commenting. It is not a live multi-user backend.
- **Supportive, non-medical language:** the burnout self-check is a self-reflection tool and is explicitly labelled as not a medical diagnosis.
- **Privacy controls:** display name, whether your profile is shared in community posts and whether your care schedule is shown are all opt-in style toggles stored locally.

---

## Local Reminders — How They Work

`RespiteReminderService` listens to `AppSettings` and `RespiteStore`. Whenever an upcoming break or a reminder preference changes, it cancels previously scheduled notifications and schedules a fresh one for each upcoming break whose reminder time is still in the future (using the device's local time zone). Notifications use Android's inexact `allowWhileIdle` schedule mode, so no exact-alarm permission is required, and the app requests the Android 13+ notification permission when reminders are enabled. On platforms where the plugin is unavailable (web, Windows desktop, widget tests) the service soft-fails and the rest of the app works normally.

---

## Latest Release

- **Version:** `v1.0.0` (build 1)
- **APK:** `apk/caregivercare-1.0.0.apk`
- **AAB:** `apk/caregivercare-1.0.0.aab`
- **Signing:** release builds currently use the debug signing configuration; configure a production keystore before publishing to a store.
- **Changelog:** see the top of [CHANGELOG.md](CHANGELOG.md) for the latest commit progression.

---

## Launcher Icon

The app uses Flutter's default launcher icon. To brand it, add a square PNG at `assets/icon.png` (1024×1024 recommended), then run `dart run flutter_launcher_icons` inside `Source-Code/` and rebuild.

---

## Limitations & Future Scope

- **No cloud backend:** data lives on one device only; syncing across family members' phones or cloud backup is future work.
- **Community is a local demo:** real multi-user discussion would need a moderated backend.
- **Reminders on mobile only:** local notifications are scheduled on Android/iOS; desktop and web builds skip them gracefully.
- **Not a medical device:** the self-check offers general wellbeing suggestions only and never replaces professional advice.
- **Possible future enhancements:** family sync with explicit sharing consent, export/backup of care logs, more relaxation audio guides, accessibility scaling presets and a production signing pipeline.
