/// Priority of a caregiving task.
enum TaskPriority { low, medium, high }

/// Workflow state of a caregiving task.
enum TaskStatus {
  pending,
  inProgress,
  completed;

  /// Human friendly status label shown in lists, forms and messages.
  String get label => switch (this) {
        TaskStatus.pending => 'Pending',
        TaskStatus.inProgress => 'In Progress',
        TaskStatus.completed => 'Completed',
      };
}

/// A family caregiver who can be assigned caregiving responsibilities.
class FamilyMember {
  const FamilyMember({
    required this.id,
    required this.name,
    required this.role,
    this.isSelf = false,
  });

  final String id;

  /// Stored display name. For the current user ([isSelf]) the profile display
  /// name is shown instead so renames are reflected everywhere.
  final String name;
  final String role;
  final bool isSelf;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role,
        'isSelf': isSelf,
      };

  static FamilyMember? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final role = json['role'];
    if (id is! String || name is! String || role is! String) return null;
    return FamilyMember(
      id: id,
      name: name,
      role: role,
      isSelf: json['isSelf'] == true,
    );
  }
}

/// Default caregiving circle used on first launch.
const List<FamilyMember> defaultFamilyMembers = [
  FamilyMember(id: 'me', name: 'You', role: 'Primary caregiver', isSelf: true),
  FamilyMember(id: 'jordan', name: 'Jordan', role: 'Partner'),
  FamilyMember(id: 'maya', name: 'Maya', role: 'Sibling'),
  FamilyMember(id: 'sam', name: 'Sam', role: 'Family friend'),
];

/// A caregiving responsibility that can be shared with family caregivers.
class CareTask {
  const CareTask({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.priority,
    required this.status,
    this.assigneeId,
  });

  final String id;
  final String title;
  final String description;

  /// Calendar day the task is planned for (time component is ignored).
  final DateTime date;
  final TaskPriority priority;
  final TaskStatus status;

  /// [FamilyMember.id] of the caregiver responsible, or `null` if unassigned.
  final String? assigneeId;

  bool get isCompleted => status == TaskStatus.completed;
  bool get isActive => status != TaskStatus.completed;

  String get priorityLabel => switch (priority) {
        TaskPriority.low => 'Low',
        TaskPriority.medium => 'Medium',
        TaskPriority.high => 'High',
      };

  String get statusLabel => switch (status) {
        TaskStatus.pending => 'Pending',
        TaskStatus.inProgress => 'In Progress',
        TaskStatus.completed => 'Completed',
      };

  CareTask copyWith({
    String? title,
    String? description,
    DateTime? date,
    TaskPriority? priority,
    TaskStatus? status,
    String? assigneeId,
    bool clearAssignee = false,
  }) {
    return CareTask(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      assigneeId: clearAssignee ? null : (assigneeId ?? this.assigneeId),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'date': DateTime(date.year, date.month, date.day).toIso8601String(),
        'priority': priority.name,
        'status': status.name,
        'assigneeId': assigneeId,
      };

  static CareTask? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    final description = json['description'];
    final date = DateTime.tryParse(json['date'] as String? ?? '');
    if (id is! String || title is! String || description is! String || date == null) {
      return null;
    }

    final priorityName = json['priority'] as String?;
    final statusName = json['status'] as String?;
    final priority = TaskPriority.values.firstWhere(
      (value) => value.name == priorityName,
      orElse: () => TaskPriority.medium,
    );
    final status = TaskStatus.values.firstWhere(
      (value) => value.name == statusName,
      orElse: () => TaskStatus.pending,
    );

    return CareTask(
      id: id,
      title: title,
      description: description,
      date: DateTime(date.year, date.month, date.day),
      priority: priority,
      status: status,
      assigneeId: json['assigneeId'] as String?,
    );
  }
}

/// Draft values returned by the add/edit task form.
class TaskDraft {
  const TaskDraft({
    required this.title,
    required this.description,
    required this.date,
    required this.priority,
    required this.status,
    required this.assigneeId,
  });

  final String title;
  final String description;
  final DateTime date;
  final TaskPriority priority;
  final TaskStatus status;
  final String? assigneeId;
}
