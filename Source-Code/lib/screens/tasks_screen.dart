import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import 'shared_caregiving_screen.dart';

enum _TaskPriority { low, medium, high }

enum _TaskStatus { pending, inProgress, completed }

class _CareTask {
  const _CareTask({
    required this.title,
    required this.description,
    required this.date,
    required this.priority,
    required this.status,
  });

  final String title;
  final String description;
  final DateTime date;
  final _TaskPriority priority;
  final _TaskStatus status;

  _CareTask copyWith({_TaskStatus? status}) {
    return _CareTask(
      title: title,
      description: description,
      date: date,
      priority: priority,
      status: status ?? this.status,
    );
  }
}

/// Caregiving task management screen with Pending, In Progress, and Completed
/// status tracking and filter chips.
class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  _TaskStatus? _selectedFilter;

  final List<_CareTask> _tasks = [
    _CareTask(
      title: 'Morning medication',
      description: 'Give prescribed tablets with breakfast and a glass of water.',
      date: DateTime(2026, 12, 31),
      priority: _TaskPriority.high,
      status: _TaskStatus.completed,
    ),
    _CareTask(
      title: 'Afternoon walk & mobility',
      description: 'Gentle 20-minute walk around the garden path.',
      date: DateTime(2026, 12, 31),
      priority: _TaskPriority.medium,
      status: _TaskStatus.inProgress,
    ),
    _CareTask(
      title: 'Refill weekly pill organizer',
      description: 'Check pharmacy stock for next week before Friday.',
      date: DateTime(2027, 1, 2),
      priority: _TaskPriority.low,
      status: _TaskStatus.pending,
    ),
  ];

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  String _statusLabel(_TaskStatus status) => switch (status) {
        _TaskStatus.pending => 'Pending',
        _TaskStatus.inProgress => 'In Progress',
        _TaskStatus.completed => 'Completed',
      };

  void _updateStatus(_CareTask task, _TaskStatus newStatus) {
    final index = _tasks.indexOf(task);
    if (index == -1) return;
    setState(() {
      _tasks[index] = task.copyWith(status: newStatus);
    });
  }

  Future<void> _openAddTaskSheet() async {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final dateController = TextEditingController();
    DateTime? selectedDate;
    var selectedPriority = _TaskPriority.medium;
    var selectedStatus = _TaskStatus.pending;

    final newTask = await showModalBottomSheet<_CareTask>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                MediaQuery.of(context).viewInsets.bottom + AppSpacing.lg,
              ),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Add Care Task',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: titleController,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: 'Title',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) =>
                            (value == null || value.trim().isEmpty)
                                ? 'Please enter a task title.'
                                : null,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextFormField(
                        controller: descController,
                        maxLines: 2,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      TextFormField(
                        controller: dateController,
                        readOnly: true,
                        decoration: const InputDecoration(
                          labelText: 'Date',
                          hintText: 'Select a date',
                          prefixIcon: Icon(Icons.calendar_today_outlined),
                          border: OutlineInputBorder(),
                        ),
                        onTap: () async {
                          final now = DateTime.now();
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate ?? now,
                            firstDate: DateTime(now.year - 1),
                            lastDate: DateTime(now.year + 2),
                          );
                          if (picked == null) return;
                          setModalState(() {
                            selectedDate = picked;
                            dateController.text = _formatDate(picked);
                          });
                        },
                        validator: (_) => selectedDate == null
                            ? 'Please select a date.'
                            : null,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      DropdownButtonFormField<_TaskPriority>(
                        initialValue: selectedPriority,
                        decoration: const InputDecoration(
                          labelText: 'Priority',
                          prefixIcon: Icon(Icons.flag_outlined),
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: _TaskPriority.low,
                            child: Text('Low'),
                          ),
                          DropdownMenuItem(
                            value: _TaskPriority.medium,
                            child: Text('Medium'),
                          ),
                          DropdownMenuItem(
                            value: _TaskPriority.high,
                            child: Text('High'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setModalState(() => selectedPriority = value);
                          }
                        },
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      DropdownButtonFormField<_TaskStatus>(
                        initialValue: selectedStatus,
                        decoration: const InputDecoration(
                          labelText: 'Status',
                          prefixIcon: Icon(Icons.track_changes_outlined),
                          border: OutlineInputBorder(),
                        ),
                        items: [
                          for (final status in _TaskStatus.values)
                            DropdownMenuItem(
                              value: status,
                              child: Text(_statusLabel(status)),
                            ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setModalState(() => selectedStatus = value);
                          }
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            if (!(formKey.currentState?.validate() ?? false)) {
                              return;
                            }
                            Navigator.of(context).pop(
                              _CareTask(
                                title: titleController.text.trim(),
                                description: descController.text.trim(),
                                date: selectedDate!,
                                priority: selectedPriority,
                                status: selectedStatus,
                              ),
                            );
                          },
                          icon: const Icon(Icons.check),
                          label: const Text('Save Task'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );

    titleController.dispose();
    descController.dispose();
    dateController.dispose();

    if (newTask == null || !mounted) return;
    setState(() => _tasks.insert(0, newTask));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Task added.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final pendingCount =
        _tasks.where((t) => t.status == _TaskStatus.pending).length;
    final inProgressCount =
        _tasks.where((t) => t.status == _TaskStatus.inProgress).length;
    final completedCount =
        _tasks.where((t) => t.status == _TaskStatus.completed).length;

    final filteredTasks = _selectedFilter == null
        ? _tasks
        : _tasks.where((t) => t.status == _selectedFilter).toList();

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddTaskSheet,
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
                          '$completedCount of ${_tasks.length} tasks completed',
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
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                children: [
                  FilterChip(
                    label: Text('All (${_tasks.length})'),
                    selected: _selectedFilter == null,
                    onSelected: (_) => setState(() => _selectedFilter = null),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  FilterChip(
                    label: Text('Pending ($pendingCount)'),
                    selected: _selectedFilter == _TaskStatus.pending,
                    onSelected: (_) =>
                        setState(() => _selectedFilter = _TaskStatus.pending),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  FilterChip(
                    label: Text('In Progress ($inProgressCount)'),
                    selected: _selectedFilter == _TaskStatus.inProgress,
                    onSelected: (_) => setState(
                        () => _selectedFilter = _TaskStatus.inProgress),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  FilterChip(
                    label: Text('Completed ($completedCount)'),
                    selected: _selectedFilter == _TaskStatus.completed,
                    onSelected: (_) =>
                        setState(() => _selectedFilter = _TaskStatus.completed),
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
                        child: Text(
                          _selectedFilter == null
                              ? 'No caregiving tasks yet. Tap Add Task to create one.'
                              : 'No ${_statusLabel(_selectedFilter!).toLowerCase()} tasks.',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.xs,
                        AppSpacing.md,
                        88,
                      ),
                      itemCount: filteredTasks.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (context, index) {
                        final task = filteredTasks[index];
                        final isDone = task.status == _TaskStatus.completed;

                        final (priorityLabel, priorityBg, priorityFg) =
                            switch (task.priority) {
                          _TaskPriority.high => (
                              'High',
                              colorScheme.errorContainer,
                              colorScheme.onErrorContainer,
                            ),
                          _TaskPriority.medium => (
                              'Medium',
                              colorScheme.primaryContainer,
                              colorScheme.onPrimaryContainer,
                            ),
                          _TaskPriority.low => (
                              'Low',
                              colorScheme.secondaryContainer,
                              colorScheme.onSecondaryContainer,
                            ),
                        };

                        final statusIcon = switch (task.status) {
                          _TaskStatus.pending => Icons.schedule_outlined,
                          _TaskStatus.inProgress => Icons.timelapse_outlined,
                          _TaskStatus.completed => Icons.check_circle_outline,
                        };

                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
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
                                        style:
                                            theme.textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          decoration: isDone
                                              ? TextDecoration.lineThrough
                                              : null,
                                          color: isDone
                                              ? colorScheme.onSurfaceVariant
                                              : null,
                                        ),
                                      ),
                                    ),
                                    PopupMenuButton<_TaskStatus>(
                                      tooltip: 'Change status',
                                      initialValue: task.status,
                                      onSelected: (status) =>
                                          _updateStatus(task, status),
                                      itemBuilder: (_) => [
                                        for (final status in _TaskStatus.values)
                                          PopupMenuItem(
                                            value: status,
                                            child: Text(_statusLabel(status)),
                                          ),
                                      ],
                                      child: Chip(
                                        visualDensity: VisualDensity.compact,
                                        label: Text(_statusLabel(task.status)),
                                      ),
                                    ),
                                  ],
                                ),
                                if (task.description.isNotEmpty) ...[
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    task.description,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: AppSpacing.sm),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_today_outlined,
                                      size: 14,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                    Text(
                                      _formatDate(task.date),
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.sm,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: priorityBg,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        priorityLabel,
                                        style:
                                            theme.textTheme.labelSmall?.copyWith(
                                          color: priorityFg,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
