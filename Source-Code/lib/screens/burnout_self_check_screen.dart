import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

class _CheckQuestion {
  const _CheckQuestion({
    required this.prompt,
    required this.icon,
  });

  final String prompt;
  final IconData icon;
}

/// Simple, non-diagnostic caregiver burnout self-check screen with
/// multiple-choice wellbeing questions and a progress indicator.
class BurnoutSelfCheckScreen extends StatefulWidget {
  const BurnoutSelfCheckScreen({super.key});

  @override
  State<BurnoutSelfCheckScreen> createState() => _BurnoutSelfCheckScreenState();
}

class _BurnoutSelfCheckScreenState extends State<BurnoutSelfCheckScreen> {
  static const List<_CheckQuestion> _questions = [
    _CheckQuestion(
      prompt: 'Have you felt physically or emotionally drained lately?',
      icon: Icons.battery_2_bar_outlined,
    ),
    _CheckQuestion(
      prompt: 'Has it been hard to find quiet time just for yourself?',
      icon: Icons.self_improvement_outlined,
    ),
    _CheckQuestion(
      prompt: 'Have you felt overwhelmed by daily caregiving responsibilities?',
      icon: Icons.cloud_outlined,
    ),
    _CheckQuestion(
      prompt: 'Have you been sleeping less well than usual?',
      icon: Icons.bedtime_outlined,
    ),
    _CheckQuestion(
      prompt: 'Do you feel like you could use extra support or a break soon?',
      icon: Icons.support_outlined,
    ),
  ];

  static const List<String> _options = [
    'Not at all',
    'Sometimes',
    'Often',
    'Almost always',
  ];

  int _currentIndex = 0;
  bool _showSummary = false;
  late final List<int?> _answers = List<int?>.filled(_questions.length, null);

  int get _totalScore =>
      _answers.fold<int>(0, (sum, value) => sum + (value ?? 0));

  void _selectAnswer(int optionIndex) {
    setState(() {
      _answers[_currentIndex] = optionIndex;
    });
  }

  void _next() {
    if (_answers[_currentIndex] == null) return;
    if (_currentIndex < _questions.length - 1) {
      setState(() => _currentIndex++);
    } else {
      setState(() => _showSummary = true);
    }
  }

  void _back() {
    if (_currentIndex > 0) {
      setState(() => _currentIndex--);
    }
  }

  void _restart() {
    setState(() {
      _currentIndex = 0;
      _showSummary = false;
      for (var i = 0; i < _answers.length; i++) {
        _answers[i] = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Burnout Self-Check'),
      ),
      body: SafeArea(
        child: _showSummary ? _buildSummary(context) : _buildQuestion(context),
      ),
    );
  }

  Widget _buildQuestion(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final question = _questions[_currentIndex];
    final selected = _answers[_currentIndex];
    final progress = (_currentIndex + 1) / _questions.length;

    return Padding(
      padding: AppSpacing.screenPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Question ${_currentIndex + 1} of ${_questions.length}',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.primary,
                ),
              ),
              Text(
                '${(progress * 100).round()}%',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Icon(
            question.icon,
            size: 40,
            color: colorScheme.primary,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            question.prompt,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Choose the option that best reflects your past week.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          for (var i = 0; i < _options.length; i++) ...[
            Card(
              color: selected == i
                  ? colorScheme.primaryContainer
                  : colorScheme.surfaceContainerLow,
              child: ListTile(
                shape: AppSpacing.cardShape,
                leading: Icon(
                  selected == i
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: selected == i
                      ? colorScheme.primary
                      : colorScheme.outline,
                ),
                title: Text(
                  _options[i],
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight:
                        selected == i ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                onTap: () => _selectAnswer(i),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          const Spacer(),
          Row(
            children: [
              if (_currentIndex > 0) ...[
                Expanded(
                  child: OutlinedButton(
                    onPressed: _back,
                    child: const Text('Back'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: selected == null ? null : _next,
                  child: Text(
                    _currentIndex < _questions.length - 1
                        ? 'Next'
                        : 'See Reflection',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummary(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final score = _totalScore;

    final (headline, message, icon) = score <= 5
        ? (
            'You seem fairly balanced',
            'Keep protecting your small daily pauses and checking in with yourself.',
            Icons.wb_sunny_outlined,
          )
        : score <= 10
            ? (
                'You may be carrying a lot right now',
                'Consider scheduling a short respite break or leaning on someone you trust this week.',
                Icons.spa_outlined,
              )
            : (
                'Your wellbeing deserves extra care',
                'It sounds like things have felt heavy. Please consider taking a meaningful break and reaching out for support.',
                Icons.volunteer_activism_outlined,
              );

    return Padding(
      padding: AppSpacing.screenPadding,
      child: Column(
        children: [
          const Spacer(),
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Icon(
              icon,
              size: 44,
              color: colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            headline,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(
                'Note: This self-check is a gentle reflection tool and is not a medical diagnosis.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Back to Dashboard'),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: _restart,
              child: const Text('Retake Self-Check'),
            ),
          ),
        ],
      ),
    );
  }
}
