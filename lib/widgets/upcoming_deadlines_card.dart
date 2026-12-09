import 'package:flutter/material.dart';

import '../models/task_model.dart';
import 'empty_state_card.dart';
import 'section_header.dart';
import 'task_card.dart';

/// Displays the Dashboard's Upcoming Deadlines section backed by live tasks.
class UpcomingDeadlinesSection extends StatelessWidget {
  const UpcomingDeadlinesSection({
    super.key,
    required this.deadlines,
    required this.totalTasks,
    required this.onViewAllTasks,
    required this.onAddTask,
    required this.onToggleTask,
    required this.onEditTask,
  });

  final List<Task> deadlines;
  final int totalTasks;
  final VoidCallback onViewAllTasks;
  final VoidCallback onAddTask;
  final ValueChanged<Task> onToggleTask;
  final ValueChanged<Task> onEditTask;

  @override
  Widget build(BuildContext context) {
    final visibleDeadlines = deadlines.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Upcoming Deadlines',
          subtitle: 'Pending tasks sorted by nearest deadline',
          actionLabel: 'View all',
          onActionPressed: onViewAllTasks,
        ),
        const SizedBox(height: 12),
        if (visibleDeadlines.isEmpty)
          EmptyStateCard(
            icon: totalTasks == 0
                ? Icons.assignment_add
                : Icons.event_available_rounded,
            title: totalTasks == 0 ? 'No tasks yet' : 'All caught up!',
            message: totalTasks == 0
                ? 'Add your first assignment or study task to track deadlines here.'
                : 'Every task has been completed. Great work staying on schedule!',
            actionLabel: 'Add Task',
            onActionPressed: onAddTask,
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: visibleDeadlines.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final task = visibleDeadlines[index];
              return TaskCard(
                task: task,
                onTap: () => onEditTask(task),
                onToggleStatus: () => onToggleTask(task),
              );
            },
          ),
      ],
    );
  }
}
