import 'package:flutter/material.dart';

import '../models/focus_model.dart';
import '../theme/app_colors.dart';

/// Displays live focus metrics and current timer status on the Dashboard.
class FocusOverviewCard extends StatelessWidget {
  const FocusOverviewCard({
    super.key,
    required this.todayStudyTime,
    required this.completedSessionsToday,
    required this.dailyGoalSessions,
    required this.streakDays,
    required this.goalProgress,
    required this.timerStatus,
    required this.activeSessionLabel,
    required this.formattedRemainingTime,
    required this.onOpenFocusTimer,
    this.compact = false,
  });

  final String todayStudyTime;
  final int completedSessionsToday;
  final int dailyGoalSessions;
  final int streakDays;
  final double goalProgress;
  final FocusTimerStatus timerStatus;
  final String activeSessionLabel;
  final String formattedRemainingTime;
  final VoidCallback onOpenFocusTimer;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final Color statusBackground;
    final Color statusForeground;
    final String statusLabel;

    switch (timerStatus) {
      case FocusTimerStatus.running:
        final activeColor = AppColors.success(theme.brightness);
        statusBackground = activeColor.withValues(alpha: 0.14);
        statusForeground = activeColor;
        statusLabel = '$activeSessionLabel • $formattedRemainingTime';
      case FocusTimerStatus.paused:
        final pausedColor = AppColors.warning(theme.brightness);
        statusBackground = pausedColor.withValues(alpha: 0.14);
        statusForeground = pausedColor;
        statusLabel = 'Paused • $formattedRemainingTime';
      case FocusTimerStatus.idle:
        statusBackground = colorScheme.secondaryContainer;
        statusForeground = colorScheme.onSecondaryContainer;
        statusLabel = 'Ready • $formattedRemainingTime';
    }

    return Card(
      child: Padding(
        padding: EdgeInsets.all(compact ? 16 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.timelapse_rounded,
                    color: colorScheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Focus Overview',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusBackground,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          statusLabel,
                          style: textTheme.labelSmall?.copyWith(
                            color: statusForeground,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: compact ? 14 : 18),
            Row(
              children: [
                Expanded(
                  child: _FocusMetric(
                    label: 'Study Time',
                    value: todayStudyTime,
                  ),
                ),
                Expanded(
                  child: _FocusMetric(
                    label: 'Sessions',
                    value: '$completedSessionsToday/$dailyGoalSessions',
                  ),
                ),
                Expanded(
                  child: _FocusMetric(
                    label: 'Streak',
                    value: '${streakDays}d',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: goalProgress,
                minHeight: 8,
                backgroundColor: colorScheme.surfaceContainerHighest,
                color: colorScheme.secondary,
              ),
            ),
            SizedBox(height: compact ? 14 : 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: onOpenFocusTimer,
                icon: Icon(
                  timerStatus == FocusTimerStatus.running
                      ? Icons.timer_rounded
                      : Icons.play_arrow_rounded,
                ),
                label: Text(
                  timerStatus == FocusTimerStatus.idle
                      ? 'Open Focus Timer'
                      : 'View Active Timer',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FocusMetric extends StatelessWidget {
  const _FocusMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
