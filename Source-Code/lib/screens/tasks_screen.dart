import 'package:material_ui/material_ui.dart';

import '../models/care_task.dart';
import '../providers/app_settings.dart';
import '../providers/task_store.dart';
import '../theme/app_spacing.dart';
import '../utils/formatters.dart';
import 'shared_caregiving_screen.dart';

enum _TaskMenuAction { edit, delete }

/// Caregiving task management screen with task creation, family caregiver
/// assignment, Pending / In Progress / Completed status tracking and filters.
class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  TaskStatus? _selectedFilter;

  Future<void> _openTaskForm({CareTask? task}) async {
    final draft = await showModalBottomSheet<TaskDraft>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _TaskFormSheet(task: task),
    );
    if (draft == null || !mounted) return;

    if (task == null) {
      taskStore.addTask(draft);
      _showMessage('Task added.');
    } else {
      taskStore.updateTask(task.id, draft);
      _showMessage('Task updated.');
    }
  }

  Future<void> _deleteTask(CareTask task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete task?'),
        content: Text(
          'Remove "${task.title}" from your shared caregiving plan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    taskStore.deleteTask(task.id);
    _showMessage('Task deleted.');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([taskStore, appSettings]),
      builder: (context, _) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final displayName = appSettings.displayName;

        final pendingCount = taskStore.countForStatus(TaskStatus.pending);
        final inProgressCount = taskStore.countForStatus(TaskStatus.inProgress);
        final completedCount = taskStore.countForStatus(TaskStatus.completed);
        final totalCount = taskStore.tasks.length;
        final filteredTasks = taskStore.tasksForStatus(_selectedFilter);

        return Scaffold(
          floatingActionButton: FloatingActionButton.extended(
            // Unique tag: Tasks and Respite live together in an IndexedStack.
            heroTag: 'tasks_add_task_fab',
            onPressed: () => _openTaskForm(),
            icon: const Icon(Icons.add),
            label: const Text('Add Task'),
          ),
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.sm,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Tasks',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              totalCount == 0
                                  ? 'Add a caregiving task and share it with family.'
                                  : '$completedCount of $totalCount tasks completed',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton.filledTonal(
                        tooltip: 'Shared Caregiving Overview',
                        icon: const Icon(Icons.group_outlined),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const SharedCaregivingScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                if (totalCount > 0) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: totalCount == 0
                            ? 0
                            : completedCount / totalCount,
                        minHeight: 8,
                        semanticsLabel: 'Task completion progress',
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      FilterChip(
                        label: Text('All ($totalCount)'),
                        selected: _selectedFilter == null,
                        onSelected: (_) =>
                            setState(() => _selectedFilter = null),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      FilterChip(
                        label: Text('Pending ($pendingCount)'),
                        selected: _selectedFilter == TaskStatus.pending,
                        onSelected: (_) => setState(
                          () => _selectedFilter = TaskStatus.pending,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      FilterChip(
                        label: Text('In Progress ($inProgressCount)'),
                        selected: _selectedFilter == TaskStatus.inProgress,
                        onSelected: (_) => setState(
                          () => _selectedFilter = TaskStatus.inProgress,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      FilterChip(
                        label: Text('Completed ($completedCount)'),
                        selected: _selectedFilter == TaskStatus.completed,
                        onSelected: (_) => setState(
                          () => _selectedFilter = TaskStatus.completed,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Expanded(
                  child: filteredTasks.isEmpty
                      ? Center(
                          child: Padding(
                            padding: AppSpacing.screenPadding,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.task_alt_outlined,
                                  size: 48,
                                  color: colorScheme.primary,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  _selectedFilter == null
                                      ? 'No caregiving tasks yet.\nTap Add Task to create one.'
                                      : 'No ${_selectedFilter!.label.toLowerCase()} tasks right now.',
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.md,
                            AppSpacing.xs,
                            AppSpacing.md,
                            96,
                          ),
                          itemCount: filteredTasks.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpacing.sm),
                          itemBuilder: (context, index) {
                            final task = filteredTasks[index];
                            return _TaskCard(
                              task: task,
                              assigneeLabel: taskStore.memberLabel(
                                task.assigneeId,
                                selfName: displayName,
                              ),
                              onStatusChanged: (status) {
                                taskStore.setStatus(task.id, status);
                                _showMessage(
                                  '"${task.title}" moved to ${status.label}.',
                                );
                              },
                              onEdit: () => _openTaskForm(task: task),
                              onDelete: () => _deleteTask(task),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({
    required this.task,
    required this.assigneeLabel,
    required this.onStatusChanged,
    required this.onEdit,
    required this.onDelete,
  });

  final CareTask task;
  final String assigneeLabel;
  final ValueChanged<TaskStatus> onStatusChanged;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDone = task.status == TaskStatus.completed;

    final statusIcon = switch (task.status) {
      TaskStatus.pending => Icons.schedule_outlined,
      TaskStatus.inProgress => Icons.timelapse_outlined,
      TaskStatus.completed => Icons.check_circle_outline,
    };

    final (priorityBg, priorityFg) = switch (task.priority) {
      TaskPriority.high => (
          colorScheme.errorContainer,
          colorScheme.onErrorContainer,
        ),
      TaskPriority.medium => (
          colorScheme.primaryContainer,
          colorScheme.onPrimaryContainer,
        ),
      TaskPriority.low => (
          colorScheme.secondaryContainer,
          colorScheme.onSecondaryContainer,
        ),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.xs,
          AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  statusIcon,
                  size: 20,
                  color: isDone
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    task.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      decoration: isDone ? TextDecoration.lineThrough : null,
                      color: isDone ? colorScheme.onSurfaceVariant : null,
                    ),
                  ),
                ),
                PopupMenuButton<_TaskMenuAction>(
                  tooltip: 'Task options',
                  icon: const Icon(Icons.more_vert, size: 20),
                  onSelected: (action) {
                    switch (action) {
                      case _TaskMenuAction.edit:
                        onEdit();
                      case _TaskMenuAction.delete:
                        onDelete();
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: _TaskMenuAction.edit,
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 18),
                          SizedBox(width: AppSpacing.sm),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: _TaskMenuAction.delete,
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, size: 18),
                          SizedBox(width: AppSpacing.sm),
                          Text('Delete'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            if (task.description.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.only(
                  left: 28,
                  right: AppSpacing.sm,
                ),
                child: Text(
                  task.description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _MetaChip(
                    icon: Icons.calendar_today_outlined,
                    label: formatDate(task.date),
                  ),
                  _Pill(
                    label: '${task.priorityLabel} priority',
                    background: priorityBg,
                    foreground: priorityFg,
                  ),
                  _MetaChip(
                    icon: Icons.person_outline,
                    label: 'Assigned to $assigneeLabel',
                  ),
                  PopupMenuButton<TaskStatus>(
                    tooltip: 'Change status',
                    initialValue: task.status,
                    onSelected: onStatusChanged,
                    itemBuilder: (_) => [
                      for (final status in TaskStatus.values)
                        PopupMenuItem(
                          value: status,
                          child: Text(status.label),
                        ),
                    ],
                    child: _Pill(
                      label: task.statusLabel,
                      background: colorScheme.surfaceContainerHighest,
                      foreground: colorScheme.onSurfaceVariant,
                      trailingIcon: Icons.arrow_drop_down,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: AppSpacing.xs),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.background,
    required this.foreground,
    this.trailingIcon,
  });

  final String label;
  final Color background;
  final Color foreground;
  final IconData? trailingIcon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (trailingIcon != null)
            Icon(trailingIcon, size: 16, color: foreground),
        ],
      ),
    );
  }
}

/// Bottom sheet form used for both creating and editing a task.
class _TaskFormSheet extends StatefulWidget {
  const _TaskFormSheet({this.task});

  final CareTask? task;

  @override
  State<_TaskFormSheet> createState() => _TaskFormSheetState();
}

class _TaskFormSheetState extends State<_TaskFormSheet> {
  static const int _maxTitleLength = 80;
  static const int _maxDescriptionLength = 200;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  final _dateController = TextEditingController();

  DateTime? _selectedDate;
  late TaskPriority _selectedPriority;
  late TaskStatus _selectedStatus;
  String? _selectedAssigneeId;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    _titleController = TextEditingController(text: task?.title ?? '');
    _descriptionController =
        TextEditingController(text: task?.description ?? '');
    _selectedDate = task?.date;
    if (task != null) {
      _dateController.text = formatDate(task.date);
    }
    _selectedPriority = task?.priority ?? TaskPriority.medium;
    _selectedStatus = task?.status ?? TaskStatus.pending;
    final members = taskStore.members;
    final initialAssignee = task?.assigneeId;
    _selectedAssigneeId = initialAssignee != null &&
            members.any((member) => member.id == initialAssignee)
        ? initialAssignee
        : (members.isEmpty ? null : members.first.id);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = dateOnly(now);
    final initialDate = _selectedDate ?? today;
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2, 12, 31),
      helpText: 'Select task date',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedDate = dateOnly(picked);
      _dateController.text = formatDate(picked);
    });
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      TaskDraft(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        date: _selectedDate!,
        priority: _selectedPriority,
        status: _selectedStatus,
        assigneeId: _selectedAssigneeId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final members = taskStore.members;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.md,
          0,
          AppSpacing.md,
          MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
        ),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isEditing ? 'Edit Care Task' : 'Add Care Task',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  key: const Key('task-title-field'),
                  controller: _titleController,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: _maxTitleLength,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final text = value?.trim() ?? '';
                    if (text.isEmpty) return 'Please enter a task title.';
                    if (text.length > _maxTitleLength) {
                      return 'Title must be $_maxTitleLength characters or fewer.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.xs),
                TextFormField(
                  key: const Key('task-description-field'),
                  controller: _descriptionController,
                  maxLines: 2,
                  maxLength: _maxDescriptionLength,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'What needs to be done?',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                TextFormField(
                  key: const Key('task-date-field'),
                  controller: _dateController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Date',
                    hintText: 'Select a date',
                    prefixIcon: Icon(Icons.calendar_today_outlined),
                    border: OutlineInputBorder(),
                  ),
                  onTap: _pickDate,
                  validator: (_) => _selectedDate == null
                      ? 'Please select a date.'
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Assign to a family caregiver',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                DropdownButtonFormField<String>(
                  key: const Key('task-assignee-field'),
                  initialValue: _selectedAssigneeId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Responsible caregiver',
                    prefixIcon: Icon(Icons.group_outlined),
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final member in members)
                      DropdownMenuItem(
                        value: member.id,
                        child: Text(
                          member.isSelf
                              ? '${appSettings.displayName} (you) · ${member.role}'
                              : '${member.name} · ${member.role}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (value) =>
                      setState(() => _selectedAssigneeId = value),
                  validator: (value) =>
                      value == null ? 'Please choose who is responsible.' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<TaskPriority>(
                        key: const Key('task-priority-field'),
                        initialValue: _selectedPriority,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Priority',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: TaskPriority.low,
                            child: Text('Low'),
                          ),
                          DropdownMenuItem(
                            value: TaskPriority.medium,
                            child: Text('Medium'),
                          ),
                          DropdownMenuItem(
                            value: TaskPriority.high,
                            child: Text('High'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _selectedPriority = value);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: DropdownButtonFormField<TaskStatus>(
                        key: const Key('task-status-field'),
                        initialValue: _selectedStatus,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Status',
                          border: OutlineInputBorder(),
                        ),
                        items: [
                          for (final status in TaskStatus.values)
                            DropdownMenuItem(
                              value: status,
                              child: Text(status.label),
                            ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _selectedStatus = value);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.check),
                    label: Text(
                      _isEditing ? 'Save Changes' : 'Save Task',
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
