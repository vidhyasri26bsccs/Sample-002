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

/// A saved self-check reflection, stored on-device for the wellbeing history.
class AssessmentRecord {
  const AssessmentRecord({
    required this.id,
    required this.takenAt,
    required this.answers,
  });

  final String id;
  final DateTime takenAt;

  /// Selected option index (0–3) for each self-check question.
  final List<int> answers;

  /// The recalculated result for this reflection.
  AssessmentResult get result => BurnoutAssessment.evaluate(answers);

  Map<String, dynamic> toJson() => {
        'id': id,
        'takenAt': takenAt.toIso8601String(),
        'answers': answers,
      };

  static AssessmentRecord? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final takenAt = DateTime.tryParse(json['takenAt'] as String? ?? '');
    final rawAnswers = json['answers'];
    if (id is! String || takenAt == null || rawAnswers is! List) return null;
    final answers = <int>[];
    for (final value in rawAnswers) {
      if (value is! num) return null;
      answers.add(value.toInt().clamp(0, BurnoutAssessment.maxPointsPerQuestion));
    }
    if (answers.isEmpty) return null;
    return AssessmentRecord(id: id, takenAt: takenAt, answers: answers);
  }
}

/// Pure scoring and categorization logic for the caregiver burnout self-check.
abstract final class BurnoutAssessment {
  static const int maxPointsPerQuestion = 3;

  /// Number of reflection questions in the self-check.
  static const int questionCount = 5;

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
