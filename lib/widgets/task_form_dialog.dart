import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/task_model.dart';
import '../providers/task_provider.dart';
import '../theme/app_colors.dart';

/// Shows a responsive create/edit task form across Android, Windows, and Web.
///
/// Uses a centered [Dialog] on tablet/desktop screens (`>= 600px`) and a
/// keyboard-aware modal bottom sheet on mobile viewports (`< 600px`).
Future<void> showTaskFormModal(
  BuildContext context, {
  Task? existingTask,
}) async {
  final isWide = MediaQuery.sizeOf(context).width >= 600;

  if (isWide) {
    await showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.all(24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: _TaskFormBody(existingTask: existingTask),
          ),
        ),
      ),
    );
    return;
  }

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      final bottomInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
      final outlineColor = Theme.of(sheetContext).colorScheme.outlineVariant;
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: outlineColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            _TaskFormBody(existingTask: existingTask),
          ],
        ),
      );
    },
  );
}

class _TaskFormBody extends StatefulWidget {
  const _TaskFormBody({this.existingTask});

  final Task? existingTask;

  @override
  State<_TaskFormBody> createState() => _TaskFormBodyState();
}

class _TaskFormBodyState extends State<_TaskFormBody> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _subjectController;
  late final TextEditingController _descriptionController;

  late TaskPriority _priority;
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  bool _isSaving = false;

  bool get _isEditing => widget.existingTask != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingTask;
    final defaultDeadline = DateTime.now().add(const Duration(hours: 2));

    _titleController = TextEditingController(text: existing?.title ?? '');
    _subjectController = TextEditingController(text: existing?.subject ?? '');
    _descriptionController = TextEditingController(
      text: existing?.description ?? '',
    );
    _priority = existing?.priority ?? TaskPriority.medium;

    final initialDeadline = existing?.deadline ?? defaultDeadline;
    _selectedDate = DateTime(
      initialDeadline.year,
      initialDeadline.month,
      initialDeadline.day,
    );
    _selectedTime = TimeOfDay.fromDateTime(initialDeadline);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _subjectController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final brightness = Theme.of(context).brightness;

    final combinedDeadline = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _isEditing ? 'Edit Task' : 'New Task',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
                tooltip: 'Close',
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _titleController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Task Title *',
              hintText: 'e.g., Data Structures Lab Report',
              prefixIcon: Icon(Icons.title_rounded),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter a task title.';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _subjectController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Subject Name *',
              hintText: 'e.g., CS 201 or Linear Algebra',
              prefixIcon: Icon(Icons.book_outlined),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter a subject name.';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _descriptionController,
            minLines: 2,
            maxLines: 3,
            textInputAction: TextInputAction.newline,
            decoration: const InputDecoration(
              labelText: 'Description (optional)',
              hintText: 'Notes, chapters, or submission instructions...',
              alignLabelWithHint: true,
              prefixIcon: Icon(Icons.notes_rounded),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Priority',
            style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: TaskPriority.values.map((priority) {
              final accent = _priorityColor(priority, brightness);
              return ChoiceChip(
                label: Text(priority.label),
                avatar: Icon(Icons.flag_rounded, size: 16, color: accent),
                showCheckmark: false,
                selected: _priority == priority,
                onSelected: (_) {
                  setState(() => _priority = priority);
                },
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Text(
            'Deadline',
            style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              final dateButton = _PickerTile(
                icon: Icons.calendar_today_outlined,
                label: 'Date',
                value: DateFormat('EEE, MMM d, y').format(_selectedDate),
                onTap: _pickDate,
              );
              final timeButton = _PickerTile(
                icon: Icons.access_time_rounded,
                label: 'Time',
                value: DateFormat('h:mm a').format(combinedDeadline),
                onTap: _pickTime,
              );

              if (constraints.maxWidth >= 340) {
                return Row(
                  children: [
                    Expanded(child: dateButton),
                    const SizedBox(width: 10),
                    Expanded(child: timeButton),
                  ],
                );
              }
              return Column(
                children: [
                  dateButton,
                  const SizedBox(height: 10),
                  timeButton,
                ],
              );
            },
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _isSaving
                      ? null
                      : () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _isSaving ? null : _submitForm,
                  child: Text(_isEditing ? 'Save Changes' : 'Create Task'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pickDate() async {
    final firstDate = DateTime(2020);
    final lastDate = DateTime(2100);
    final clampedInitial = _selectedDate.isBefore(firstDate)
        ? firstDate
        : (_selectedDate.isAfter(lastDate) ? lastDate : _selectedDate);

    final picked = await showDatePicker(
      context: context,
      initialDate: clampedInitial,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (!mounted || picked == null) {
      return;
    }
    setState(() {
      _selectedDate = picked;
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (!mounted || picked == null) {
      return;
    }
    setState(() {
      _selectedTime = picked;
    });
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSaving = true);

    final deadline = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );
    final taskProvider = context.read<TaskProvider>();

    if (_isEditing) {
      final updated = widget.existingTask!.copyWith(
        title: _titleController.text,
        description: _descriptionController.text,
        subject: _subjectController.text,
        priority: _priority,
        deadline: deadline,
      );
      await taskProvider.updateTask(updated);
    } else {
      await taskProvider.addTask(
        title: _titleController.text,
        description: _descriptionController.text,
        subject: _subjectController.text,
        priority: _priority,
        deadline: deadline,
      );
    }

    if (!mounted) {
      return;
    }
    Navigator.of(context).pop();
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
}

class _PickerTile extends StatefulWidget {
  const _PickerTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  State<_PickerTile> createState() => _PickerTileState();
}

class _PickerTileState extends State<_PickerTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: _isHovered
          ? colorScheme.surfaceContainerHigh
          : colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: _isHovered
              ? colorScheme.primary.withValues(alpha: 0.45)
              : colorScheme.outlineVariant,
        ),
      ),
      child: InkWell(
        onTap: widget.onTap,
        onHover: (hovered) {
          if (_isHovered != hovered) {
            setState(() => _isHovered = hovered);
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            children: [
              Icon(widget.icon, size: 18, color: colorScheme.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.label,
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      widget.value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
