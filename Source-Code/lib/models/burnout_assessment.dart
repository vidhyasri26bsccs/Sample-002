/// General, non-diagnostic wellbeing support levels for the caregiver
/// burnout self-check.
enum WellbeingSupportLevel {
  low,
  moderate,
  elevated,
}

/// Calculated outcome of a completed burnout self-check.
class AssessmentResult {
  const AssessmentResult({
    required this.score,
    required this.maxScore,
    required this.level,
    required this.label,
    required this.headline,
    required this.guidance,
    required this.disclaimer,
  });

  final int score;
  final int maxScore;
  final WellbeingSupportLevel level;
  final String label;
  final String headline;
  final String guidance;
  final String disclaimer;
}

/// Pure scoring and categorization logic for the caregiver burnout self-check.
abstract final class BurnoutAssessment {
  static const int maxPointsPerQuestion = 3;

  static const String nonDiagnosticDisclaimer =
      'This self-check is a general wellbeing reflection tool and is not a '
      'medical diagnosis or a substitute for professional healthcare advice. '
      'If you feel persistently overwhelmed, consider speaking with a '
      'healthcare provider or caregiver support professional.';

  /// Calculates the total score from selected multiple-choice indices (0–3)
  /// and categorizes it into a general wellbeing support level.
  static AssessmentResult evaluate(List<int?> answers) {
    final maxScore = answers.length * maxPointsPerQuestion;
    final score = answers.fold<int>(
      0,
      (sum, value) => sum + (value ?? 0).clamp(0, maxPointsPerQuestion),
    );
    final ratio = maxScore == 0 ? 0.0 : score / maxScore;

    if (ratio <= 0.35) {
      return AssessmentResult(
        score: score,
        maxScore: maxScore,
        level: WellbeingSupportLevel.low,
        label: 'Everyday Balance',
        headline: 'You seem fairly balanced right now',
        guidance:
            'Keep protecting your small daily pauses and checking in with '
            'yourself regularly.',
        disclaimer: nonDiagnosticDisclaimer,
      );
    }

    if (ratio <= 0.70) {
      return AssessmentResult(
        score: score,
        maxScore: maxScore,
        level: WellbeingSupportLevel.moderate,
        label: 'Extra Rest Helpful',
        headline: 'You may be carrying a lot right now',
        guidance:
            'Consider scheduling a short respite break, sharing a few tasks, '
            'or leaning on someone you trust this week.',
        disclaimer: nonDiagnosticDisclaimer,
      );
    }

    return AssessmentResult(
      score: score,
      maxScore: maxScore,
      level: WellbeingSupportLevel.elevated,
      label: 'Support Recommended',
      headline: 'Your wellbeing deserves extra care',
      guidance:
          'It sounds like things have felt heavy lately. Prioritizing a '
          'meaningful break and reaching out to your support network could '
          'really help.',
      disclaimer: nonDiagnosticDisclaimer,
    );
  }
}
