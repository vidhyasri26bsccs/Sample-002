import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import 'guided_breathing_screen.dart';
import 'relaxation_timer_screen.dart';

class _RelaxationActivity {
  const _RelaxationActivity({
    required this.title,
    required this.subtitle,
    required this.duration,
    required this.minutes,
    required this.icon,
    required this.steps,
  });

  final String title;
  final String subtitle;
  final String duration;

  /// Suggested length in minutes used when launching the relaxation timer.
  final int minutes;
  final IconData icon;
  final List<String> steps;
}

/// Relaxation library featuring short caregiver-friendly activities such as
/// guided breathing, mindfulness, positive reflection, and quick breaks.
class RelaxationLibraryScreen extends StatelessWidget {
  const RelaxationLibraryScreen({super.key});

  static const List<_RelaxationActivity> _activities = [
    _RelaxationActivity(
      title: 'Guided Breathing',
      subtitle: 'Slow box breathing to calm a busy mind.',
      duration: '3 min',
      minutes: 3,
      icon: Icons.air_rounded,
      steps: [
        'Breathe in gently through your nose for 4 seconds.',
        'Hold comfortably for 4 seconds.',
        'Exhale slowly through your mouth for 4 seconds.',
        'Repeat for a few calm rounds.',
      ],
    ),
    _RelaxationActivity(
      title: 'Mindfulness Reset',
      subtitle: 'Ground yourself in the present moment.',
      duration: '5 min',
      minutes: 5,
      icon: Icons.self_improvement_outlined,
      steps: [
        'Sit comfortably and relax your jaw and shoulders.',
        'Notice 3 things you can see and 2 things you can hear.',
        'Let passing thoughts drift by without judgment.',
      ],
    ),
    _RelaxationActivity(
      title: 'Positive Reflection',
      subtitle: 'Recall one small moment of care or gratitude.',
      duration: '4 min',
      minutes: 4,
      icon: Icons.wb_sunny_outlined,
      steps: [
        'Think of one kind moment from today, no matter how small.',
        'Acknowledge one thing you handled with patience.',
        'Take a slow breath and offer yourself appreciation.',
      ],
    ),
    _RelaxationActivity(
      title: 'Short Relaxation Break',
      subtitle: 'Step away for water, tea, or quiet stillness.',
      duration: '5 min',
      minutes: 5,
      icon: Icons.local_cafe_outlined,
      steps: [
        'Pause non-urgent tasks for five minutes.',
        'Sip a glass of water or a warm drink slowly.',
        'Look away from screens and rest your eyes.',
      ],
    ),
    _RelaxationActivity(
      title: 'Gentle Stretch',
      subtitle: 'Release tension in your neck and shoulders.',
      duration: '4 min',
      minutes: 4,
      icon: Icons.accessibility_new_outlined,
      steps: [
        'Roll your shoulders slowly backward 5 times.',
        'Gently tilt your ear toward each shoulder.',
        'Reach arms overhead and exhale as you lower them.',
      ],
    ),
    _RelaxationActivity(
      title: 'Quiet Listening Pause',
      subtitle: 'Rest with calm ambient sounds or silence.',
      duration: '10 min',
      minutes: 10,
      icon: Icons.headphones_outlined,
      steps: [
        'Find a quiet corner or put on headphones.',
        'Close your eyes and focus on a steady, soothing sound.',
        'Let your breathing settle into a natural rhythm.',
      ],
    ),
  ];

  void _openActivity(BuildContext context, _RelaxationActivity activity) {
    if (activity.title == 'Guided Breathing') {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const GuidedBreathingScreen(),
        ),
      );
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final theme = Theme.of(context);
        final colorScheme = theme.colorScheme;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(activity.icon, color: colorScheme.primary, size: 28),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        activity.title,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Chip(label: Text(activity.duration)),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  activity.subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                for (var i = 0; i < activity.steps.length; i++) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${i + 1}.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          activity.steps[i],
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => RelaxationTimerScreen(
                            initialMinutes: activity.minutes,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.timer_outlined),
                    label: Text('Start ${activity.duration} timer'),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    child: const Text('Done'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Relaxation Library'),
      ),
      body: SafeArea(
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            Text(
              'Take a gentle moment to recharge with a short activity.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            for (final activity in _activities) ...[
              Card(
                child: ListTile(
                  shape: AppSpacing.cardShape,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  leading: Container(
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      activity.icon,
                      color: colorScheme.onPrimaryContainer,
                    ),
                  ),
                  title: Text(
                    activity.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    activity.subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      activity.duration,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSecondaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  onTap: () => _openActivity(context, activity),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
        ),
      ),
    );
  }
}
