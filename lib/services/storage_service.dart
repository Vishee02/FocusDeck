import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/focus_model.dart';
import '../models/task_model.dart';

/// Persists tasks, theme preferences, focus session history, and timer
/// durations locally using [SharedPreferences].
///
/// Keeping serialization and error recovery in a service class keeps providers
/// focused on state management and avoids mixing storage code into widgets.
class StorageService {
  static const String tasksStorageKey = 'spm_tasks_v1';
  static const String themeModeStorageKey = 'spm_theme_mode_v1';
  static const String focusSessionsStorageKey = 'spm_focus_sessions_v1';
  static const String focusDurationsStorageKey = 'spm_focus_durations_v1';

  /// Loads saved tasks from local storage.
  ///
  /// Returns an empty list if nothing has been stored yet or if the stored JSON
  /// is empty/corrupted. Invalid individual task entries are skipped safely.
  Future<List<Task>> loadTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawJson = prefs.getString(tasksStorageKey);
      if (rawJson == null || rawJson.trim().isEmpty) {
        return [];
      }

      final decoded = jsonDecode(rawJson);
      if (decoded is! List) {
        return [];
      }

      final loadedTasks = <Task>[];
      for (final item in decoded) {
        if (item is Map) {
          try {
            loadedTasks.add(Task.fromJson(Map<String, dynamic>.from(item)));
          } catch (_) {
            // Skip malformed task entries instead of failing the entire load.
          }
        }
      }
      return loadedTasks;
    } catch (_) {
      return [];
    }
  }

  /// Serializes and saves the complete task list as a JSON string.
  Future<void> saveTasks(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(tasks.map((task) => task.toJson()).toList());
    await prefs.setString(tasksStorageKey, encoded);
  }

  /// Loads the persisted [ThemeMode], defaulting to [ThemeMode.system] when
  /// missing or unrecognized.
  Future<ThemeMode> loadThemeMode() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final storedValue = prefs.getString(themeModeStorageKey);
      switch (storedValue) {
        case 'light':
          return ThemeMode.light;
        case 'dark':
          return ThemeMode.dark;
        case 'system':
        default:
          return ThemeMode.system;
      }
    } catch (_) {
      return ThemeMode.system;
    }
  }

  /// Persists the selected [ThemeMode] across app restarts.
  Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(themeModeStorageKey, mode.name);
  }

  /// Loads persisted focus and break session history.
  ///
  /// Invalid JSON payloads or individual malformed entries are skipped cleanly.
  Future<List<FocusSession>> loadFocusSessions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawJson = prefs.getString(focusSessionsStorageKey);
      if (rawJson == null || rawJson.trim().isEmpty) {
        return [];
      }

      final decoded = jsonDecode(rawJson);
      if (decoded is! List) {
        return [];
      }

      final sessions = <FocusSession>[];
      for (final item in decoded) {
        if (item is Map) {
          try {
            sessions.add(
              FocusSession.fromJson(Map<String, dynamic>.from(item)),
            );
          } catch (_) {
            // Skip corrupted session records cleanly.
          }
        }
      }
      return sessions;
    } catch (_) {
      return [];
    }
  }

  /// Persists the list of completed focus and break sessions as JSON.
  Future<void> saveFocusSessions(List<FocusSession> sessions) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(sessions.map((s) => s.toJson()).toList());
    await prefs.setString(focusSessionsStorageKey, encoded);
  }

  /// Loads user-configured Pomodoro durations, falling back to defaults.
  Future<FocusDurations> loadFocusDurations() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawJson = prefs.getString(focusDurationsStorageKey);
      if (rawJson == null || rawJson.trim().isEmpty) {
        return const FocusDurations();
      }

      final decoded = jsonDecode(rawJson);
      if (decoded is! Map) {
        return const FocusDurations();
      }
      return FocusDurations.fromJson(Map<String, dynamic>.from(decoded));
    } catch (_) {
      return const FocusDurations();
    }
  }

  /// Persists customized Pomodoro durations across restarts.
  Future<void> saveFocusDurations(FocusDurations durations) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      focusDurationsStorageKey,
      jsonEncode(durations.toJson()),
    );
  }
}
