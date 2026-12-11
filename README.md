<div align="center">
  <img src="assets/icons/focusdeck_icon.png" alt="FocusDeck Logo" width="104" />

  <h1>FocusDeck</h1>
  <p><strong>Plan smarter. Focus better.</strong></p>
  <p>
    An offline-first Flutter productivity manager combining deadline-driven task tracking,
    a drift-free Pomodoro focus timer, and adaptive desktop/mobile navigation.
  </p>

  <p>
    <img src="https://img.shields.io/badge/Flutter-Material%203-1F4D3A?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter Material 3" />
    <img src="https://img.shields.io/badge/Dart-%5E3.12.2-2E6A51?style=for-the-badge&logo=dart&logoColor=white" alt="Dart ^3.12.2" />
    <img src="https://img.shields.io/badge/State-Provider%206.x-4F8F75?style=for-the-badge" alt="Provider" />
    <img src="https://img.shields.io/badge/Storage-SharedPreferences-6A7A5A?style=for-the-badge" alt="SharedPreferences" />
    <img src="https://img.shields.io/badge/Version-1.0.0-0F2F24?style=for-the-badge" alt="Version 1.0.0" />
  </p>
  <p>
    <img src="https://img.shields.io/badge/Android-Release%20Verified-3DDC84?style=flat-square&logo=android&logoColor=black" alt="Android Release Verified" />
    <img src="https://img.shields.io/badge/Windows-Native%20Desktop%20Verified-4F8F75?style=flat-square&logo=windows&logoColor=white" alt="Windows Native Desktop Verified" />
    <img src="https://img.shields.io/badge/Category-Productivity%20%26%20Task%20Management-6A7A5A?style=flat-square" alt="Productivity and Task Management" />
  </p>
</div>

---

## Overview

**FocusDeck** (`v1.0.0`) is a cross-platform student productivity application built with **Flutter** and **Dart** by **Vishesh Mani Tripathi**. It keeps daily task management and focused study sessions in one unified workspace with **zero external backend dependencies**—all tasks, theme preferences, custom Pomodoro durations, and completed session records are persisted locally on the device via `SharedPreferences`.

For a detailed, beginner-friendly walkthrough of the codebase and engineering decisions, see [**docs/ARCHITECTURE.md**](docs/ARCHITECTURE.md).

---

## Key Features

- **Live Productivity Dashboard**
  - Time-of-day greeting banner (`Good morning` / `Good afternoon` / `Good evening`) with dynamic status pill (`overdue`, `Ready to plan`, `All tasks done`, or `due soon`).
  - Four KPI summary cards (**Total Tasks**, **Completed**, **Pending**, and **Study Today**) that adapt from a 4-column desktop row to a 2×2 mobile/tablet grid.
  - Smooth animated task completion bar (`DailyProgressCard`), **Quick Actions**, **Focus Overview**, and **Upcoming Deadlines** (top 5 pending tasks sorted by nearest due date).
- **Task Manager (Full CRUD)**
  - Create, edit, complete/reopen, and delete tasks with confirmation dialogs and floating `SnackBar` feedback.
  - Tracks **Title**, **Subject**, optional **Description**, **Priority** (`High`, `Medium`, `Low`), and **Deadline** (date + time pickers).
  - Automatic overdue detection (`Task.isOverdue`) with visual border and badge alerts, plus instant filtering across **All**, **Pending**, and **Completed** views.
- **Drift-Free Pomodoro Focus Timer**
  - Supports **Focus** (default `25m`), **Short Break** (`5m`), and **Long Break** (`15m`) sessions with customizable durations (`1–120m` focus, `1–60m` breaks) and one-tap **Reset Defaults**.
  - Calculates remaining time against a target wall-clock timestamp (`_endTime`) and syncs on app resume via `WidgetsBindingObserver`, staying accurate even if backgrounded.
  - Tracks daily focus goal progress (`4` sessions/day), study time excluding breaks, breaks taken separately, consecutive-day **study streak**, and the **15 most recent completed sessions**.
- **Responsive Multi-Form-Factor UI**
  - Bottom `NavigationBar` on mobile (`< 600px`), compact `NavigationRail` (`600–959px`), and extended branded `NavigationRail` (`>= 960px`) with vertical scrolling on short desktop windows.
  - Desktop live-timer indicator pill in the `AppBar` when the timer runs while browsing other tabs.
- **Soft Botanical Light & Forest Green Dark Themes**
  - Calm nature-inspired Material 3 themes (`AppTheme.lightTheme` with pale botanical surfaces, muted green accents, and warm beige highlights; `AppTheme.darkTheme` with Deep Forest `#0F2F24`, Moss Shadow `#1F4D3A`, Eucalyptus `#4F8F75`, Sage Mist `#9FC3B2`, and Pale Lichen `#E7F1EC`), with `System`, `Light`, and `Dark` switching.

---

## Supported Platforms & Verification Status

| Platform | Target / Build Status | Branding & Platform Notes |
| --- | --- | --- |
| **Android** | **Verified** (Release APK/bundle built) | Display name `FocusDeck`, adaptive (`mipmap-anydpi-v26`) and legacy launcher icons (`mdpi`–`xxxhdpi`), `applicationId` preserved (`com.example.student_productivity_manager`). |
| **Windows** | **Verified** (Release build generated) | Native Win32 title `FocusDeck`, multi-resolution `app_icon.ico` (`16`–`256px`), hover interactions, and scrollable desktop sidebar. |
| **Web** | **Source-compatible** (Not release-verified) | Adaptive Flutter layouts compile with Dart/Flutter Web; `web/index.html` and `web/manifest.json` retain default Flutter template metadata (`student_productivity_manager`). |
| **iOS / macOS / Linux** | **Not configured / Untested** | No platform branding or release verification performed for these targets. |

---

## Screenshots

### Windows Desktop (2×2 Gallery)

<table>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/desktop-dashboard.png" alt="FocusDeck Desktop Dashboard" width="100%" /><br />
      <sub><strong>Dashboard (Light Theme)</strong></sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/desktop-dark.png" alt="FocusDeck Desktop Forest Green Dark Mode" width="100%" /><br />
      <sub><strong>Dashboard (Forest Green Dark Theme)</strong></sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/desktop-tasks.png" alt="FocusDeck Desktop Task Manager" width="100%" /><br />
      <sub><strong>Task Manager</strong></sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/desktop-focus.png" alt="FocusDeck Desktop Pomodoro Focus Timer" width="100%" /><br />
      <sub><strong>Pomodoro Focus Timer</strong></sub>
    </td>
  </tr>
</table>

### Android Mobile (Side-by-Side)

<table>
  <tr>
    <td align="center" width="33%">
      <img src="docs/screenshots/mobile-dashboard.jpg" alt="FocusDeck Android Dashboard" width="240" /><br />
      <sub><strong>Dashboard</strong></sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/mobile-tasks.jpg" alt="FocusDeck Android Task Manager" width="240" /><br />
      <sub><strong>Task Manager</strong></sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/mobile-focus.jpg" alt="FocusDeck Android Pomodoro Focus Timer" width="240" /><br />
      <sub><strong>Focus Timer</strong></sub>
    </td>
  </tr>
</table>

---

## Application Architecture

FocusDeck follows a layered architecture that separates immutable data models, local JSON storage, `ChangeNotifier` state providers, Material 3 theming, screens, and reusable UI widgets.

```mermaid
flowchart TD
    Entry["main.dart (Preload Providers & MaterialApp)"] --> Shell["MainNavigationScreen (Responsive Nav & Lifecycle Observer)"]

    Shell --> Dashboard["DashboardScreen"]
    Shell --> Tasks["TasksScreen"]
    Shell --> Focus["FocusTimerScreen"]
    Shell --> Settings["SettingsScreen"]

    Dashboard --> Widgets["Reusable Widgets (SummaryStatCard, TaskCard, DailyProgressCard, QuickActionsCard, FocusOverviewCard, FocusDeckLogo)"]
    Tasks --> Widgets
    Focus --> Widgets
    Settings --> Widgets

    Dashboard -. "context.watch / read" .-> Providers["MultiProvider (ChangeNotifier)"]
    Tasks -. "context.watch / read" .-> Providers
    Focus -. "context.watch / read" .-> Providers
    Settings -. "context.watch / read" .-> Providers
    Shell -. "syncWithClock / theme" .-> Providers

    Providers --> TaskP["TaskProvider"]
    Providers --> FocusP["FocusProvider"]
    Providers --> ThemeP["ThemeProvider"]

    TaskP --> Models["Models (Task, FocusSession, FocusDurations)"]
    FocusP --> Models

    TaskP --> Storage["StorageService"]
    FocusP --> Storage
    ThemeP --> Storage

    Storage --> Prefs["SharedPreferences (Local JSON Keys)"]
```

---

## Project Folder Structure

```text
student_productivity_manager/
├── android/
│   ├── app/
│   │   ├── build.gradle.kts
│   │   └── src/main/
│   │       ├── AndroidManifest.xml                  # App label set to FocusDeck
│   │       └── res/
│   │           ├── drawable/ic_launcher_background.xml
│   │           ├── mipmap-anydpi-v26/ic_launcher.xml
│   │           └── mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/
│   └── gradle/wrapper/gradle-wrapper.properties     # Portable HTTPS Gradle 9.1.0 URL
├── assets/
│   └── icons/
│       ├── focusdeck_icon.png                       # Extracted 1024x1024 square app icon
│       └── focusdeck_logo.png                       # Original branding presentation asset
├── docs/
│   ├── ARCHITECTURE.md                              # Detailed technical architecture guide
│   └── screenshots/
│       ├── desktop-dashboard.png
│       ├── desktop-dark.png
│       ├── desktop-tasks.png
│       ├── desktop-focus.png
│       ├── mobile-dashboard.jpg
│       ├── mobile-tasks.jpg
│       └── mobile-focus.jpg
├── lib/
│   ├── main.dart                                    # App entry point, MultiProvider, MaterialApp
│   ├── models/
│   │   ├── focus_model.dart                         # FocusSession, FocusDurations, enums
│   │   └── task_model.dart                          # Task, TaskPriority, TaskFilter
│   ├── providers/
│   │   ├── focus_provider.dart                      # Pomodoro state, clock sync, streak logic
│   │   ├── task_provider.dart                       # Task CRUD, sorting, filtering, stats
│   │   └── theme_provider.dart                      # ThemeMode state & persistence
│   ├── screens/
│   │   ├── dashboard_screen.dart                    # Productivity summary & deadlines
│   │   ├── focus_timer_screen.dart                  # Pomodoro ring, stats, session history
│   │   ├── main_navigation_screen.dart              # Adaptive rail/bar navigation shell
│   │   ├── settings_screen.dart                     # Theme, timer settings, storage, about
│   │   └── tasks_screen.dart                        # Filterable task list & actions
│   ├── services/
│   │   └── storage_service.dart                     # SharedPreferences JSON persistence
│   ├── theme/
│   │   ├── app_colors.dart                          # Soft Botanical light, Forest Green dark, & semantic colors
│   │   └── app_theme.dart                           # Material 3 ThemeData builders
│   └── widgets/
│       ├── daily_progress_card.dart
│       ├── delete_task_dialog.dart
│       ├── empty_state_card.dart
│       ├── focus_overview_card.dart
│       ├── focus_session_tile.dart
│       ├── focus_settings_card.dart
│       ├── focusdeck_logo.dart
│       ├── quick_actions_card.dart
│       ├── section_header.dart
│       ├── summary_stat_card.dart
│       ├── task_card.dart
│       ├── task_form_dialog.dart
│       └── upcoming_deadlines_card.dart
├── test/
│   └── widget_test.dart                             # Unit & widget tests
├── windows/
│   └── runner/
│       ├── main.cpp                                 # Native Win32 title: FocusDeck
│       ├── Runner.rc                                # App icon resource & version metadata
│       └── resources/app_icon.ico                   # Multi-resolution Windows icon
├── .gitignore
├── pubspec.yaml
└── pubspec.lock
```

---

## Core Implementation Highlights

### Provider State Management
`main.dart` creates `StorageService`, `ThemeProvider`, `TaskProvider`, and `FocusProvider`, preloads persisted state in parallel with `Future.wait` before calling `runApp`, and registers all three providers in a top-level `MultiProvider`. Screens subscribe via `context.watch<T>()` and trigger actions via `context.read<T>()`, keeping business logic completely decoupled from UI widgets.

### Task Management Workflow
1. **Create / Edit:** `showTaskFormModal` adapts automatically—opening a centered `Dialog` on screens `>= 600px` and a keyboard-aware `showModalBottomSheet` on mobile (`< 600px`).
2. **Validation & Sorting:** Title and subject fields are validated; pending tasks sort by earliest `deadline` first (surfacing overdue tasks at the top), while completed tasks sort newest-created first.
3. **Completion & Deletion:** Tapping the status icon toggles `isCompleted` immediately; deleting prompts `showDeleteTaskDialog` before removing the item and updating `SharedPreferences`.

### Pomodoro Timer Implementation
Instead of blindly decrementing a counter every tick, `FocusProvider` stores a target completion timestamp (`_endTime = startTime.add(Duration(seconds: _remainingSeconds))`) and polls every `500ms` via `Timer.periodic`. `MainNavigationScreen` implements `WidgetsBindingObserver` and calls `syncWithClock()` on `AppLifecycleState.resumed` so background pauses never cause timer drift. Duplicate completion recording is prevented with an `_activeSessionToken`, and only `FocusSessionType.focus` sessions (`countsAsStudyTime == true`) count toward daily study time and consecutive-day streaks (`studyStreakDays`).

### Offline Data Persistence
`StorageService` persists four versioned `SharedPreferences` keys:
- `spm_tasks_v1` — JSON array of `Task` objects
- `spm_theme_mode_v1` — `'light'`, `'dark'`, or `'system'`
- `spm_focus_sessions_v1` — JSON array of completed `FocusSession` records
- `spm_focus_durations_v1` — JSON object of custom `FocusDurations`

Corrupted payloads fall back safely to empty lists or defaults, and malformed individual records are skipped without crashing startup.

### Responsive Navigation Implementation
`MainNavigationScreen` uses `LayoutBuilder` breakpoints:
- **`< 600px` (Mobile):** Material 3 bottom `NavigationBar` + `AppBar` with `FocusDeckLogo` and `"FocusDeck"` title.
- **`600px – 959px` (Compact Tablet/Desktop):** Compact `NavigationRail` (`72px` wide) with tooltip logo header.
- **`>= 960px` (Extended Desktop):** Extended `NavigationRail` (`244px` wide) displaying the logo, `"FocusDeck"`, and `"Plan smarter. Focus better."`.
- **Short Desktop Heights:** Wrapping `NavigationRail` in a `LayoutBuilder` → `SingleChildScrollView` → `SizedBox(height: math.max(availableHeight, minHeight))` keeps the rail bounded and scrollable so reducing window height never causes a `RenderFlex` overflow.

---

## Getting Started

### Prerequisites
- **Flutter SDK** (supporting Dart `^3.12.2`)
- **Android Studio / Android SDK** (for Android builds)
- **Visual Studio 2022 with "Desktop development with C++"** (for Windows builds)

### Installation

```bash
git clone <YOUR_REPOSITORY_URL>
cd student_productivity_manager
flutter pub get
```

### Running the App

```bash
# Run on Android device or emulator
flutter run -d android

# Run on Windows desktop
flutter run -d windows

# Run in Chrome (Web layout preview; release build not verified)
flutter run -d chrome
```

---

## Release Builds

```bash
# Android Release APK
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk

# Android App Bundle (Google Play)
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab

# Windows Release Executable & Bundle
flutter build windows --release
# Output: build/windows/x64/runner/Release/
```

> **Note:** `android/app/build.gradle.kts` currently uses debug signing (`signingConfig = signingConfigs.getByName("debug")`) and the template application ID `com.example.student_productivity_manager` for repository portability. Configure your own application ID and `key.properties` release keystore locally before distributing on Google Play.

---

## Automated Testing

Run static analysis and the unit/widget test suite in `test/widget_test.dart`:

```bash
flutter analyze
flutter test
```

The test suite in [test/widget_test.dart](test/widget_test.dart) covers:
- `Task` and `FocusSession` / `FocusDurations` JSON serialization round-trips and malformed-JSON recovery.
- `TaskProvider` CRUD, deadline sorting, completion percentage, and persistence.
- `FocusProvider` wall-clock countdown accuracy, pause/resume/reset, break separation, duration updates, and duplicate-completion guards.
- Zero-task Dashboard rendering without division errors.
- Mobile bottom `NavigationBar` switching and `Settings` branding verification.
- Desktop `NavigationRail` CRUD flow and live Dashboard synchronization.
- Cross-screen Pomodoro timer persistence, completion snackbar, and session logging.
- Theme switching and custom Pomodoro duration validation.
- Compact desktop window height (`1280×260` and `760×260`) sidebar scroll behavior without `RenderFlex` overflow.

---

## Downloads

> Attach your generated release binaries to a GitHub Release tag and replace the placeholder links below. Do **not** commit compiled `.apk` or `.zip` binaries directly to the Git repository.

| Platform | Artifact | Download Link |
| --- | --- | --- |
| **Android** | Release APK (`v1.0.0`) | `[Placeholder: <GITHUB_RELEASES_URL>/download/v1.0.0/FocusDeck-v1.0.0-android.apk]` |
| **Windows (x64)** | Portable Release ZIP (`v1.0.0`) | `[Placeholder: <GITHUB_RELEASES_URL>/download/v1.0.0/FocusDeck-v1.0.0-windows-x64.zip]` |

---

## Developer

- **Name:** Vishesh Mani Tripathi
- **Role / Project:** FocusDeck (`v1.0.0`) — Flutter Technical Portfolio Submission
- **GitHub:** `[Placeholder: <GITHUB_PROFILE_URL>]`
- **LinkedIn:** `[Placeholder: <LINKEDIN_URL>]`
- **Email:** `[Placeholder: <CONTACT_EMAIL>]`
