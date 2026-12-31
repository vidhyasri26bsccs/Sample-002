import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

enum _TaskPriority { low, medium, high }

class _CareTask {
  const _CareTask({
    required this.title,
    required this.description,
    required this.date,
    required this.priority,
    required this.isCompleted,
  });

  final String title;
  final String description;
  final DateTime date;
  final _TaskPriority priority;
  final bool isCompleted;

  _CareTask copyWith({bool? isCompleted}) {
    return _CareTask(
      title: title,
      description: description,
      date: date,
      priority: priority,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

/// Caregiving task management screen where users can view, toggle, and add
/// tasks with title, description, date, priority, and completion status.
class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final List<_CareTask> _tasks = [
    _CareTask(
      title: 'Morning medication',
      description: 'Give prescribed tablets with breakfast and a glass of water.',
      date: DateTime(2026, 12, 31),
      priority: _TaskPriority.high,
      isCompleted: true,
    ),
    _CareTask(
      title: 'Afternoon walk & mobility',
      description: 'Gentle 20-minute walk around the garden path.',
      date: DateTime(2026, 12, 31),
      priority: _TaskPriority.medium,
      isCompleted: false,
    ),
    _CareTask(
      title: 'Refill weekly pill organizer',
      description: 'Check pharmacy stock for next week before Friday.',
      date: DateTime(2027, 1, 2),
      priority: _TaskPriority.low,
      isCompleted: false,
    ),
  ];

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  void _toggleTask(int index, bool? value) {
    setState(() {
      _tasks[index] = _tasks[index].copyWith(isCompleted: value ?? false);
    });
  }

  Future<void> _openAddTaskSheet() async {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController();
    final descController = TextEditingController();
    final dateController = TextEditingController();
    DateTime? selectedDate;
    var selectedPriority = _TaskPriority.medium;
    var isCompleted = false;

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
                      const SizedBox(height: AppSpacing.xs),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Mark as completed'),
                        value: isCompleted,
                        onChanged: (value) =>
                            setModalState(() => isCompleted = value),
                      ),
                      const SizedBox(height: AppSpacing.sm),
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
                                isCompleted: isCompleted,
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
    final completedCount = _tasks.where((t) => t.isCompleted).length;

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
            Expanded(
              child: _tasks.isEmpty
                  ? Center(
                      child: Text(
                        'No caregiving tasks yet. Tap Add Task to create one.',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.xs,
                        AppSpacing.md,
                        88,
                      ),
                      itemCount: _tasks.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (context, index) {
                        final task = _tasks[index];
                        final (label, bg, fg) = switch (task.priority) {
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

                        return Card(
                          child: CheckboxListTile(
                            shape: AppSpacing.cardShape,
                            value: task.isCompleted,
                            onChanged: (value) => _toggleTask(index, value),
                            controlAffinity: ListTileControlAffinity.leading,
                            title: Text(
                              task.title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                decoration: task.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                                color: task.isCompleted
                                    ? colorScheme.onSurfaceVariant
                                    : null,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (task.description.isNotEmpty) ...[
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    task.description,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: AppSpacing.xs),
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
                                        color: bg,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        label,
                                        style:
                                            theme.textTheme.labelSmall?.copyWith(
                                          color: fg,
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
