import 'package:caregiver_care/models/burnout_assessment.dart';
import 'package:caregiver_care/providers/wellbeing_store.dart';
import 'package:caregiver_care/screens/assessment_results_screen.dart';
import 'package:caregiver_care/screens/burnout_self_check_screen.dart';
import 'package:caregiver_care/screens/wellbeing_history_screen.dart';
import 'package:caregiver_care/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  setUp(() async {
    await resetAppData();
  });

  Future<void> pumpSelfCheck(WidgetTester tester) async {
    useTallSurface(tester);
    await tester.pumpWidget(
      const MaterialApp(home: BurnoutSelfCheckScreen()),
    );
    await tester.pumpAndSettle();
  }

  Future<void> answer(
    WidgetTester tester, {
    required String option,
    required String button,
  }) async {
    await tester.tap(find.text(option));
    await tester.pump();
    await tester.tap(find.text(button));
    await tester.pumpAndSettle();
  }

  testWidgets('Self-check shows progress, requires an answer and allows Back', (
    tester,
  ) async {
    await pumpSelfCheck(tester);

    expect(find.text('Question 1 of 5'), findsOneWidget);
    expect(find.text('20%'), findsOneWidget);
    final next = find.widgetWithText(ElevatedButton, 'Next');
    expect(tester.widget<ElevatedButton>(next).onPressed, isNull);

    await tester.tap(find.text('Sometimes'));
    await tester.pump();
    expect(tester.widget<ElevatedButton>(next).onPressed, isNotNull);

    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text('Question 2 of 5'), findsOneWidget);
    expect(find.text('40%'), findsOneWidget);
    expect(find.text('Back'), findsOneWidget);

    // Going back preserves the selected answer on the first question.
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 5'), findsOneWidget);
    expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);
    expect(wellbeingStore.records, isEmpty);
  });

  testWidgets('Completing the self-check saves the reflection and shows results',
      (tester) async {
    await pumpSelfCheck(tester);

    await answer(tester, option: 'Sometimes', button: 'Next');
    await answer(tester, option: 'Often', button: 'Next');
    await answer(tester, option: 'Often', button: 'Next');
    await answer(tester, option: 'Often', button: 'Next');
    expect(find.text('Question 5 of 5'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);

    await tester.tap(find.text('Sometimes'));
    await tester.pump();
    await tester.tap(find.text('See Reflection'));
    await tester.pumpAndSettle();

    // Results screen content.
    expect(find.text('Your Check-In Results'), findsOneWidget);
    expect(find.text('Extra Rest Helpful · 8/15'), findsOneWidget);
    expect(find.text('You may be carrying a lot right now'), findsOneWidget);
    expect(find.text('Supportive Suggestions'), findsOneWidget);
    expect(find.text('Schedule a short respite break'), findsOneWidget);
    expect(find.text('Saved to your on-device wellbeing history.'),
        findsOneWidget);
    expect(find.text(BurnoutAssessment.nonDiagnosticDisclaimer),
        findsOneWidget);
    expect(find.textContaining('not a medical diagnosis'), findsOneWidget);

    // The reflection was scored and persisted.
    expect(wellbeingStore.records, hasLength(1));
    expect(wellbeingStore.latest?.answers, [1, 2, 2, 2, 1]);
    expect(wellbeingStore.latest?.result.score, 8);
    expect(wellbeingStore.latest?.result.level, WellbeingSupportLevel.moderate);

    // Repeat Assessment returns to a fresh self-check without saving a second
    // record until the questions are completed again.
    await tester.tap(find.text('Repeat Assessment'));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 5'), findsOneWidget);
    expect(find.byIcon(Icons.radio_button_checked), findsNothing);
    expect(
      tester
          .widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Next'))
          .onPressed,
      isNull,
    );
    expect(wellbeingStore.records, hasLength(1));
  });

  testWidgets('Saved reflection appears in the wellbeing history', (
    tester,
  ) async {
    await pumpSelfCheck(tester);

    // Open history before any check-ins.
    await tester.tap(find.byTooltip('Wellbeing History'));
    await tester.pumpAndSettle();
    expect(find.text('No check-ins yet'), findsOneWidget);
    await tester.tap(find.text('Back to self-check'));
    await tester.pumpAndSettle();

    await answer(tester, option: 'Almost always', button: 'Next');
    await answer(tester, option: 'Almost always', button: 'Next');
    await answer(tester, option: 'Almost always', button: 'Next');
    await answer(tester, option: 'Almost always', button: 'Next');
    await answer(tester, option: 'Almost always', button: 'See Reflection');
    expect(find.text('Support Recommended · 15/15'), findsOneWidget);
    expect(find.text('Prioritize meaningful rest'), findsOneWidget);

    // Back to the self-check, then open history.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Wellbeing History'));
    await tester.pumpAndSettle();

    expect(find.text('Reflection Progress'), findsOneWidget);
    expect(find.text('Previous Self-Checks'), findsOneWidget);
    expect(find.text('First check-in recorded'), findsOneWidget);
    expect(find.text(formatDate(DateTime.now())), findsOneWidget);
    expect(find.text('Score: 15 / 15'), findsOneWidget);
    expect(find.text('Support Recommended'), findsOneWidget);
  });

  testWidgets('History screen shows an empty state without check-ins', (
    tester,
  ) async {
    useTallSurface(tester);
    await tester.pumpWidget(
      const MaterialApp(home: WellbeingHistoryScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Wellbeing History'), findsOneWidget);
    expect(find.text('No check-ins yet'), findsOneWidget);
    expect(find.textContaining('Complete a burnout self-check'), findsOneWidget);
  });

  testWidgets('History lists reflections, trend and updates live', (
    tester,
  ) async {
    wellbeingStore.addAssessment(const [0, 0, 0, 0, 0]);
    wellbeingStore.addAssessment(const [2, 2, 2, 2, 2]);
    wellbeingStore.addAssessment(const [1, 0, 0, 0, 0]);

    useTallSurface(tester);
    await tester.pumpWidget(
      const MaterialApp(home: WellbeingHistoryScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Reflection Progress'), findsOneWidget);
    expect(find.text('Lighter than last check-in'), findsOneWidget);
    expect(find.text('Score: 1 / 15'), findsOneWidget);
    expect(find.text('Score: 10 / 15'), findsOneWidget);
    expect(find.text('Score: 0 / 15'), findsOneWidget);
    expect(find.text('Latest'), findsOneWidget);
    expect(find.text('1/15'), findsOneWidget);
    expect(find.text('Everyday Balance'), findsNWidgets(2));
    expect(find.text('Extra Rest Helpful'), findsOneWidget);

    // Adding a new reflection while the screen is open updates it.
    wellbeingStore.addAssessment(const [3, 3, 3, 3, 3]);
    await tester.pumpAndSettle();
    expect(find.text('Heavier than last check-in'), findsOneWidget);
    expect(find.text('Score: 15 / 15'), findsOneWidget);
    expect(find.text('Support Recommended'), findsOneWidget);
    expect(find.text('15/15'), findsOneWidget);
  });

  testWidgets('Equal scores show a steady trend', (tester) async {
    wellbeingStore.addAssessment(const [1, 1, 1, 1, 1]);
    wellbeingStore.addAssessment(const [1, 1, 1, 1, 1]);

    useTallSurface(tester);
    await tester.pumpWidget(
      const MaterialApp(home: WellbeingHistoryScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Steady compared to last time'), findsOneWidget);
    expect(find.text('5/15'), findsOneWidget);
  });

  testWidgets('Results screen renders elevated guidance and repeat callback', (
    tester,
  ) async {
    useTallSurface(tester);
    var retaken = false;
    final record = AssessmentRecord(
      id: 'r1',
      takenAt: DateTime(2026, 12, 31),
      answers: const [3, 3, 3, 3, 3],
    );
    await tester.pumpWidget(
      MaterialApp(
        home: AssessmentResultsScreen(
          record: record,
          onRetake: () => retaken = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Support Recommended · 15/15'), findsOneWidget);
    expect(find.text('Your wellbeing deserves extra care'), findsOneWidget);
    expect(find.text('Prioritize meaningful rest'), findsOneWidget);
    expect(find.text(BurnoutAssessment.nonDiagnosticDisclaimer),
        findsOneWidget);

    await tester.tap(find.text('Repeat Assessment'));
    await tester.pump();
    expect(retaken, isTrue);
  });
}
