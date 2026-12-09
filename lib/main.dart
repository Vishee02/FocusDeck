import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/focus_provider.dart';
import 'providers/task_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/main_navigation_screen.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Preload saved theme mode, tasks, and focus sessions before launching UI
  // so startup renders restored user state cleanly without flicker.
  final storageService = StorageService();
  final themeProvider = ThemeProvider(storageService: storageService);
  final taskProvider = TaskProvider(storageService: storageService);
  final focusProvider = FocusProvider(storageService: storageService);

  await Future.wait([
    themeProvider.loadThemeMode(),
    taskProvider.loadTasks(),
    focusProvider.loadFocusData(),
  ]);

  runApp(
    StudentProductivityApp(
      themeProvider: themeProvider,
      taskProvider: taskProvider,
      focusProvider: focusProvider,
    ),
  );
}

/// Root widget of the FocusDeck application.
///
/// Registers [ThemeProvider], [TaskProvider], and [FocusProvider] at the top of
/// the widget tree so every screen shares consistent state.
class StudentProductivityApp extends StatelessWidget {
  const StudentProductivityApp({
    super.key,
    this.themeProvider,
    this.taskProvider,
    this.focusProvider,
  });

  final ThemeProvider? themeProvider;
  final TaskProvider? taskProvider;
  final FocusProvider? focusProvider;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        if (themeProvider != null)
          ChangeNotifierProvider<ThemeProvider>.value(value: themeProvider!)
        else
          ChangeNotifierProvider<ThemeProvider>(
            create: (_) => ThemeProvider()..loadThemeMode(),
          ),
        if (taskProvider != null)
          ChangeNotifierProvider<TaskProvider>.value(value: taskProvider!)
        else
          ChangeNotifierProvider<TaskProvider>(
            create: (_) => TaskProvider()..loadTasks(),
          ),
        if (focusProvider != null)
          ChangeNotifierProvider<FocusProvider>.value(value: focusProvider!)
        else
          ChangeNotifierProvider<FocusProvider>(
            create: (_) => FocusProvider()..loadFocusData(),
          ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, activeThemeProvider, _) {
          return MaterialApp(
            title: 'FocusDeck',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: activeThemeProvider.themeMode,
            home: const MainNavigationScreen(),
          );
        },
      ),
    );
  }
}
