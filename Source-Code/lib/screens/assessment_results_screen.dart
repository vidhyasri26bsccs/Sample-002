import 'package:material_ui/material_ui.dart';

import '../models/burnout_assessment.dart';
import '../theme/app_spacing.dart';

/// Dedicated results screen displaying the self-check summary, encouraging
/// supportive suggestions, a clear non-diagnostic note, and an option to
/// repeat the assessment.
class AssessmentResultsScreen extends StatelessWidget {
  const AssessmentResultsScreen({
    super.key,
    required this.record,
    required this.onRetake,
  });

  /// The saved reflection being presented. Its result is recalculated from the
  /// stored answers, so the results screen and history always agree.
  final AssessmentRecord record;
  final VoidCallback onRetake;

  List<({IconData icon, String title, String description})> _suggestions(
    AssessmentResult result,
  ) {
    return switch (result.level) {
      WellbeingSupportLevel.low => const [
          (
            icon: Icons.wb_sunny_outlined,
            title: 'Keep protecting small pauses',
            description:
                'Even five quiet minutes with a warm drink helps sustain your energy.',
          ),
          (
            icon: Icons.calendar_today_outlined,
            title: 'Check in again next week',
            description:
                'Regular reflection makes it easier to notice shifts before they build up.',
          ),
          (
            icon: Icons.favorite_outline,
            title: 'Celebrate what you are doing',
            description:
                'Caregiving takes steady patience. Acknowledge your care and effort today.',
          ),
        ],
      WellbeingSupportLevel.moderate => const [
          (
            icon: Icons.spa_outlined,
            title: 'Schedule a short respite break',
            description:
                'An hour or two away can give your mind and body room to reset.',
          ),
          (
            icon: Icons.air_rounded,
            title: 'Try a gentle breathing pause',
            description:
                'Slow inhales and exhales help ease tension during busy moments.',
          ),
          (
            icon: Icons.groups_outlined,
            title: 'Share one task this week',
            description:
                'Let a family member, friend, or neighbor take something small off your plate.',
          ),
        ],
      WellbeingSupportLevel.elevated => const [
          (
            icon: Icons.event_available_outlined,
            title: 'Prioritize meaningful rest',
            description:
                'You deserve real time to recharge. Consider booking a respite session soon.',
          ),
          (
            icon: Icons.support_agent_outlined,
            title: 'Reach out to someone you trust',
            description:
                'Talking with a friend, peer caregiver, or healthcare professional can lighten the load.',
          ),
          (
            icon: Icons.self_improvement_outlined,
            title: 'Be gentle with yourself',
            description:
                'Feeling worn down does not mean you are failing—it means you have been giving a lot.',
          ),
        ],
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final result = record.result;

    final (icon, badgeBg, badgeFg) = switch (result.level) {
      WellbeingSupportLevel.low => (
          Icons.wb_sunny_outlined,
          colorScheme.secondaryContainer,
          colorScheme.onSecondaryContainer,
        ),
      WellbeingSupportLevel.moderate => (
          Icons.spa_outlined,
          colorScheme.primaryContainer,
          colorScheme.onPrimaryContainer,
        ),
      WellbeingSupportLevel.elevated => (
          Icons.volunteer_activism_outlined,
          colorScheme.tertiaryContainer,
          colorScheme.onTertiaryContainer,
        ),
    };

    final suggestions = _suggestions(result);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Check-In Results'),
      ),
      body: SafeArea(
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            // Summary Card
            Card(
              color: badgeBg.withValues(alpha: 0.45),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Icon(icon, size: 36, color: badgeFg),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        '${result.label} · ${result.score}/${result.maxScore}',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: badgeFg,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      result.headline,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      result.guidance,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Supportive Suggestions
            Text(
              'Supportive Suggestions',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final suggestion in suggestions) ...[
              Card(
                child: ListTile(
                  leading: Icon(suggestion.icon, color: colorScheme.primary),
                  title: Text(
                    suggestion.title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    suggestion.description,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            const SizedBox(height: AppSpacing.sm),

            // Confirmation that the reflection was saved on this device.
            Row(
              children: [
                Icon(
                  Icons.check_circle_outline,
                  size: 16,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    'Saved to your on-device wellbeing history.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),

            // Non-diagnostic disclaimer
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 18,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        result.disclaimer,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Actions
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onRetake,
                icon: const Icon(Icons.refresh),
                label: const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Text('Repeat Assessment'),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () =>
                    Navigator.of(context).popUntil((route) => route.isFirst),
                child: const Text('Back to Dashboard'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
