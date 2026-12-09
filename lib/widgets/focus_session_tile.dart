import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/focus_model.dart';
import '../theme/app_colors.dart';

/// Displays a single completed focus or break session in the history list.
class FocusSessionTile extends StatelessWidget {
  const FocusSessionTile({super.key, required this.session});

  final FocusSession session;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    final Color accentColor;
    final IconData icon;
    switch (session.sessionType) {
      case FocusSessionType.focus:
        accentColor = colorScheme.primary;
        icon = Icons.psychology_outlined;
      case FocusSessionType.shortBreak:
        accentColor = AppColors.success(theme.brightness);
        icon = Icons.coffee_outlined;
      case FocusSessionType.longBreak:
        accentColor = colorScheme.tertiary;
        icon = Icons.self_improvement_outlined;
    }

    final durationMinutes = session.durationMinutes;
    final durationLabel = durationMinutes >= 1
        ? '$durationMinutes min'
        : '${session.duration.inSeconds} sec';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: accentColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        session.sessionType.label,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: session.sessionType.countsAsStudyTime
                              ? colorScheme.primaryContainer
                              : colorScheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          session.sessionType.countsAsStudyTime
                              ? 'Study time'
                              : 'Break',
                          style: textTheme.labelSmall?.copyWith(
                            color: session.sessionType.countsAsStudyTime
                                ? colorScheme.onPrimaryContainer
                                : colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatTimeRange(session.startTime, session.completedAt),
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              durationLabel,
              style: textTheme.titleSmall?.copyWith(
                color: accentColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTimeRange(DateTime start, DateTime end) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final endDay = DateTime(end.year, end.month, end.day);

    final startStr = DateFormat('h:mm a').format(start);
    final endStr = DateFormat('h:mm a').format(end);

    if (endDay == today) {
      return 'Today • $startStr – $endStr';
    }
    if (endDay == today.subtract(const Duration(days: 1))) {
      return 'Yesterday • $startStr – $endStr';
    }
    final dateStr = DateFormat('MMM d').format(end);
    return '$dateStr • $startStr – $endStr';
  }
}
