import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/task_model.dart';
import '../providers/task_provider.dart';
import '../widgets/delete_task_dialog.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/task_card.dart';
import '../widgets/task_form_dialog.dart';

/// Interactive Task Manager screen supporting creating, editing, completing,
/// deleting, and filtering tasks backed by [TaskProvider].
class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  TaskFilter _selectedFilter = TaskFilter.all;

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final totalCount = taskProvider.totalTasks;
    final pendingCount = taskProvider.pendingTasks;
    final completedCount = taskProvider.completedTasks;
    final overdueCount = taskProvider.overdueTasks;
    final filteredTasks = taskProvider.filteredTasks(_selectedFilter);

    final String summaryLine = overdueCount > 0
        ? '$pendingCount pending • $completedCount completed • $overdueCount overdue'
        : '$pendingCount pending • $completedCount completed';

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 820;
        final horizontalPadding = constraints.maxWidth >= 1100
            ? 28.0
            : (isWide ? 24.0 : 16.0);

        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: 20,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Task Manager',
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              summaryLine,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                        FilledButton.icon(
                          onPressed: () => showTaskFormModal(context),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('New Task'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: Text('All ($totalCount)'),
                        selected: _selectedFilter == TaskFilter.all,
                        onSelected: (_) {
                          setState(() => _selectedFilter = TaskFilter.all);
                        },
                      ),
                      ChoiceChip(
                        label: Text('Pending ($pendingCount)'),
                        selected: _selectedFilter == TaskFilter.pending,
                        onSelected: (_) {
                          setState(() => _selectedFilter = TaskFilter.pending);
                        },
                      ),
                      ChoiceChip(
                        label: Text('Completed ($completedCount)'),
                        selected: _selectedFilter == TaskFilter.completed,
                        onSelected: (_) {
                          setState(
                            () => _selectedFilter = TaskFilter.completed,
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (filteredTasks.isEmpty)
                    _buildEmptyState(context, totalCount)
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredTasks.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final task = filteredTasks[index];
                        return TaskCard(
                          task: task,
                          onTap: () =>
                              showTaskFormModal(context, existingTask: task),
                          onToggleStatus: () =>
                              taskProvider.toggleTaskStatus(task.id),
                          onDelete: () => _confirmAndDelete(taskProvider, task),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context, int totalCount) {
    switch (_selectedFilter) {
      case TaskFilter.all:
        return EmptyStateCard(
          icon: Icons.assignment_add,
          title: 'No tasks yet',
          message:
              'Create your first assignment, lab, or study task to get started.',
          actionLabel: 'Add Task',
          onActionPressed: () => showTaskFormModal(context),
        );
      case TaskFilter.pending:
        return EmptyStateCard(
          icon: Icons.task_alt_rounded,
          title: 'No pending tasks',
          message: totalCount == 0
              ? 'You haven\'t created any tasks yet.'
              : 'All tasks are completed! Add another task whenever you\'re ready.',
          actionLabel: 'Add Task',
          onActionPressed: () => showTaskFormModal(context),
        );
      case TaskFilter.completed:
        if (totalCount > 0) {
          return EmptyStateCard(
            icon: Icons.check_circle_outline_rounded,
            title: 'No completed tasks yet',
            message:
                'Tap the circle icon next to a pending task to mark it as completed.',
            actionLabel: 'View Pending Tasks',
            actionIcon: Icons.checklist_rounded,
            onActionPressed: () {
              setState(() => _selectedFilter = TaskFilter.pending);
            },
          );
        }
        return EmptyStateCard(
          icon: Icons.check_circle_outline_rounded,
          title: 'No completed tasks yet',
          message:
              'Create your first task and check it off once finished to build your completed history.',
          actionLabel: 'Add Task',
          onActionPressed: () => showTaskFormModal(context),
        );
    }
  }

  Future<void> _confirmAndDelete(TaskProvider taskProvider, Task task) async {
    final confirmed = await showDeleteTaskDialog(context, task);
    if (!confirmed || !mounted) {
      return;
    }

    await taskProvider.deleteTask(task.id);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted "${task.title}"'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}
