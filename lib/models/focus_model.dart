/// Types of Pomodoro timer sessions supported by the app.
enum FocusSessionType {
  focus,
  shortBreak,
  longBreak;

  /// Human-readable label displayed in chips, headers, and history cards.
  String get label {
    switch (this) {
      case FocusSessionType.focus:
        return 'Focus';
      case FocusSessionType.shortBreak:
        return 'Short Break';
      case FocusSessionType.longBreak:
        return 'Long Break';
    }
  }

  /// Short guidance text describing the purpose of each session mode.
  String get subtitle {
    switch (this) {
      case FocusSessionType.focus:
        return 'Deep study session without distractions';
      case FocusSessionType.shortBreak:
        return 'Quick stretch and eye rest between rounds';
      case FocusSessionType.longBreak:
        return 'Recharge after completing several focus rounds';
    }
  }

  /// Only focus sessions count toward daily study duration and study goals.
  bool get countsAsStudyTime => this == FocusSessionType.focus;
}

/// Lifecycle state of the Pomodoro countdown timer.
enum FocusTimerStatus {
  idle,
  running,
  paused;

  /// Short status text used on Dashboard and Focus Timer badges.
  String get label {
    switch (this) {
      case FocusTimerStatus.idle:
        return 'Ready';
      case FocusTimerStatus.running:
        return 'Running';
      case FocusTimerStatus.paused:
        return 'Paused';
    }
  }
}

/// User-configurable Pomodoro durations (in minutes) persisted locally.
class FocusDurations {
  const FocusDurations({
    this.focusMinutes = defaultFocusMinutes,
    this.shortBreakMinutes = defaultShortBreakMinutes,
    this.longBreakMinutes = defaultLongBreakMinutes,
  });

  static const int defaultFocusMinutes = 25;
  static const int defaultShortBreakMinutes = 5;
  static const int defaultLongBreakMinutes = 15;

  static const int minMinutes = 1;
  static const int maxFocusMinutes = 120;
  static const int maxBreakMinutes = 60;

  final int focusMinutes;
  final int shortBreakMinutes;
  final int longBreakMinutes;

  /// Returns the configured duration in minutes for [type].
  int minutesFor(FocusSessionType type) {
    switch (type) {
      case FocusSessionType.focus:
        return focusMinutes;
      case FocusSessionType.shortBreak:
        return shortBreakMinutes;
      case FocusSessionType.longBreak:
        return longBreakMinutes;
    }
  }

  /// Converts durations to a JSON map for `SharedPreferences`.
  Map<String, dynamic> toJson() {
    return {
      'focusMinutes': focusMinutes,
      'shortBreakMinutes': shortBreakMinutes,
      'longBreakMinutes': longBreakMinutes,
    };
  }

  /// Restores durations from JSON, safely clamping invalid values to defaults.
  factory FocusDurations.fromJson(Map<String, dynamic> json) {
    int parseMinutes(
      dynamic raw,
      int fallback,
      int min,
      int max,
    ) {
      final parsed = raw is int ? raw : int.tryParse(raw?.toString() ?? '');
      if (parsed == null || parsed < min || parsed > max) {
        return fallback;
      }
      return parsed;
    }

    return FocusDurations(
      focusMinutes: parseMinutes(
        json['focusMinutes'],
        defaultFocusMinutes,
        minMinutes,
        maxFocusMinutes,
      ),
      shortBreakMinutes: parseMinutes(
        json['shortBreakMinutes'],
        defaultShortBreakMinutes,
        minMinutes,
        maxBreakMinutes,
      ),
      longBreakMinutes: parseMinutes(
        json['longBreakMinutes'],
        defaultLongBreakMinutes,
        minMinutes,
        maxBreakMinutes,
      ),
    );
  }
}

/// Immutable record of a single completed focus or break session.
class FocusSession {
  const FocusSession({
    required this.id,
    required this.sessionType,
    required this.duration,
    required this.startTime,
    required this.completedAt,
  });

  final String id;
  final FocusSessionType sessionType;
  final Duration duration;
  final DateTime startTime;
  final DateTime completedAt;

  /// Whole minutes completed in this session.
  int get durationMinutes => duration.inMinutes;

  /// Serializes this session into JSON for local storage.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sessionType': sessionType.name,
      'durationSeconds': duration.inSeconds,
      'startTime': startTime.toIso8601String(),
      'completedAt': completedAt.toIso8601String(),
    };
  }

  /// Restores a [FocusSession] from stored JSON.
  ///
  /// Throws [FormatException] when required fields are missing or invalid so
  /// callers can skip corrupted entries cleanly.
  factory FocusSession.fromJson(Map<String, dynamic> json) {
    final rawId = json['id']?.toString().trim() ?? '';
    final rawType = json['sessionType']?.toString() ?? '';
    final rawSeconds = json['durationSeconds'];
    final durationSeconds = rawSeconds is int
        ? rawSeconds
        : int.tryParse(rawSeconds?.toString() ?? '');
    final parsedStart = DateTime.tryParse(json['startTime']?.toString() ?? '');
    final parsedCompleted = DateTime.tryParse(
      json['completedAt']?.toString() ?? '',
    );

    if (rawId.isEmpty ||
        durationSeconds == null ||
        durationSeconds <= 0 ||
        parsedStart == null ||
        parsedCompleted == null) {
      throw const FormatException('Invalid focus session JSON payload.');
    }

    final parsedType = FocusSessionType.values.firstWhere(
      (type) => type.name == rawType,
      orElse: () => FocusSessionType.focus,
    );

    return FocusSession(
      id: rawId,
      sessionType: parsedType,
      duration: Duration(seconds: durationSeconds),
      startTime: parsedStart,
      completedAt: parsedCompleted,
    );
  }
}
