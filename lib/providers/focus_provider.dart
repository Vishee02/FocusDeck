import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/focus_model.dart';
import '../services/storage_service.dart';

/// Central state manager for the Pomodoro timer, duration preferences, and
/// persisted session history.
///
/// Uses a target completion timestamp (`_endTime`) instead of decrementing a
/// counter by 1 each second so countdown accuracy stays exact even if the app
/// is backgrounded or paused by the OS.
class FocusProvider extends ChangeNotifier {
  FocusProvider({StorageService? storageService, DateTime Function()? clock})
    : _storageService = storageService ?? StorageService(),
      _now = clock ?? DateTime.now;

  static const int dailyFocusGoal = 4;

  final StorageService _storageService;
  final DateTime Function() _now;

  FocusDurations _durations = const FocusDurations();
  FocusSessionType _sessionType = FocusSessionType.focus;
  FocusTimerStatus _status = FocusTimerStatus.idle;

  int _totalSeconds = FocusDurations.defaultFocusMinutes * 60;
  int _remainingSeconds = FocusDurations.defaultFocusMinutes * 60;

  Timer? _ticker;
  DateTime? _endTime;
  DateTime? _sessionStartTime;
  String? _activeSessionToken;
  int _sessionCounter = 0;

  List<FocusSession> _sessions = [];
  FocusSession? _lastCompletedSession;
  int _completionCounter = 0;
  bool _isDisposed = false;

  /// User-configured durations for Focus, Short Break, and Long Break.
  FocusDurations get durations => _durations;

  /// Active mode selected on the timer.
  FocusSessionType get sessionType => _sessionType;

  /// Current lifecycle state (`idle`, `running`, or `paused`).
  FocusTimerStatus get status => _status;

  /// Total planned duration of the current session in seconds.
  int get totalSeconds => _totalSeconds;

  /// Remaining seconds in the current session.
  int get remainingSeconds => _remainingSeconds;

  bool get isRunning => _status == FocusTimerStatus.running;
  bool get isPaused => _status == FocusTimerStatus.paused;
  bool get isIdle => _status == FocusTimerStatus.idle;

  /// Fraction of remaining time from `1.0` (full) down to `0.0` (complete).
  double get progress {
    if (_totalSeconds <= 0) {
      return 0.0;
    }
    return (_remainingSeconds / _totalSeconds).clamp(0.0, 1.0);
  }

  /// Countdown formatted as `MM:SS` (e.g., `"25:00"` or `"04:09"`).
  String get formattedRemainingTime {
    final minutes = (_remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  /// All recorded sessions ordered newest first.
  List<FocusSession> get sessions => List.unmodifiable(_sessions);

  /// Recent sessions displayed in the Focus Timer history list.
  List<FocusSession> get recentSessions =>
      List.unmodifiable(_sessions.take(15));

  /// Most recently completed session, used to show a completion message.
  FocusSession? get lastCompletedSession => _lastCompletedSession;

  /// Monotonic counter incremented each time a session completes naturally.
  int get completionCounter => _completionCounter;

  /// Today's completed focus sessions (excludes short and long breaks).
  List<FocusSession> get todayFocusSessions {
    final today = _now();
    return _sessions
        .where(
          (session) =>
              session.sessionType.countsAsStudyTime &&
              _isSameLocalDay(session.completedAt, today),
        )
        .toList();
  }

  /// Number of focus sessions completed today.
  int get todayCompletedFocusCount => todayFocusSessions.length;

  /// Number of break sessions completed today (tracked separately from study).
  int get todayCompletedBreakCount {
    final today = _now();
    return _sessions
        .where(
          (session) =>
              !session.sessionType.countsAsStudyTime &&
              _isSameLocalDay(session.completedAt, today),
        )
        .length;
  }

  /// Total actual study duration completed today (excludes breaks).
  Duration get todayStudyDuration {
    var total = Duration.zero;
    for (final session in todayFocusSessions) {
      total += session.duration;
    }
    return total;
  }

  /// Readable summary of today's study duration (e.g., `"50m"` or `"1h 15m"`).
  String get formattedTodayStudyTime {
    final totalMinutes = todayStudyDuration.inMinutes;
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    if (hours == 0) {
      return '${minutes}m';
    }
    if (minutes == 0) {
      return '${hours}h';
    }
    return '${hours}h ${minutes}m';
  }

  /// Progress toward the daily focus session goal clamped to `[0.0, 1.0]`.
  double get todayGoalProgress =>
      (todayCompletedFocusCount / dailyFocusGoal).clamp(0.0, 1.0);

  /// Consecutive calendar days with at least one completed focus session.
  int get studyStreakDays {
    final activeDays = <DateTime>{};
    for (final session in _sessions) {
      if (session.sessionType.countsAsStudyTime) {
        final date = session.completedAt;
        activeDays.add(DateTime(date.year, date.month, date.day));
      }
    }
    if (activeDays.isEmpty) {
      return 0;
    }

    final now = _now();
    var cursor = DateTime(now.year, now.month, now.day);
    if (!activeDays.contains(cursor)) {
      final yesterday = cursor.subtract(const Duration(days: 1));
      if (!activeDays.contains(yesterday)) {
        return 0;
      }
      cursor = yesterday;
    }

    var streak = 0;
    while (activeDays.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Restores custom durations and session history from local storage.
  Future<void> loadFocusData() async {
    final loadedDurations = await _storageService.loadFocusDurations();
    final loadedSessions = await _storageService.loadFocusSessions()
      ..sort((a, b) => b.completedAt.compareTo(a.completedAt));

    if (_isDisposed) {
      return;
    }

    _durations = loadedDurations;
    _sessions = loadedSessions;

    // Only refresh countdown seconds if no session is currently active.
    if (_status == FocusTimerStatus.idle) {
      _totalSeconds = _durations.minutesFor(_sessionType) * 60;
      _remainingSeconds = _totalSeconds;
    }
    notifyListeners();
  }

  /// Switches between Focus, Short Break, and Long Break modes.
  ///
  /// Switching resets any unfinished run without logging it as completed.
  void selectSessionType(FocusSessionType type) {
    if (_sessionType == type && _status == FocusTimerStatus.idle) {
      return;
    }
    _clearActiveRun();
    _sessionType = type;
    _status = FocusTimerStatus.idle;
    _totalSeconds = _durations.minutesFor(type) * 60;
    _remainingSeconds = _totalSeconds;
    notifyListeners();
  }

  /// Starts a fresh session or resumes a paused session without creating
  /// duplicate timers.
  void start() {
    if (_status == FocusTimerStatus.running) {
      return;
    }
    if (_status == FocusTimerStatus.paused) {
      resume();
      return;
    }

    _totalSeconds = _durations.minutesFor(_sessionType) * 60;
    _remainingSeconds = _totalSeconds;

    final startTimestamp = _now();
    _sessionStartTime = startTimestamp;
    _activeSessionToken =
        'session_${startTimestamp.microsecondsSinceEpoch}_${_sessionCounter++}';
    _endTime = startTimestamp.add(Duration(seconds: _remainingSeconds));
    _status = FocusTimerStatus.running;

    _startTicker();
    notifyListeners();
  }

  /// Pauses the running timer while preserving the exact remaining seconds.
  Future<void> pause() async {
    if (_status != FocusTimerStatus.running) {
      return;
    }

    await syncWithClock();
    if (_isDisposed || _status != FocusTimerStatus.running) {
      return;
    }

    _ticker?.cancel();
    _ticker = null;
    _endTime = null;
    _status = FocusTimerStatus.paused;
    notifyListeners();
  }

  /// Resumes a paused timer by recalculating a new target end timestamp.
  void resume() {
    if (_status != FocusTimerStatus.paused) {
      return;
    }
    if (_remainingSeconds <= 0) {
      unawaited(_completeActiveSession());
      return;
    }

    _endTime = _now().add(Duration(seconds: _remainingSeconds));
    _status = FocusTimerStatus.running;
    _startTicker();
    notifyListeners();
  }

  /// Cancels and resets the current timer without counting it as completed.
  void reset() {
    _clearActiveRun();
    _status = FocusTimerStatus.idle;
    _totalSeconds = _durations.minutesFor(_sessionType) * 60;
    _remainingSeconds = _totalSeconds;
    notifyListeners();
  }

  /// Saves custom timer durations locally.
  ///
  /// When idle, updates the ready clock immediately. When a session is running
  /// or paused, keeps the current countdown intact and applies the new values to
  /// the next session.
  Future<void> updateDurations(FocusDurations newDurations) async {
    _durations = newDurations;
    if (_status == FocusTimerStatus.idle) {
      _totalSeconds = _durations.minutesFor(_sessionType) * 60;
      _remainingSeconds = _totalSeconds;
    }
    notifyListeners();
    await _storageService.saveFocusDurations(_durations);
  }

  /// Recalculates remaining time against the wall-clock target timestamp.
  ///
  /// Called periodically by `Timer.periodic` and whenever the app resumes from
  /// the background so countdowns stay accurate without drift.
  Future<void> syncWithClock() async {
    if (_isDisposed ||
        _status != FocusTimerStatus.running ||
        _endTime == null) {
      return;
    }

    final remainingMs = _endTime!.difference(_now()).inMilliseconds;
    if (remainingMs <= 0) {
      _remainingSeconds = 0;
      await _completeActiveSession();
      return;
    }

    // Ceiling avoids skipping a second when the event loop fires slightly late.
    final nextRemaining = (remainingMs / 1000).ceil().clamp(0, _totalSeconds);
    if (nextRemaining != _remainingSeconds) {
      _remainingSeconds = nextRemaining;
      notifyListeners();
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 500), (_) {
      unawaited(syncWithClock());
    });
  }

  void _clearActiveRun() {
    _ticker?.cancel();
    _ticker = null;
    _endTime = null;
    _sessionStartTime = null;
    _activeSessionToken = null;
  }

  Future<void> _completeActiveSession() async {
    final token = _activeSessionToken;
    if (_status != FocusTimerStatus.running || token == null) {
      return;
    }

    // Clear active run state synchronously before awaiting storage so duplicate
    // completions can never fire for the same session.
    final completedAt = _now();
    final startTime =
        _sessionStartTime ??
        completedAt.subtract(Duration(seconds: _totalSeconds));
    final completedDuration = Duration(seconds: _totalSeconds);
    final completedType = _sessionType;

    _clearActiveRun();
    _status = FocusTimerStatus.idle;
    _totalSeconds = _durations.minutesFor(_sessionType) * 60;
    _remainingSeconds = _totalSeconds;

    final alreadyRecorded = _sessions.any((session) => session.id == token);
    if (!alreadyRecorded) {
      final session = FocusSession(
        id: token,
        sessionType: completedType,
        duration: completedDuration,
        startTime: startTime,
        completedAt: completedAt,
      );
      _sessions = [session, ..._sessions];
      _lastCompletedSession = session;
      _completionCounter++;
    }

    notifyListeners();

    if (!alreadyRecorded) {
      await _storageService.saveFocusSessions(_sessions);
    }
  }

  bool _isSameLocalDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  void dispose() {
    _isDisposed = true;
    _clearActiveRun();
    super.dispose();
  }
}
