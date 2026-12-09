import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Shows live task completion progress with a smooth animated progress bar.
///
/// Safely handles zero tasks without division-by-zero errors and surfaces any
/// overdue task count clearly.
class DailyProgressCard extends StatelessWidget {
  const DailyProgressCard({
    super.key,
    required this.completedTasks,
    required this.totalTasks,
    this.overdueTasks = 0,
    this.compact = false,
  });

  final int completedTasks;
  final int totalTasks;
  final int overdueTasks;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final double progress = totalTasks <= 0
        ? 0.0
        : (completedTasks / totalTasks).clamp(0.0, 1.0);
    final int percentage = (progress * 100).round();
    final int remainingTasks = (totalTasks - completedTasks).clamp(
      0,
      totalTasks,
    );

    final String subtitleText = totalTasks == 0
        ? 'No tasks created yet'
        : '$completedTasks of $totalTasks tasks completed';

    final String statusMessage;
    if (totalTasks == 0) {
      statusMessage = 'Add your first task to start tracking progress';
    } else if (remainingTasks == 0) {
      statusMessage = 'All tasks are completed!';
    } else {
      statusMessage =
          '$remainingTasks pending ${remainingTasks == 1 ? 'task' : 'tasks'} remaining';
    }

    return Card(
      child: Padding(
        padding: EdgeInsets.all(compact ? 16 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daily Progress',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitleText,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$percentage%',
                    style: textTheme.labelLarge?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: compact ? 12 : 16),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.0, end: progress),
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutCubic,
              builder: (context, animatedValue, _) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: animatedValue,
                    minHeight: 10,
                    backgroundColor: colorScheme.surfaceContainerHighest,
                    color: colorScheme.primary,
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.insights_rounded,
                      size: 16,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        statusMessage,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                if (overdueTasks > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.danger(
                        theme.brightness,
                      ).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '$overdueTasks overdue',
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.danger(theme.brightness),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
