import 'package:flutter/material.dart';

import '../services/storage_service.dart';

/// Manages and persists the application's active [ThemeMode] via [ChangeNotifier].
///
/// Widgets listening to this provider automatically rebuild whenever the user
/// switches between Light, Dark, or System themes, and the choice is saved
/// locally with `shared_preferences`.
class ThemeProvider extends ChangeNotifier {
  ThemeProvider({StorageService? storageService})
    : _storageService = storageService ?? StorageService();

  final StorageService _storageService;
  ThemeMode _themeMode = ThemeMode.system;

  /// Returns the currently selected [ThemeMode].
  ThemeMode get themeMode => _themeMode;

  /// Human-readable label for the selected [ThemeMode].
  String get themeModeLabel {
    switch (_themeMode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System';
    }
  }

  /// Restores the saved theme preference when the application launches.
  Future<void> loadThemeMode() async {
    _themeMode = await _storageService.loadThemeMode();
    notifyListeners();
  }

  /// Returns true if the UI is currently rendered in dark mode.
  ///
  /// When [_themeMode] is [ThemeMode.system], this checks the device/browser
  /// platform brightness via [MediaQuery.platformBrightnessOf].
  bool isDarkActive(BuildContext context) {
    if (_themeMode == ThemeMode.dark) {
      return true;
    }
    if (_themeMode == ThemeMode.light) {
      return false;
    }
    return MediaQuery.platformBrightnessOf(context) == Brightness.dark;
  }

  /// Updates the active theme mode, notifies listeners, and persists it.
  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) {
      return;
    }
    _themeMode = mode;
    notifyListeners();
    await _storageService.saveThemeMode(mode);
  }

  /// Convenience toggle between Light and Dark modes from quick UI controls.
  Future<void> toggleTheme(BuildContext context) async {
    final nextMode = isDarkActive(context) ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(nextMode);
  }
}
