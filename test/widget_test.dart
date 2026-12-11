import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:student_productivity_manager/main.dart';
import 'package:student_productivity_manager/models/focus_model.dart';
import 'package:student_productivity_manager/models/task_model.dart';
import 'package:student_productivity_manager/providers/focus_provider.dart';
import 'package:student_productivity_manager/providers/task_provider.dart';
import 'package:student_productivity_manager/screens/settings_screen.dart';
import 'package:student_productivity_manager/services/storage_service.dart';
import 'package:student_productivity_manager/theme/app_colors.dart';
import 'package:student_productivity_manager/widgets/focus_overview_card.dart';
import 'package:student_productivity_manager/widgets/focus_settings_card.dart';
import 'package:student_productivity_manager/widgets/focusdeck_logo.dart';
import 'package:student_productivity_manager/widgets/quick_actions_card.dart';
import 'package:student_productivity_manager/widgets/summary_stat_card.dart';
import 'package:student_productivity_manager/widgets/upcoming_deadlines_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Task serialization round-trip and overdue helper', () {
    final now = DateTime(2026, 12, 9, 10, 0);
    final pastDeadline = DateTime(2020, 1, 1, 10, 0);
    final task = Task(
      id: 't1',
      title: 'OS Assignment',
      description: 'Kernel scheduling report',
      subject: 'CS 320',
      priority: TaskPriority.high,
      deadline: pastDeadline,
      createdAt: now,
    );

    final json = task.toJson();
    final restored = Task.fromJson(json);

    expect(restored.id, task.id);
    expect(restored.title, task.title);
    expect(restored.description, task.description);
    expect(restored.subject, task.subject);
    expect(restored.priority, task.priority);
    expect(restored.deadline, task.deadline);
    expect(restored.isCompleted, false);
    expect(restored.createdAt, task.createdAt);
    expect(restored.isOverdue, isTrue);
    expect(restored.copyWith(isCompleted: true).isOverdue, isFalse);
  });

  test('FocusSession and FocusDurations serialization and invalid data', () async {
    final start = DateTime(2026, 12, 9, 9, 0);
    final end = DateTime(2026, 12, 9, 9, 25);
    final session = FocusSession(
      id: 's1',
      sessionType: FocusSessionType.focus,
      duration: const Duration(minutes: 25),
      startTime: start,
      completedAt: end,
    );

    final restoredSession = FocusSession.fromJson(session.toJson());
    expect(restoredSession.id, 's1');
    expect(restoredSession.sessionType, FocusSessionType.focus);
    expect(restoredSession.duration, const Duration(minutes: 25));
    expect(restoredSession.startTime, start);
    expect(restoredSession.completedAt, end);

    SharedPreferences.setMockInitialValues({
      StorageService.tasksStorageKey: '{not valid json',
      StorageService.themeModeStorageKey: 'unknown_mode',
      StorageService.focusSessionsStorageKey: 'invalid_sessions',
      StorageService.focusDurationsStorageKey: '{"focusMinutes": -5}',
    });

    final storage = StorageService();
    expect(await storage.loadTasks(), isEmpty);
    expect(await storage.loadThemeMode(), ThemeMode.system);
    expect(await storage.loadFocusSessions(), isEmpty);

    final durations = await storage.loadFocusDurations();
    expect(durations.focusMinutes, FocusDurations.defaultFocusMinutes);
    expect(
      durations.shortBreakMinutes,
      FocusDurations.defaultShortBreakMinutes,
    );
    expect(durations.longBreakMinutes, FocusDurations.defaultLongBreakMinutes);
  });

  test('TaskProvider CRUD, deadline sorting, and persistence', () async {
    final storage = StorageService();
    final provider = TaskProvider(storageService: storage);
    await provider.loadTasks();
    expect(provider.totalTasks, 0);
    expect(provider.completionPercentage, 0);

    final later = DateTime.now().add(const Duration(days: 2));
    final sooner = DateTime.now().add(const Duration(hours: 3));

    await provider.addTask(
      title: 'Later Task',
      subject: 'MATH 240',
      priority: TaskPriority.low,
      deadline: later,
    );
    await provider.addTask(
      title: 'Urgent Task',
      subject: 'CS 201',
      priority: TaskPriority.high,
      deadline: sooner,
    );

    expect(provider.totalTasks, 2);
    expect(provider.upcomingDeadlines.first.title, 'Urgent Task');

    final urgentId = provider.upcomingDeadlines.first.id;
    await provider.toggleTaskStatus(urgentId);
    expect(provider.completedTasks, 1);
    expect(provider.pendingTasks, 1);
    expect(provider.completionPercentage, 50);

    final reloadedProvider = TaskProvider(storageService: storage);
    await reloadedProvider.loadTasks();
    expect(reloadedProvider.totalTasks, 2);

    for (final task in reloadedProvider.tasks) {
      await reloadedProvider.deleteTask(task.id);
    }

    final afterDeleteProvider = TaskProvider(storageService: storage);
    await afterDeleteProvider.loadTasks();
    expect(afterDeleteProvider.totalTasks, 0);
  });

  test(
    'FocusProvider handles drift-free countdown, deduplication, breaks, and durations',
    () async {
      var fakeNow = DateTime(2026, 12, 9, 10, 0, 0);
      final storage = StorageService();
      final provider = FocusProvider(
        storageService: storage,
        clock: () => fakeNow,
      );
      addTearDown(provider.dispose);

      await provider.loadFocusData();
      expect(provider.remainingSeconds, 25 * 60);

      // Start, let 5 minutes pass, then reset -> should NOT record a session.
      provider.start();
      fakeNow = fakeNow.add(const Duration(minutes: 5));
      await provider.syncWithClock();
      expect(provider.remainingSeconds, 20 * 60);

      provider.reset();
      expect(provider.isIdle, isTrue);
      expect(provider.remainingSeconds, 25 * 60);
      expect(provider.sessions, isEmpty);

      // Start a Focus session, test duplicate start guard, background drift,
      // custom duration change while running, and completion deduplication.
      provider.start();
      provider.start(); // Ignored while already running.

      fakeNow = fakeNow.add(const Duration(minutes: 10));
      await provider.syncWithClock();
      expect(provider.remainingSeconds, 15 * 60);

      // Updating durations mid-session must not reset the active timer.
      await provider.updateDurations(
        const FocusDurations(
          focusMinutes: 30,
          shortBreakMinutes: 7,
          longBreakMinutes: 20,
        ),
      );
      expect(provider.isRunning, isTrue);
      expect(provider.remainingSeconds, 15 * 60);

      // Complete the active 25-minute focus session.
      fakeNow = fakeNow.add(const Duration(minutes: 15));
      await provider.syncWithClock();
      await provider.syncWithClock(); // Extra sync must not create a duplicate.

      expect(provider.isIdle, isTrue);
      expect(provider.sessions.length, 1);
      expect(provider.todayCompletedFocusCount, 1);
      expect(provider.todayStudyDuration, const Duration(minutes: 25));
      // Next session picks up the updated 30-minute focus duration.
      expect(provider.remainingSeconds, 30 * 60);

      // Complete a Short Break and verify it stays separate from study time.
      provider.selectSessionType(FocusSessionType.shortBreak);
      expect(provider.remainingSeconds, 7 * 60);
      provider.start();
      fakeNow = fakeNow.add(const Duration(minutes: 7));
      await provider.syncWithClock();

      expect(provider.sessions.length, 2);
      expect(provider.todayCompletedFocusCount, 1);
      expect(provider.todayCompletedBreakCount, 1);
      expect(provider.todayStudyDuration, const Duration(minutes: 25));

      // Verify persistence across provider restart.
      final restored = FocusProvider(storageService: storage, clock: () => fakeNow);
      addTearDown(restored.dispose);
      await restored.loadFocusData();
      expect(restored.sessions.length, 2);
      expect(restored.durations.focusMinutes, 30);
      expect(restored.todayStudyDuration, const Duration(minutes: 25));
    },
  );

  testWidgets('Dashboard handles zero tasks without division errors', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const StudentProductivityApp());
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('FocusDeck'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byType(FocusDeckLogo),
      ),
      findsOneWidget,
    );
    expect(find.text('Total Tasks'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);
    expect(find.text('Study Today'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(3));
    expect(find.text('0%'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(UpcomingDeadlinesSection),
        matching: find.text('No tasks yet'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.widgetWithText(SummaryStatCard, 'Completed'),
        matching: find.text('No tasks yet'),
      ),
      findsOneWidget,
    );
    expect(find.text('Focus Overview'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(FocusOverviewCard),
        matching: find.text('0m'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.widgetWithText(SummaryStatCard, 'Study Today'),
        matching: find.text('0m'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Mobile viewport uses NavigationBar and switches screens', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const StudentProductivityApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('FocusDeck'), findsOneWidget);
    expect(find.byType(FocusDeckLogo), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Tasks'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Task Manager'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Focus'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('25:00'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Settings'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(FocusDeckLogo), findsOneWidget);
    expect(find.text('FocusDeck'), findsNWidgets(2));
    expect(find.text('Plan smarter. Focus better.'), findsOneWidget);
    expect(find.text('Productivity and Task Management'), findsOneWidget);
    expect(find.text('1.0.0'), findsOneWidget);
    expect(find.text('Vishesh Mani Tripathi'), findsOneWidget);
    expect(find.text('Developed by Vishesh Mani Tripathi'), findsOneWidget);
  });

  testWidgets('Desktop CRUD flow updates live Dashboard and deletes cleanly', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const StudentProductivityApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(
      find.descendant(
        of: find.byType(NavigationRail),
        matching: find.text('FocusDeck'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(NavigationRail),
        matching: find.text('Plan smarter. Focus better.'),
      ),
      findsOneWidget,
    );

    await tester.tap(
      find.descendant(
        of: find.byType(QuickActionsCard),
        matching: find.text('Add Task'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Create Task'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a task title.'), findsOneWidget);
    expect(find.text('Please enter a subject name.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'Finish Lab 3');
    await tester.enterText(find.byType(TextFormField).at(1), 'CS 201');
    await tester.tap(find.widgetWithText(ChoiceChip, 'High'));
    await tester.tap(find.widgetWithText(FilledButton, 'Create Task'));
    await tester.pumpAndSettle();

    expect(find.text('Finish Lab 3'), findsOneWidget);
    expect(find.text('1'), findsNWidgets(2));

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationRail),
        matching: find.text('Tasks'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.radio_button_unchecked_rounded).first);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Completed (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Finish Lab 3'), findsOneWidget);

    await tester.tap(find.text('Finish Lab 3'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'Finish Lab 3 Updated',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Save Changes'));
    await tester.pumpAndSettle();
    expect(find.text('Finish Lab 3 Updated'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline_rounded).first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'All (0)'));
    await tester.pumpAndSettle();
    expect(find.text('No tasks yet'), findsOneWidget);
  });

  testWidgets(
    'Pomodoro timer stays active across screens and logs completed session',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var fakeNow = DateTime(2026, 12, 9, 14, 0, 0);
      final focusProvider = FocusProvider(clock: () => fakeNow);
      await focusProvider.loadFocusData();
      addTearDown(focusProvider.dispose);

      await tester.pumpWidget(
        StudentProductivityApp(focusProvider: focusProvider),
      );
      await tester.pumpAndSettle();

      // Open Focus screen from Dashboard button.
      await tester.ensureVisible(find.text('Open Focus Timer'));
      await tester.tap(find.text('Open Focus Timer'));
      await tester.pumpAndSettle();
      expect(find.text('25:00'), findsOneWidget);

      // Start timer and advance clock by 5 seconds.
      await tester.tap(find.text('Start'));
      await tester.pump();
      fakeNow = fakeNow.add(const Duration(seconds: 5));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('24:55'), findsOneWidget);

      // Switch back to Dashboard while timer continues running.
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationRail),
          matching: find.text('Dashboard'),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.descendant(
          of: find.byType(FocusOverviewCard),
          matching: find.text('Focus • 24:55'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Focus • 24:55'),
        ),
        findsOneWidget,
      );
      expect(find.text('View Active Timer'), findsOneWidget);

      // Return to Focus screen, pause, resume, and complete session.
      await tester.ensureVisible(find.text('View Active Timer'));
      await tester.tap(find.text('View Active Timer'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text('Pause'));
      await tester.pumpAndSettle();
      expect(find.text('Paused'), findsOneWidget);
      expect(find.text('Resume'), findsOneWidget);

      await tester.tap(find.text('Resume'));
      await tester.pump();
      fakeNow = fakeNow.add(const Duration(minutes: 25));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(find.text('25m'), findsOneWidget);
      expect(find.text('1 / 4'), findsOneWidget);
      expect(find.text('25 min'), findsOneWidget);
      expect(find.text('Study time'), findsOneWidget);
      expect(find.textContaining('Focus session complete!'), findsOneWidget);
    },
  );

  testWidgets('Settings updates theme mode and validates custom focus durations', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const StudentProductivityApp());
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationRail),
        matching: find.text('Settings'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Active mode: System'), findsOneWidget);
    expect(find.text('Forest Dark Theme'), findsOneWidget);

    final initialTheme = Theme.of(tester.element(find.byType(SettingsScreen)));
    expect(initialTheme.brightness, Brightness.light);
    expect(initialTheme.scaffoldBackgroundColor, AppColors.lightBackground);
    expect(initialTheme.colorScheme.primary, AppColors.lightPrimary);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Dark'));
    await tester.pumpAndSettle();

    expect(find.text('Active mode: Dark'), findsOneWidget);
    final darkTheme = Theme.of(tester.element(find.byType(SettingsScreen)));
    expect(darkTheme.brightness, Brightness.dark);
    expect(darkTheme.scaffoldBackgroundColor, AppColors.darkBackground);
    expect(darkTheme.colorScheme.surface, AppColors.darkSurface);
    expect(darkTheme.colorScheme.primary, AppColors.darkPrimary);

    final savedTheme = await StorageService().loadThemeMode();
    expect(savedTheme, ThemeMode.dark);

    // Validate invalid duration input in FocusSettingsCard.
    final durationFields = find.descendant(
      of: find.byType(FocusSettingsCard),
      matching: find.byType(TextFormField),
    );
    await tester.ensureVisible(find.text('Save Durations'));
    await tester.enterText(durationFields.at(0), '0');
    await tester.tap(find.text('Save Durations'));
    await tester.pumpAndSettle();
    expect(find.text('Enter 1–120 min'), findsOneWidget);

    // Save valid custom durations and verify persistence.
    await tester.enterText(durationFields.at(0), '40');
    await tester.enterText(durationFields.at(1), '8');
    await tester.enterText(durationFields.at(2), '20');
    await tester.ensureVisible(find.text('Save Durations'));
    await tester.tap(find.text('Save Durations'));
    await tester.pumpAndSettle();

    final savedDurations = await StorageService().loadFocusDurations();
    expect(savedDurations.focusMinutes, 40);
    expect(savedDurations.shortBreakMinutes, 8);
    expect(savedDurations.longBreakMinutes, 20);
  });

  testWidgets(
    'Desktop sidebar avoids RenderFlex overflow at compact window height',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 260);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const StudentProductivityApp());
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(NavigationRail), findsOneWidget);

      // Verify compact rail mode (600-959px wide) at short height too.
      tester.view.physicalSize = const Size(760, 260);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      final settingsNav = find.descendant(
        of: find.byType(NavigationRail),
        matching: find.text('Settings'),
      );
      await tester.ensureVisible(settingsNav);
      await tester.tap(settingsNav);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Vishesh Mani Tripathi'), findsOneWidget);
    },
  );
}
