import 'package:material_ui/material_ui.dart';

import '../models/burnout_assessment.dart';
import '../theme/app_spacing.dart';

class _HistoryEntry {
  const _HistoryEntry({
    required this.dateLabel,
    required this.result,
  });

  final String dateLabel;
  final AssessmentResult result;
}

/// Screen allowing caregivers to view previous self-check results, assessment
/// dates, and simple reflection progress without making medical claims.
class WellbeingHistoryScreen extends StatelessWidget {
  const WellbeingHistoryScreen({super.key});

  static final List<_HistoryEntry> _entries = [
    _HistoryEntry(
      dateLabel: 'Dec 29, 2026',
      result: BurnoutAssessment.evaluate(const [1, 1, 2, 1, 1]),
    ),
    _HistoryEntry(
      dateLabel: 'Dec 22, 2026',
      result: BurnoutAssessment.evaluate(const [2, 1, 2, 2, 1]),
    ),
    _HistoryEntry(
      dateLabel: 'Dec 15, 2026',
      result: BurnoutAssessment.evaluate(const [2, 2, 2, 2, 2]),
    ),
    _HistoryEntry(
      dateLabel: 'Dec 8, 2026',
      result: BurnoutAssessment.evaluate(const [1, 1, 1, 1, 1]),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final latest = _entries.first.result;
    final previous = _entries.length > 1 ? _entries[1].result : null;

    final trendLabel = previous == null
        ? 'First check-in recorded'
        : latest.score < previous.score
            ? 'Lighter than last check-in'
            : latest.score > previous.score
                ? 'Heavier than last check-in'
                : 'Steady compared to last time';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Wellbeing History'),
      ),
      body: SafeArea(
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
            // Simple Progress Overview
            Card(
              color: colorScheme.primaryContainer.withValues(alpha: 0.45),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.insights_outlined,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          'Reflection Progress',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: _ProgressStat(
                            label: 'Check-ins',
                            value: '${_entries.length}',
                          ),
                        ),
                        Expanded(
                          child: _ProgressStat(
                            label: 'Latest',
                            value: '${latest.score}/${latest.maxScore}',
                          ),
                        ),
                        Expanded(
                          child: _ProgressStat(
                            label: 'Level',
                            value: latest.label.split(' ').first,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      trendLabel,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'These notes track personal reflections over time and do not represent a medical assessment.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Past Check-In Entries
            Text(
              'Previous Self-Checks',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final entry in _entries) ...[
              _HistoryCard(entry: entry),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProgressStat extends StatelessWidget {
  const _ProgressStat({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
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

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.entry});

  final _HistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final result = entry.result;
    final ratio = result.maxScore == 0 ? 0.0 : result.score / result.maxScore;

    final (badgeBg, badgeFg) = switch (result.level) {
      WellbeingSupportLevel.low => (
          colorScheme.secondaryContainer,
          colorScheme.onSecondaryContainer,
        ),
      WellbeingSupportLevel.moderate => (
          colorScheme.primaryContainer,
          colorScheme.onPrimaryContainer,
        ),
      WellbeingSupportLevel.elevated => (
          colorScheme.tertiaryContainer,
          colorScheme.onTertiaryContainer,
        ),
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
                  Icons.calendar_today_outlined,
                  size: 16,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    entry.dateLabel,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    result.label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: badgeFg,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 8,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Score: ${result.score} / ${result.maxScore}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
