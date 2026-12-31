import 'package:material_ui/material_ui.dart';

import '../models/care_task.dart';
import '../models/respite_session.dart';
import '../providers/app_settings.dart';
import '../providers/respite_store.dart';
import '../providers/task_store.dart';
import '../providers/wellbeing_store.dart';
import '../theme/app_spacing.dart';
import '../utils/formatters.dart';
import 'burnout_self_check_screen.dart';
import 'guided_breathing_screen.dart';
import 'relaxation_library_screen.dart';
import 'relaxation_timer_screen.dart';
import 'wellbeing_history_screen.dart';

/// Main dashboard showing a personalized greeting, today's caregiving
/// activities, upcoming respite sessions, quick relaxation access, and a
/// live caregiver wellbeing summary built from saved data.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        appSettings,
        taskStore,
        respiteStore,
        wellbeingStore,
      ]),
      builder: (context, _) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;
        final now = DateTime.now();
        final displayName = appSettings.displayName;
        final todayTasks = taskStore.tasksDueOn(now);
        final upcomingBreaks = respiteStore.upcoming;
        final latestRecord = wellbeingStore.latest;
        final latestResult = latestRecord?.result;

        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: AppSpacing.screenPadding,
              children: [
                // Personalized Greeting
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${greetingForHour(now.hour)}, $displayName',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Here is a calm overview of your day.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: colorScheme.primaryContainer,
                      child: Icon(
                        Icons.volunteer_activism_outlined,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),

                // Caregiver Wellbeing Summary
                Text(
                  'Wellbeing Summary',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Card(
                  color: colorScheme.primaryContainer.withValues(alpha: 0.45),
                  child: InkWell(
                    borderRadius: AppSpacing.cardRadius,
                    onTap: () =>
                        _open(context, const BurnoutSelfCheckScreen()),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.favorite_outline,
                                color: colorScheme.primary,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  latestResult?.label ??
                                      'A gentle check-in could help',
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              Text(
                                'Self-check',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const Icon(Icons.chevron_right, size: 18),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            latestRecord == null
                                ? 'Notice how you have been feeling lately — it takes about a minute.'
                                : 'Last check-in ${formatDate(latestRecord.takenAt)}. Tap to reflect again anytime.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: _WellbeingMetric(
                                  label: 'Check-ins',
                                  value: '${wellbeingStore.records.length}',
                                  icon: Icons.history_rounded,
                                ),
                              ),
                              Expanded(
                                child: _WellbeingMetric(
                                  label: 'Latest score',
                                  value: latestResult == null
                                      ? '—'
                                      : '${latestResult.score}/${latestResult.maxScore}',
                                  icon: Icons.favorite_outline,
                                ),
                              ),
                              Expanded(
                                child: _WellbeingMetric(
                                  label: 'Breaks ahead',
                                  value: '${upcomingBreaks.length}',
                                  icon: Icons.spa_outlined,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (wellbeingStore.records.isNotEmpty)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () =>
                          _open(context, const WellbeingHistoryScreen()),
                      icon: const Icon(Icons.insights_outlined, size: 18),
                      label: const Text('View wellbeing history'),
                    ),
                  ),
                const SizedBox(height: AppSpacing.sm),

                // Quick Relaxation Access
                Text(
                  'Quick Relaxation',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: _QuickRelaxCard(
                        icon: Icons.air_rounded,
                        label: 'Breathing',
                        subtitle: '3 min',
                        onTap: () =>
                            _open(context, const GuidedBreathingScreen()),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _QuickRelaxCard(
                        icon: Icons.self_improvement_outlined,
                        label: 'Mindfulness',
                        subtitle: '5 min',
                        onTap: () =>
                            _open(context, const RelaxationLibraryScreen()),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _QuickRelaxCard(
                        icon: Icons.timer_outlined,
                        label: 'Break timer',
                        subtitle: '1–30 min',
                        onTap: () =>
                            _open(context, const RelaxationTimerScreen()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),

                // Today's Caregiving Activities
                Text(
                  "Today's Activities",
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                if (todayTasks.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.md),
                      child: Row(
                        children: [
                          Icon(Icons.self_improvement_outlined),
                          SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              'Nothing is scheduled for today. Add a task or enjoy a quiet pause.',
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Card(
                    child: Column(
                      children: [
                        for (var i = 0; i < todayTasks.length; i++) ...[
                          if (i > 0) const Divider(height: 1),
                          _ActivityTile(
                            task: todayTasks[i],
                            assigneeLabel: taskStore.memberLabel(
                              todayTasks[i].assigneeId,
                              selfName: displayName,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpacing.lg),

                // Upcoming Respite Sessions
                Text(
                  'Upcoming Respite Sessions',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                if (upcomingBreaks.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.md),
                      child: Row(
                        children: [
                          Icon(Icons.spa_outlined),
                          SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              'No respite breaks planned yet. Open Respite to schedule a short pause for yourself.',
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else ...[
                  for (final session in upcomingBreaks.take(2)) ...[
                    _RespiteSessionCard(session: session),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  if (upcomingBreaks.length > 2)
                    Text(
                      '+ ${upcomingBreaks.length - 2} more planned in Respite',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
                const SizedBox(height: AppSpacing.md),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _WellbeingMetric extends StatelessWidget {
  const _WellbeingMetric({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        Icon(icon, size: 22, color: colorScheme.primary),
        const SizedBox(height: AppSpacing.xs),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _QuickRelaxCard extends StatelessWidget {
  const _QuickRelaxCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: InkWell(
        borderRadius: AppSpacing.cardRadius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.md,
          ),
          child: Column(
            children: [
              Icon(icon, color: colorScheme.primary, size: 28),
              const SizedBox(height: AppSpacing.xs),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge,
              ),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.task, required this.assigneeLabel});

  final CareTask task;
  final String assigneeLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final done = task.status == TaskStatus.completed;
    final icon = switch (task.status) {
      TaskStatus.pending => Icons.radio_button_unchecked,
      TaskStatus.inProgress => Icons.timelapse_outlined,
      TaskStatus.completed => Icons.check_circle,
    };

    return ListTile(
      leading: Icon(
        icon,
        color: done ? colorScheme.primary : colorScheme.onSurfaceVariant,
      ),
      title: Text(
        task.title,
        style: theme.textTheme.bodyLarge?.copyWith(
          decoration: done ? TextDecoration.lineThrough : null,
          color: done ? colorScheme.onSurfaceVariant : null,
        ),
      ),
      subtitle: Text(
        '${task.statusLabel} · $assigneeLabel · ${task.priorityLabel} priority',
      ),
    );
  }
}

class _RespiteSessionCard extends StatelessWidget {
  const _RespiteSessionCard({required this.session});

  final RespiteSession session;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.spa_outlined,
                color: colorScheme.onSecondaryContainer,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    session.breakType,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    formatDateWithWeekday(
                      session.date,
                      hour: session.startHour,
                      minute: session.startMinute,
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    session.provider,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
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
