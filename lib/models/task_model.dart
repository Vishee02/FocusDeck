/// Priority level assigned to a student task.
enum TaskPriority {
  high,
  medium,
  low;

  /// Human-readable priority label shown in badges, filters, and forms.
  String get label {
    switch (this) {
      case TaskPriority.high:
        return 'High';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.low:
        return 'Low';
    }
  }
}

/// Filter options for viewing tasks in the Task Manager screen.
enum TaskFilter { all, pending, completed }

/// Immutable data model representing a student task with JSON serialization.
class Task {
  const Task({
    required this.id,
    required this.title,
    this.description = '',
    required this.subject,
    required this.priority,
    required this.deadline,
    this.isCompleted = false,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String description;
  final String subject;
  final TaskPriority priority;
  final DateTime deadline;
  final bool isCompleted;
  final DateTime createdAt;

  /// Returns true when the task is still pending and past its deadline.
  bool get isOverdue => !isCompleted && deadline.isBefore(DateTime.now());

  /// Creates a copy of this task with selected fields updated.
  Task copyWith({
    String? id,
    String? title,
    String? description,
    String? subject,
    TaskPriority? priority,
    DateTime? deadline,
    bool? isCompleted,
    DateTime? createdAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      subject: subject ?? this.subject,
      priority: priority ?? this.priority,
      deadline: deadline ?? this.deadline,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Converts this [Task] into a JSON-compatible map for local persistence.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'subject': subject,
      'priority': priority.name,
      'deadline': deadline.toIso8601String(),
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// Reconstructs a [Task] from stored JSON data.
  ///
  /// Throws a [FormatException] if required fields (`id`, `title`, `deadline`)
  /// are missing or invalid so callers can skip corrupted entries safely.
  factory Task.fromJson(Map<String, dynamic> json) {
    final rawId = json['id']?.toString().trim() ?? '';
    final rawTitle = json['title']?.toString().trim() ?? '';
    final parsedDeadline = DateTime.tryParse(
      json['deadline']?.toString() ?? '',
    );

    if (rawId.isEmpty || rawTitle.isEmpty || parsedDeadline == null) {
      throw const FormatException('Invalid task JSON payload.');
    }

    final rawSubject = json['subject']?.toString().trim() ?? '';
    final rawPriority = json['priority']?.toString() ?? '';
    final parsedPriority = TaskPriority.values.firstWhere(
      (item) => item.name == rawPriority,
      orElse: () => TaskPriority.medium,
    );
    final parsedCreatedAt =
        DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
        DateTime.now();

    return Task(
      id: rawId,
      title: rawTitle,
      description: json['description']?.toString() ?? '',
      subject: rawSubject.isEmpty ? 'General' : rawSubject,
      priority: parsedPriority,
      deadline: parsedDeadline,
      isCompleted: json['isCompleted'] is bool
          ? json['isCompleted'] as bool
          : false,
      createdAt: parsedCreatedAt,
    );
  }
}
