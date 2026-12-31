import 'package:material_ui/material_ui.dart';

import '../models/care_task.dart';
import '../services/local_store.dart';
import '../utils/formatters.dart';
import '../utils/id.dart';

/// Offline store for caregiving tasks and the family caregivers they can be
/// assigned to.
class TaskStore with ChangeNotifier {
  static const String _tasksKey = 'tasks.items';
  static const String _membersKey = 'tasks.members';

  LocalStore? _store;
  final List<CareTask> _tasks = [];
  List<FamilyMember> _members = List.of(defaultFamilyMembers);

  List<CareTask> get tasks => List.unmodifiable(_tasks);
  List<FamilyMember> get members => List.unmodifiable(_members);

  /// Loads persisted tasks and caregivers, or seeds sample data on first run.
  void hydrate(LocalStore store) {
    _store = store;
    _tasks.clear();
    if (!store.hasKey(_tasksKey)) {
      _tasks.addAll(_seedTasks(DateTime.now()));
      _persistTasks();
    } else {
      for (final json in store.getJsonList(_tasksKey)) {
        final task = CareTask.fromJson(json);
        if (task != null) _tasks.add(task);
      }
    }

    _members = List.of(defaultFamilyMembers);
    if (store.hasKey(_membersKey)) {
      final parsed = [
        for (final json in store.getJsonList(_membersKey))
          if (FamilyMember.fromJson(json) != null) FamilyMember.fromJson(json)!,
      ];
      if (parsed.isNotEmpty) _members = parsed;
    } else {
      _persistMembers();
    }
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Queries
  // ---------------------------------------------------------------------------

  CareTask? byId(String id) {
    for (final task in _tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  FamilyMember? memberById(String? id) {
    if (id == null) return null;
    for (final member in _members) {
      if (member.id == id) return member;
    }
    return null;
  }

  /// Display label for an assignee, using the profile display name for "me".
  String memberLabel(String? assigneeId, {required String selfName}) {
    final member = memberById(assigneeId);
    if (member == null) return 'Unassigned';
    if (member.isSelf) {
      final trimmed = selfName.trim();
      return trimmed.isEmpty ? 'You' : trimmed;
    }
    return member.name;
  }

  String roleLabel(String? assigneeId) => memberById(assigneeId)?.role ?? '';

  /// Tasks that fall on the given calendar day, active ones first.
  List<CareTask> tasksDueOn(DateTime day) {
    final list = _tasks.where((task) => isSameDay(task.date, day)).toList();
    list.sort((a, b) {
      if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1;
      return b.priority.index.compareTo(a.priority.index);
    });
    return list;
  }

  /// Tasks matching an optional status filter, active first then by date.
  List<CareTask> tasksForStatus(TaskStatus? status) {
    final list = status == null
        ? List<CareTask>.of(_tasks)
        : _tasks.where((task) => task.status == status).toList();
    list.sort((a, b) {
      if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1;
      final byDate = a.date.compareTo(b.date);
      if (byDate != 0) return byDate;
      return b.priority.index.compareTo(a.priority.index);
    });
    return list;
  }

  /// Active tasks (pending or in progress), soonest first.
  List<CareTask> get upcomingTasks {
    final list = _tasks.where((task) => task.isActive).toList();
    list.sort((a, b) {
      final byDate = a.date.compareTo(b.date);
      if (byDate != 0) return byDate;
      return b.priority.index.compareTo(a.priority.index);
    });
    return list;
  }

  /// Completed tasks, most recent first.
  List<CareTask> get completedTasks {
    final list = _tasks.where((task) => task.isCompleted).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  List<CareTask> tasksForMember(String memberId) =>
      _tasks.where((task) => task.assigneeId == memberId).toList();

  int countForStatus(TaskStatus status) =>
      _tasks.where((task) => task.status == status).length;

  int get completedCount => countForStatus(TaskStatus.completed);

  // ---------------------------------------------------------------------------
  // Mutations
  // ---------------------------------------------------------------------------

  CareTask addTask(TaskDraft draft) {
    final task = CareTask(
      id: newId('task_'),
      title: draft.title.trim(),
      description: draft.description.trim(),
      date: dateOnly(draft.date),
      priority: draft.priority,
      status: draft.status,
      assigneeId: draft.assigneeId,
    );
    _tasks.insert(0, task);
    _commit();
    return task;
  }

  void updateTask(String id, TaskDraft draft) {
    final index = _indexOf(id);
    if (index == -1) return;
    _tasks[index] = _tasks[index].copyWith(
      title: draft.title.trim(),
      description: draft.description.trim(),
      date: dateOnly(draft.date),
      priority: draft.priority,
      status: draft.status,
      assigneeId: draft.assigneeId,
      clearAssignee: draft.assigneeId == null,
    );
    _commit();
  }

  void setStatus(String id, TaskStatus status) {
    final index = _indexOf(id);
    if (index == -1) return;
    _tasks[index] = _tasks[index].copyWith(status: status);
    _commit();
  }

  void setAssignee(String id, String? assigneeId) {
    final index = _indexOf(id);
    if (index == -1) return;
    _tasks[index] = _tasks[index].copyWith(
      assigneeId: assigneeId,
      clearAssignee: assigneeId == null,
    );
    _commit();
  }

  void deleteTask(String id) {
    final index = _indexOf(id);
    if (index == -1) return;
    _tasks.removeAt(index);
    _commit();
  }

  /// Removes all tasks (used when clearing local data).
  void clearAll() {
    _tasks.clear();
    _commit();
  }

  int _indexOf(String id) => _tasks.indexWhere((task) => task.id == id);

  void _commit() {
    _persistTasks();
    notifyListeners();
  }

  void _persistTasks() {
    _store?.setJsonList(
      _tasksKey,
      [for (final task in _tasks) task.toJson()],
    );
  }

  void _persistMembers() {
    _store?.setJsonList(
      _membersKey,
      [for (final member in _members) member.toJson()],
    );
  }

  /// Sample caregiving tasks relative to today so the dashboard is meaningful
  /// from the first launch.
  static List<CareTask> _seedTasks(DateTime now) {
    final today = dateOnly(now);
    return [
      CareTask(
        id: 'seed_task_1',
        title: 'Morning medication',
        description:
            'Give prescribed tablets with breakfast and a glass of water.',
        date: today,
        priority: TaskPriority.high,
        status: TaskStatus.completed,
        assigneeId: 'me',
      ),
      CareTask(
        id: 'seed_task_2',
        title: 'Afternoon walk & mobility',
        description: 'Gentle 20-minute walk around the garden path.',
        date: today,
        priority: TaskPriority.medium,
        status: TaskStatus.inProgress,
        assigneeId: 'jordan',
      ),
      CareTask(
        id: 'seed_task_3',
        title: 'Prepare evening medication',
        description: 'Set out the evening tablets and a glass of water.',
        date: today,
        priority: TaskPriority.medium,
        status: TaskStatus.pending,
        assigneeId: 'maya',
      ),
      CareTask(
        id: 'seed_task_4',
        title: 'Refill weekly pill organizer',
        description: 'Check pharmacy stock for next week before Friday.',
        date: today.add(const Duration(days: 1)),
        priority: TaskPriority.low,
        status: TaskStatus.pending,
        assigneeId: 'me',
      ),
      CareTask(
        id: 'seed_task_5',
        title: 'Weekly grocery drop-off',
        description: 'Pick up fresh fruit, vegetables and soft foods.',
        date: today.add(const Duration(days: 2)),
        priority: TaskPriority.medium,
        status: TaskStatus.pending,
        assigneeId: 'sam',
      ),
      CareTask(
        id: 'seed_task_6',
        title: 'Lunch preparation',
        description: 'Prepare a soft lunch and encourage hydration.',
        date: today.subtract(const Duration(days: 1)),
        priority: TaskPriority.low,
        status: TaskStatus.completed,
        assigneeId: 'jordan',
      ),
    ];
  }
}

/// Shared task store instance used across the app.
final TaskStore taskStore = TaskStore();
