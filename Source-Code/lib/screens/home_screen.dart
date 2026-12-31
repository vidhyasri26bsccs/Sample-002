import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import 'burnout_self_check_screen.dart';
import 'relaxation_library_screen.dart';

/// Main dashboard showing a personalized greeting, today's caregiving
/// activities, upcoming respite sessions, quick relaxation access, and
/// a caregiver wellbeing summary.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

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
                        '${_greeting()}, Alex',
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
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const BurnoutSelfCheckScreen(),
                    ),
                  );
                },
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
                              'Feeling steady today',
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
                      const SizedBox(height: AppSpacing.md),
                      const Row(
                        children: [
                          Expanded(
                            child: _WellbeingMetric(
                              label: 'Mood',
                              value: 'Calm',
                              icon: Icons.sentiment_satisfied_outlined,
                            ),
                          ),
                          Expanded(
                            child: _WellbeingMetric(
                              label: 'Breaks',
                              value: '2 / 3',
                              icon: Icons.local_cafe_outlined,
                            ),
                          ),
                          Expanded(
                            child: _WellbeingMetric(
                              label: 'Sleep',
                              value: '7.5 hrs',
                              icon: Icons.bedtime_outlined,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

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
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const RelaxationLibraryScreen(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _QuickRelaxCard(
                    icon: Icons.self_improvement_outlined,
                    label: 'Meditation',
                    subtitle: '5 min',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const RelaxationLibraryScreen(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _QuickRelaxCard(
                    icon: Icons.accessibility_new_outlined,
                    label: 'Stretch',
                    subtitle: '4 min',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const RelaxationLibraryScreen(),
                      ),
                    ),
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
            const Card(
              child: Column(
                children: [
                  _ActivityTile(
                    title: 'Morning medication',
                    time: '08:00 AM',
                    icon: Icons.medication_outlined,
                    completed: true,
                  ),
                  Divider(height: 1),
                  _ActivityTile(
                    title: 'Assisted breakfast & hydration',
                    time: '09:00 AM',
                    icon: Icons.restaurant_outlined,
                    completed: true,
                  ),
                  Divider(height: 1),
                  _ActivityTile(
                    title: 'Afternoon walk & mobility',
                    time: '02:30 PM',
                    icon: Icons.directions_walk_outlined,
                    completed: false,
                  ),
                  Divider(height: 1),
                  _ActivityTile(
                    title: 'Evening check-in & vitals',
                    time: '07:00 PM',
                    icon: Icons.monitor_heart_outlined,
                    completed: false,
                  ),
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
            const _RespiteSessionCard(
              title: 'In-Home Relief Care',
              schedule: 'Tomorrow · 10:00 AM – 1:00 PM',
              provider: 'Maya Lin, Certified Aide',
            ),
            const SizedBox(height: AppSpacing.sm),
            const _RespiteSessionCard(
              title: 'Weekend Support Afternoon',
              schedule: 'Sat · 2:00 PM – 6:00 PM',
              provider: 'CareCircle Local Team',
            ),
          ],
        ),
      ),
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
  const _ActivityTile({
    required this.title,
    required this.time,
    required this.icon,
    required this.completed,
  });

  final String title;
  final String time;
  final IconData icon;
  final bool completed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListTile(
      leading: Icon(
        icon,
        color: completed ? colorScheme.primary : colorScheme.onSurfaceVariant,
      ),
      title: Text(
        title,
        style: theme.textTheme.bodyLarge?.copyWith(
          decoration: completed ? TextDecoration.lineThrough : null,
          color: completed ? colorScheme.onSurfaceVariant : null,
        ),
      ),
      subtitle: Text(time),
      trailing: Icon(
        completed ? Icons.check_circle : Icons.radio_button_unchecked,
        color: completed ? colorScheme.primary : colorScheme.outline,
      ),
    );
  }
}

class _RespiteSessionCard extends StatelessWidget {
  const _RespiteSessionCard({
    required this.title,
    required this.schedule,
    required this.provider,
  });

  final String title;
  final String schedule;
  final String provider;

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
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    schedule,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    provider,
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
