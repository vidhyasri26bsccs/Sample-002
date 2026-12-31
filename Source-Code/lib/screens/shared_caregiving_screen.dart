import 'package:material_ui/material_ui.dart';

import '../models/care_task.dart';
import '../providers/app_settings.dart';
import '../providers/task_store.dart';
import '../theme/app_spacing.dart';
import '../utils/formatters.dart';

/// Shared caregiving overview computed from the live [taskStore]: workload
/// balance per family caregiver, who is responsible for what, upcoming tasks,
/// and recently completed activities.
class SharedCaregivingScreen extends StatelessWidget {
  const SharedCaregivingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([taskStore, appSettings]),
      builder: (context, _) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final displayName = appSettings.displayName;
        final members = taskStore.members;
        final allTasks = taskStore.tasks;
        final activeTasks = taskStore.upcomingTasks;
        final completedTasks = taskStore.completedTasks;
        final assignedCount = allTasks
            .where((task) => taskStore.memberById(task.assigneeId) != null)
            .length;
        final participating = members
            .where(
              (member) =>
                  allTasks.any((task) => task.assigneeId == member.id) ||
                  member.isSelf,
            )
            .toList();

        final responsibilities = <({FamilyMember member, List<CareTask> tasks})>[
          for (final member in participating)
            (
              member: member,
              tasks: taskStore
                  .tasksForMember(member.id)
                  .where((task) => task.isActive)
                  .toList(),
            ),
        ];

        String labelFor(String? id) =>
            taskStore.memberLabel(id, selfName: displayName);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Shared Caregiving'),
          ),
          body: SafeArea(
            child: ListView(
              padding: AppSpacing.screenPadding,
              children: [
                // Workload Overview
                Card(
                  color: colorScheme.primaryContainer.withValues(alpha: 0.4),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.balance_outlined,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                'Team Workload Balance',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          '$assignedCount ${assignedCount == 1 ? 'task' : 'tasks'} shared across ${participating.length} ${participating.length == 1 ? 'caregiver' : 'caregivers'}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        for (final member in participating) ...[
                          _WorkloadRow(
                            name: labelFor(member.id),
                            role: member.role,
                            initials: initialsFor(labelFor(member.id)),
                            assignedCount:
                                taskStore.tasksForMember(member.id).length,
                            completedCount: taskStore
                                .tasksForMember(member.id)
                                .where((task) => task.isCompleted)
                                .length,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Assigned Responsibilities
                const _SectionHeader(title: 'Assigned Responsibilities'),
                const SizedBox(height: AppSpacing.sm),
                Card(
                  child: Column(
                    children: [
                      for (var i = 0; i < responsibilities.length; i++) ...[
                        Builder(
                          builder: (context) {
                            final entry = responsibilities[i];
                            final name = labelFor(entry.member.id);
                            final activeTitles = [
                              for (final task in entry.tasks) task.title,
                            ];
                            return ListTile(
                              leading: Icon(
                                entry.tasks.isEmpty
                                    ? Icons.person_outline
                                    : Icons.assignment_ind_outlined,
                                color: entry.tasks.isEmpty
                                    ? colorScheme.onSurfaceVariant
                                    : colorScheme.primary,
                              ),
                              title: Text(
                                '$name · ${entry.member.role}',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                entry.tasks.isEmpty
                                    ? 'No active tasks assigned right now'
                                    : '${entry.tasks.length} active ${entry.tasks.length == 1 ? 'task' : 'tasks'} · ${activeTitles.join(', ')}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            );
                          },
                        ),
                        if (i < responsibilities.length - 1)
                          const Divider(height: 1),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Upcoming Tasks
                const _SectionHeader(title: 'Upcoming Tasks'),
                const SizedBox(height: AppSpacing.sm),
                if (activeTasks.isEmpty)
                  const _EmptyCard(
                    icon: Icons.task_alt_outlined,
                    message:
                        'No upcoming tasks. Everything on the shared plan is complete or nothing has been added yet.',
                  )
                else
                  Card(
                    child: Column(
                      children: [
                        for (var i = 0; i < activeTasks.length; i++) ...[
                          _TaskOverviewTile(
                            task: activeTasks[i],
                            owner: labelFor(activeTasks[i].assigneeId),
                            completed: false,
                          ),
                          if (i < activeTasks.length - 1) const Divider(height: 1),
                        ],
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpacing.lg),

                // Completed Activities
                const _SectionHeader(title: 'Completed Activities'),
                const SizedBox(height: AppSpacing.sm),
                if (completedTasks.isEmpty)
                  const _EmptyCard(
                    icon: Icons.check_circle_outline,
                    message:
                        'No completed activities yet. Finished tasks will be listed here for the whole family.',
                  )
                else
                  Card(
                    child: Column(
                      children: [
                        for (var i = 0; i < completedTasks.length; i++) ...[
                          _TaskOverviewTile(
                            task: completedTasks[i],
                            owner: labelFor(completedTasks[i].assigneeId),
                            completed: true,
                          ),
                          if (i < completedTasks.length - 1)
                            const Divider(height: 1),
                        ],
                      ],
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

class _WorkloadRow extends StatelessWidget {
  const _WorkloadRow({
    required this.name,
    required this.role,
    required this.initials,
    required this.assignedCount,
    required this.completedCount,
  });

  final String name;
  final String role;
  final String initials;
  final int assignedCount;
  final int completedCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: colorScheme.primaryContainer,
          child: Text(
            initials,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '$name · $role',
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    '$completedCount/$assignedCount done',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: assignedCount == 0
                      ? 0
                      : completedCount / assignedCount,
                  minHeight: 7,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TaskOverviewTile extends StatelessWidget {
  const _TaskOverviewTile({
    required this.task,
    required this.owner,
    required this.completed,
  });

  final CareTask task;
  final String owner;
  final bool completed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListTile(
      leading: Icon(
        completed ? Icons.check_circle_outline : Icons.radio_button_unchecked,
        color: completed ? colorScheme.primary : colorScheme.onSurfaceVariant,
      ),
      title: Text(
        task.title,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
          decoration: completed ? TextDecoration.lineThrough : null,
          color: completed ? colorScheme.onSurfaceVariant : null,
        ),
      ),
      subtitle: Text(
        completed
            ? '$owner · ${formatDate(task.date)}'
            : '$owner · ${formatDate(task.date)} · ${task.statusLabel} · ${task.priorityLabel} priority',
        style: theme.textTheme.bodySmall?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(icon, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                message,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
    );
  }
}
