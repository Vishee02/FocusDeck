import 'package:flutter/material.dart';

/// Displays quick action shortcuts on the Dashboard with crisp button contrast.
///
/// Uses [LayoutBuilder] so buttons automatically arrange into two balanced
/// columns on standard screens and stack cleanly on ultra-narrow viewports.
class QuickActionsCard extends StatelessWidget {
  const QuickActionsCard({
    super.key,
    required this.onAddTask,
    required this.onStartFocus,
    required this.onViewTasks,
    required this.onToggleTheme,
    required this.isDarkMode,
    this.compact = false,
  });

  final VoidCallback onAddTask;
  final VoidCallback onStartFocus;
  final VoidCallback onViewTasks;
  final VoidCallback onToggleTheme;
  final bool isDarkMode;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final actions = [
      _QuickActionData(
        label: 'Add Task',
        icon: Icons.add_task_rounded,
        onTap: onAddTask,
        isPrimary: true,
      ),
      _QuickActionData(
        label: 'Start Focus',
        icon: Icons.timer_outlined,
        onTap: onStartFocus,
      ),
      _QuickActionData(
        label: 'All Tasks',
        icon: Icons.checklist_rounded,
        onTap: onViewTasks,
      ),
      _QuickActionData(
        label: isDarkMode ? 'Light Mode' : 'Dark Mode',
        icon: isDarkMode
            ? Icons.light_mode_outlined
            : Icons.dark_mode_outlined,
        onTap: onToggleTheme,
      ),
    ];

    return Card(
      child: Padding(
        padding: EdgeInsets.all(compact ? 16 : 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Actions',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Jump straight to your study tools',
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: compact ? 12 : 16),
            LayoutBuilder(
              builder: (context, constraints) {
                const spacing = 10.0;
                final columns = constraints.maxWidth >= 260 ? 2 : 1;
                final itemWidth =
                    ((constraints.maxWidth - spacing * (columns - 1)) / columns)
                        .floorToDouble();

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: actions
                      .map(
                        (action) => SizedBox(
                          width: itemWidth,
                          child: _QuickActionButton(
                            data: action,
                            compact: compact,
                          ),
                        ),
                      )
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionData {
  const _QuickActionData({
    required this.label,
    required this.icon,
    required this.onTap,
    this.isPrimary = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool isPrimary;
}

class _QuickActionButton extends StatefulWidget {
  const _QuickActionButton({required this.data, required this.compact});

  final _QuickActionData data;
  final bool compact;

  @override
  State<_QuickActionButton> createState() => _QuickActionButtonState();
}

class _QuickActionButtonState extends State<_QuickActionButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isPrimary = widget.data.isPrimary;

    final backgroundColor = isPrimary
        ? (_isHovered
              ? colorScheme.primary.withValues(alpha: 0.9)
              : colorScheme.primary)
        : (_isHovered
              ? colorScheme.surfaceContainerHighest
              : colorScheme.surfaceContainerHigh);
    final foregroundColor = isPrimary
        ? colorScheme.onPrimary
        : colorScheme.onSurface;
    final borderColor = isPrimary
        ? colorScheme.primary
        : (_isHovered
              ? colorScheme.primary.withValues(alpha: 0.45)
              : colorScheme.outlineVariant);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.data.onTap,
          onHover: (hovered) {
            if (_isHovered != hovered) {
              setState(() => _isHovered = hovered);
            }
          },
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 12,
              vertical: widget.compact ? 11 : 13,
            ),
            child: Row(
              children: [
                Icon(widget.data.icon, size: 19, color: foregroundColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.data.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: foregroundColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
