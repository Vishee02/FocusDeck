# FocusDeck Architecture Guide

This document explains how **FocusDeck** is organized internally and how data flows through the app, written in beginner-friendly language and grounded directly in the Dart codebase under `lib/` and `test/`.

---

## 1. Application Startup Flow

Everything begins in [`lib/main.dart`](../lib/main.dart):

1. **`WidgetsFlutterBinding.ensureInitialized()`** initializes Flutter's engine bindings before any asynchronous platform plugin call runs (such as `SharedPreferences`).
2. **Service & Provider Construction:** `main()` creates a single `StorageService` instance and passes it into `ThemeProvider`, `TaskProvider`, and `FocusProvider`.
3. **Parallel Preloading (`Future.wait`):**
   ```dart
   await Future.wait([
     themeProvider.loadThemeMode(),
     taskProvider.loadTasks(),
     focusProvider.loadFocusData(),
   ]);
   ```
   Loading all three stores *before* calling `runApp(...)` avoids an initial "flash" of default theme colors or empty task lists on startup.
4. **Root Widget (`StudentProductivityApp`):** Wraps the `MaterialApp` in a `MultiProvider` so every screen and dialog can read or update shared app state. `Consumer<ThemeProvider>` listens for theme updates and passes `AppTheme.lightTheme`, `AppTheme.darkTheme`, and `activeThemeProvider.themeMode` into `MaterialApp(title: 'FocusDeck', home: const MainNavigationScreen())`.

> **Interview Tip:** Notice `StudentProductivityApp` also accepts optional `themeProvider`, `taskProvider`, and `focusProvider` parameters (`ChangeNotifierProvider.value` when provided, or `create:` otherwise). This constructor injection pattern allows widget tests to pass a `FocusProvider` configured with a deterministic fake `clock` callback.

---

## 2. Project Layers: Models, Providers, Services, Screens, and Widgets

FocusDeck uses a clean separation of concerns so UI code stays focused on layout while business logic and storage live in dedicated classes:

| Layer | Folder | Responsibility | Key Files |
| --- | --- | --- | --- |
| **Models** | `lib/models/` | Immutable data structures, enums, computed getters (`isOverdue`, `countsAsStudyTime`), and JSON conversion. | [`task_model.dart`](../lib/models/task_model.dart), [`focus_model.dart`](../lib/models/focus_model.dart) |
| **Services** | `lib/services/` | Persistence boundary reading/writing JSON strings to `SharedPreferences` with safe fallback handling. | [`storage_service.dart`](../lib/services/storage_service.dart) |
| **Providers** | `lib/providers/` | Application state (`ChangeNotifier`), CRUD mutations, sorting/filtering, timer ticks, and streak calculations. | [`task_provider.dart`](../lib/providers/task_provider.dart), [`focus_provider.dart`](../lib/providers/focus_provider.dart), [`theme_provider.dart`](../lib/providers/theme_provider.dart) |
| **Theme** | `lib/theme/` | Centralized light/dark color palettes (`AppColors`) and Material 3 `ThemeData` (`AppTheme`). | [`app_colors.dart`](../lib/theme/app_colors.dart), [`app_theme.dart`](../lib/theme/app_theme.dart) |
| **Screens** | `lib/screens/` | Top-level navigation shell and the four main feature tabs. | [`main_navigation_screen.dart`](../lib/screens/main_navigation_screen.dart), [`dashboard_screen.dart`](../lib/screens/dashboard_screen.dart), [`tasks_screen.dart`](../lib/screens/tasks_screen.dart), [`focus_timer_screen.dart`](../lib/screens/focus_timer_screen.dart), [`settings_screen.dart`](../lib/screens/settings_screen.dart) |
| **Widgets** | `lib/widgets/` | Reusable UI cards, badges, forms, dialogs, and branding components. | 13 widgets including [`task_card.dart`](../lib/widgets/task_card.dart), [`task_form_dialog.dart`](../lib/widgets/task_form_dialog.dart), [`summary_stat_card.dart`](../lib/widgets/summary_stat_card.dart), [`focusdeck_logo.dart`](../lib/widgets/focusdeck_logo.dart) |

---

## 3. `MultiProvider` and `ChangeNotifier`

Instead of passing callbacks down five levels of widgets, FocusDeck uses the **Provider** package (`provider: ^6.1.5+1`):

- **Publishing state (`ChangeNotifier`):** Each provider extends `ChangeNotifier` and keeps its internal lists/fields private (for example, `_tasks` in `TaskProvider` and `_sessions` in `FocusProvider`). Public getters expose unmodifiable views (`List.unmodifiable(...)`) so widgets cannot mutate state accidentally.
- **Triggering UI rebuilds (`notifyListeners()`):** Whenever a method changes state (such as adding a task or advancing the timer), it calls `notifyListeners()`.
- **Listening vs. acting in widgets:**
  - `context.watch<TaskProvider>()` is used inside `build()` when a widget needs to rebuild automatically as data changes (e.g., `DashboardScreen`, `TasksScreen`).
  - `context.read<TaskProvider>()` is used inside button `onPressed` handlers or lifecycle callbacks (e.g., `_submitForm()` in `task_form_dialog.dart`, `didChangeAppLifecycleState()` in `main_navigation_screen.dart`) to call a method *without* subscribing to rebuilds.

---

## 4. Task CRUD Operations

All task operations live in [`lib/providers/task_provider.dart`](../lib/providers/task_provider.dart) and work on immutable [`Task`](../lib/models/task_model.dart) objects:

- **Create (`addTask`):** Trims `title`, `description`, and `subject`, generates a unique ID (`'task_${now.microsecondsSinceEpoch}_${_idCounter++}'`), appends the new `Task` to `_tasks`, calls `notifyListeners()`, and saves to `StorageService`.
- **Read / Sort / Filter:**
  - `upcomingDeadlines` filters pending tasks (`!task.isCompleted`) and sorts by earliest `deadline` first (so overdue tasks appear at the top).
  - `filteredTasks(TaskFilter)` supports `TaskFilter.pending`, `TaskFilter.completed` (sorted newest `createdAt` first), and `TaskFilter.all` (pending ordered by deadline followed by completed).
  - Computed metrics (`totalTasks`, `completedTasks`, `pendingTasks`, `overdueTasks`, `completionProgress`, `completionPercentage`) guard against division by zero when `_tasks.isEmpty`.
- **Update (`updateTask` / `toggleTaskStatus`):** Locates the task by `id`, replaces it in a copied list using `Task.copyWith(...)`, notifies listeners, and persists the list.
- **Delete (`deleteTask`):** Confirms deletion in [`showDeleteTaskDialog`](../lib/widgets/delete_task_dialog.dart) first, removes the matching `id`, notifies listeners, and persists.

### Responsive Task Modal
[`showTaskFormModal`](../lib/widgets/task_form_dialog.dart) adapts its container by screen width:
- On `MediaQuery.sizeOf(context).width >= 600`: opens a centered `Dialog` (`maxWidth: 540`).
- Below `600px`: opens a `showModalBottomSheet` with `isScrollControlled: true` and `MediaQuery.viewInsetsOf(sheetContext).bottom` padding so the on-screen keyboard never covers form inputs or action buttons.

---

## 5. JSON Serialization

Because `SharedPreferences` stores primitive values (`String`, `int`, `bool`, etc.) rather than Dart objects, models convert to and from `Map<String, dynamic>` for JSON encoding:

- **`Task.toJson()` / `Task.fromJson()`** ([`task_model.dart`](../lib/models/task_model.dart)):
  - Serializes `DateTime` values using ISO-8601 strings (`toIso8601String()` / `DateTime.tryParse()`).
  - Serializes `TaskPriority` enums using `.name` (`'high'`, `'medium'`, `'low'`) and safely falls back to `TaskPriority.medium` if an unrecognized value appears.
  - Throws a `FormatException` when required fields (`id`, `title`, `deadline`) are missing/invalid so `StorageService` can skip corrupted records cleanly.
- **`FocusDurations` & `FocusSession`** ([`focus_model.dart`](../lib/models/focus_model.dart)):
  - `FocusDurations.fromJson()` validates and bounds-checks durations (`1–120` min for focus; `1–60` min for short/long breaks), falling back to `25 / 5 / 15` minutes if corrupted.
  - `FocusSession.fromJson()` parses `durationSeconds`, `sessionType`, `startTime`, and `completedAt`, throwing `FormatException` if invalid.

---

## 6. `SharedPreferences` Offline Persistence

[`StorageService`](../lib/services/storage_service.dart) encapsulates all persistence behind four versioned keys:

| Key | Type | Stored Content | Fallback on Error |
| --- | --- | --- | --- |
| `spm_tasks_v1` | JSON List | Array of `Task` objects | `[]` (skips bad items individually) |
| `spm_theme_mode_v1` | String | `'light'`, `'dark'`, or `'system'` | `ThemeMode.system` |
| `spm_focus_sessions_v1` | JSON List | Array of `FocusSession` objects | `[]` (skips bad items individually) |
| `spm_focus_durations_v1` | JSON Object | Custom `FocusDurations` minutes | `FocusDurations()` (`25 / 5 / 15`) |

Notice every `load*()` method wraps JSON decoding in `try/catch`: even if local data becomes corrupted, the app recovers gracefully instead of crashing during startup.

---

## 7. Pomodoro Timer Lifecycle

The Pomodoro timer in [`FocusProvider`](../lib/providers/focus_provider.dart) is engineered to avoid countdown drift when the OS throttles timers or backgrounds the app:

```mermaid
stateDiagram-v2
    [*] --> idle: Initial / Reset / Mode Switch
    idle --> running: start sets _endTime & _activeSessionToken
    running --> paused: pause syncs clock & cancels _ticker
    paused --> running: resume sets new _endTime from _remainingSeconds
    running --> idle: reset or selectSessionType clears active run without logging
    running --> idle: _completeActiveSession logs session & resets clock
```

Key design details:
1. **Timestamp-Driven Countdown:** `start()` and `resume()` compute `_endTime = _now().add(Duration(seconds: _remainingSeconds))`. A `Timer.periodic(Duration(milliseconds: 500))` calls `syncWithClock()`, which recalculates `remainingMs = _endTime!.difference(_now()).inMilliseconds` using ceiling division `(remainingMs / 1000).ceil()`.
2. **Lifecycle Synchronization:** [`MainNavigationScreen`](../lib/screens/main_navigation_screen.dart) mixes in `WidgetsBindingObserver` and calls `context.read<FocusProvider>().syncWithClock()` whenever `AppLifecycleState.resumed` fires.
3. **Duplicate Completion Prevention:** `_completeActiveSession()` captures `token = _activeSessionToken`, clears active state *synchronously* before `await _storageService.saveFocusSessions(...)`, and verifies `!_sessions.any((s) => s.id == token)` so rapid timer ticks cannot record the same session twice.
4. **Global Completion Notification:** `FocusProvider` increments `completionCounter` and stores `lastCompletedSession`. `MainNavigationScreen` observes this counter and schedules a floating `SnackBar` via `addPostFrameCallback` regardless of which tab is open.
5. **Study Metrics & Streak Logic:** Only `FocusSessionType.focus` (`countsAsStudyTime == true`) increments `todayCompletedFocusCount`, `todayStudyDuration`, and `studyStreakDays` (which counts consecutive calendar days backward from today—or yesterday if today has no session yet). Short and long breaks are tracked separately in `todayCompletedBreakCount`.

---

## 8. Responsive Navigation & Overflow Prevention

[`MainNavigationScreen`](../lib/screens/main_navigation_screen.dart) uses `LayoutBuilder` to adapt continuously to both window width and height:

| Viewport Condition | Navigation Chrome | Behavior |
| --- | --- | --- |
| `maxWidth < 600px` | Bottom `NavigationBar` | Mobile-friendly bottom tabs; `AppBar` shows `FocusDeckLogo` + `"FocusDeck"` on Dashboard. |
| `600px <= maxWidth < 960px` | Compact `NavigationRail` (`72px`) | Icon + label rail with tooltip `FocusDeckLogo` header; `AppBar` shows live timer shortcut pill when timer is active off-tab. |
| `maxWidth >= 960px` | Extended `NavigationRail` (`244px`) | Expanded sidebar header showing `FocusDeckLogo`, `"FocusDeck"`, and `"Plan smarter. Focus better."`; `AppBar` switches Dashboard title to `"Dashboard"`. |
| Short desktop height (`maxHeight < 404–416px`) | Scrollable `NavigationRail` wrapper | `LayoutBuilder` → `SingleChildScrollView` → `SizedBox(height: math.max(maxHeight, minRailHeight))` prevents internal `NavigationRail` `Expanded` overflow while scrolling cleanly. |

Inside screens (`DashboardScreen`, `TasksScreen`, `FocusTimerScreen`, `SettingsScreen`), `LayoutBuilder` drives single-column vs. two-column layouts, responsive KPI card grids (`4×1` on `>= 900px`, `2×2` on `300–899px`), and responsive Pomodoro ring sizing.

---

## 9. Theme Architecture & `ThemeProvider`

Visual styling is centralized across three files:

- **[`lib/theme/app_colors.dart`](../lib/theme/app_colors.dart):** Defines named nature-inspired tokens for the **Soft Botanical** light theme (`#6A7A5A` Axolotl, `#8DAF9B` Morning Blue, `#BED2BA` Jet Stream, `#D7CBB2` Dark Vanilla, `#AAC4BC` Opal, plus accessible derived surface/text shades) and the **Forest Green** dark theme (`#0F2F24` Deep Forest, `#1F4D3A` Moss Shadow, `#4F8F75` Eucalyptus, `#9FC3B2` Sage Mist, `#E7F1EC` Pale Lichen), alongside brightness-aware semantic colors (`success`, `warning`, `danger`, `info`).
- **[`lib/theme/app_theme.dart`](../lib/theme/app_theme.dart):** Constructs Material 3 `lightTheme` and `darkTheme` `ThemeData` objects via a shared `_buildThemeData` helper covering `AppBar`, `Card`, `Dialog`, `BottomSheet`, `DatePicker`, `TimePicker`, `SnackBar`, `ProgressIndicator`, `Switch`, `NavigationBar`, `NavigationRail`, buttons, chips, and inputs.
- **[`lib/providers/theme_provider.dart`](../lib/providers/theme_provider.dart):** Manages `_themeMode` (`ThemeMode.system`, `ThemeMode.light`, or `ThemeMode.dark`). When set to `ThemeMode.system`, `isDarkActive(context)` checks `MediaQuery.platformBrightnessOf(context)`. Calling `setThemeMode()` or `toggleTheme()` updates state, notifies `Consumer<ThemeProvider>` in `main.dart`, and persists the preference in `SharedPreferences`.

---

## 10. Widget & Unit Testing Strategy

All automated tests live in [`test/widget_test.dart`](../test/widget_test.dart):

- **Isolated Local Storage:** `setUp(() { SharedPreferences.setMockInitialValues({}); })` resets mocked preferences before every test so tests never touch host storage or depend on execution order.
- **Deterministic Time Control:** Tests inject `clock: () => fakeNow` into `FocusProvider` and advance `fakeNow` + `tester.pump(const Duration(milliseconds: 500))` to verify countdown progression, pause/resume, custom duration updates, break separation, and completion deduplication without real-time waiting.
- **Multi-Viewport Verification:** Tests override `tester.view.physicalSize` (`390×844` mobile, `1280×800` desktop, and `1280×260` / `760×260` compact height) and inspect `tester.takeException()` to guarantee zero `RenderFlex` overflows across form factors.
- **Scoped Widget Finders:** Assertions use `find.descendant(of: find.byType(...), matching: ...)` so shared labels across cards and `AppBar` indicators are verified unambiguously.
