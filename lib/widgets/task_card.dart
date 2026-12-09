import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/task_model.dart';
import '../theme/app_colors.dart';

/// Reusable card displaying a [Task] with subject, priority, description,
/// deadline status (including overdue highlight), and quick actions.
class TaskCard extends StatefulWidget {
  const TaskCard({
    super.key,
    required this.task,
    this.onTap,
    this.onToggleStatus,
    this.onDelete,
  });

  final Task task;
  final VoidCallback? onTap;
  final VoidCallback? onToggleStatus;
  final VoidCallback? onDelete;

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final task = widget.task;
    final priorityColor = _priorityColor(task.priority, theme.brightness);
    final dangerColor = AppColors.danger(theme.brightness);
    final isOverdue = task.isOverdue;

    final statusColor = task.isCompleted
        ? AppColors.success(theme.brightness)
        : (isOverdue ? dangerColor : colorScheme.onSurfaceVariant);

    // Highlight the card border subtly when hovered on desktop or overdue.
    final Color borderColor;
    if (isOverdue) {
      borderColor = _isHovered
          ? dangerColor
          : dangerColor.withValues(alpha: 0.5);
    } else if (_isHovered && widget.onTap != null) {
      borderColor = colorScheme.primary.withValues(alpha: 0.45);
    } else {
      borderColor = colorScheme.outlineVariant;
    }

    final cardBackground = _isHovered && widget.onTap != null
        ? Color.alphaBlend(
            colorScheme.primary.withValues(alpha: 0.04),
            theme.cardTheme.color ?? colorScheme.surface,
          )
        : null;

    return Card(
      color: cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor),
      ),
      child: InkWell(
        onTap: widget.onTap,
        onHover: widget.onTap == null
            ? null
            : (hovered) {
                if (_isHovered != hovered) {
                  setState(() => _isHovered = hovered);
                }
              },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                onPressed: widget.onToggleStatus,
                tooltip: task.isCompleted
                    ? 'Mark as pending'
                    : 'Mark as completed',
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  task.isCompleted
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 22,
                  color: statusColor,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                        color: task.isCompleted
                            ? colorScheme.onSurfaceVariant
                            : colorScheme.onSurface,
                      ),
                    ),
                    if (task.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        task.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _MetaBadge(
                          label: task.subject,
                          backgroundColor: colorScheme.primaryContainer,
                          textColor: colorScheme.onPrimaryContainer,
                        ),
                        _MetaBadge(
                          label: task.priority.label,
                          backgroundColor: priorityColor.withValues(
                            alpha: 0.14,
                          ),
                          textColor: priorityColor,
                        ),
                        if (isOverdue)
                          _MetaBadge(
                            label: 'Overdue',
                            backgroundColor: dangerColor.withValues(
                              alpha: 0.14,
                            ),
                            textColor: dangerColor,
                          ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isOverdue
                                  ? Icons.warning_amber_rounded
                                  : Icons.schedule_rounded,
                              size: 14,
                              color: isOverdue
                                  ? dangerColor
                                  : colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _formatDeadline(task.deadline),
                              style: textTheme.bodySmall?.copyWith(
                                color: isOverdue
                                    ? dangerColor
                                    : colorScheme.onSurfaceVariant,
                                fontWeight: isOverdue
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (widget.onDelete != null) ...[
                const SizedBox(width: 4),
                IconButton(
                  onPressed: widget.onDelete,
                  tooltip: 'Delete task',
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 20,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ] else if (widget.onTap != null) ...[
                const SizedBox(width: 6),
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: _isHovered
                        ? colorScheme.primary
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _priorityColor(TaskPriority priority, Brightness brightness) {
    switch (priority) {
      case TaskPriority.high:
        return AppColors.danger(brightness);
      case TaskPriority.medium:
        return AppColors.warning(brightness);
      case TaskPriority.low:
        return AppColors.info(brightness);
    }
  }

  String _formatDeadline(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final targetDay = DateTime(date.year, date.month, date.day);
    final timeText = DateFormat('h:mm a').format(date);

    if (targetDay == today) {
      return 'Today, $timeText';
    }
    if (targetDay == today.add(const Duration(days: 1))) {
      return 'Tomorrow, $timeText';
    }
    if (targetDay == today.subtract(const Duration(days: 1))) {
      return 'Yesterday, $timeText';
    }
    return '${DateFormat('EEE, MMM d').format(date)} • $timeText';
  }
}

class _MetaBadge extends StatelessWidget {
  const _MetaBadge({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 160),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: textColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
