import 'package:caregiver_care/models/care_task.dart';
import 'package:caregiver_care/providers/app_settings.dart';
import 'package:caregiver_care/providers/respite_store.dart';
import 'package:caregiver_care/providers/task_store.dart';
import 'package:caregiver_care/providers/wellbeing_store.dart';
import 'package:caregiver_care/screens/home_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  setUp(() async {
    await resetAppData();
  });

  Future<void> pumpHome(WidgetTester tester) async {
    useTallSurface(tester);
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    await tester.pumpAndSettle();
  }

  testWidgets('Dashboard shows a personalized greeting and live data', (
    tester,
  ) async {
    await pumpHome(tester);

    expect(find.textContaining(', Alex'), findsOneWidget);
    expect(find.text('Here is a calm overview of your day.'), findsOneWidget);

    // Wellbeing summary starts from an empty, non-judgemental state.
    expect(find.text('Wellbeing Summary'), findsOneWidget);
    expect(find.text('A gentle check-in could help'), findsOneWidget);
    expect(find.text('View wellbeing history'), findsNothing);

    // Today's activities come from the task store.
    expect(find.text("Today's Activities"), findsOneWidget);
    expect(find.text('Morning medication'), findsOneWidget);
    expect(find.text('Afternoon walk & mobility'), findsOneWidget);
    expect(find.text('Prepare evening medication'), findsOneWidget);
    expect(find.text('Weekly grocery drop-off'), findsNothing);

    // Upcoming respite sessions come from the respite store (first two).
    expect(find.text('Upcoming Respite Sessions'), findsOneWidget);
    expect(find.text('In-Home Relief Care'), findsOneWidget);
    expect(find.text('Weekend Support Afternoon'), findsOneWidget);
    expect(find.text('+ 1 more planned in Respite'), findsOneWidget);
  });

  testWidgets('Dashboard reflects profile name, tasks, respite and wellbeing', (
    tester,
  ) async {
    await pumpHome(tester);

    appSettings.updateDisplayName('Priya');
    taskStore.addTask(
      TaskDraft(
        title: 'Evening blood pressure check',
        description: 'Log the reading in the notebook.',
        date: DateTime.now(),
        priority: TaskPriority.high,
        status: TaskStatus.pending,
        assigneeId: 'me',
      ),
    );
    final soon = DateTime.now().add(const Duration(days: 6));
    respiteStore.addSession(
      breakType: 'Evening Walk & Companionship',
      date: soon,
      startHour: 18,
      startMinute: 30,
    );
    wellbeingStore.addAssessment(const [2, 2, 2, 2, 2]);
    await tester.pumpAndSettle();

    expect(find.textContaining(', Priya'), findsOneWidget);
    expect(find.text('Evening blood pressure check'), findsOneWidget);
    expect(find.text('Extra Rest Helpful'), findsOneWidget);
    expect(find.text('View wellbeing history'), findsOneWidget);
    expect(find.text('10/15'), findsOneWidget);
    // Four upcoming breaks now contribute to the "Breaks ahead" metric.
    expect(find.text('4'), findsOneWidget);
    // Only the first two upcoming breaks are previewed.
    expect(find.text('+ 2 more planned in Respite'), findsOneWidget);
  });

  testWidgets('Empty states appear when no tasks or respite are planned', (
    tester,
  ) async {
    taskStore.clearAll();
    respiteStore.clearAll();
    await pumpHome(tester);

    expect(
      find.textContaining('Nothing is scheduled for today'),
      findsOneWidget,
    );
    expect(
      find.textContaining('No respite breaks planned yet'),
      findsOneWidget,
    );
    expect(find.text('0'), findsWidgets);
  });

  testWidgets('Quick relaxation shortcuts open their screens', (tester) async {
    await pumpHome(tester);

    await tester.tap(find.text('Breathing'));
    await tester.pumpAndSettle();
    expect(find.text('Guided Breathing'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Break timer'));
    await tester.pumpAndSettle();
    expect(find.text('Relaxation Timer'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mindfulness'));
    await tester.pumpAndSettle();
    expect(find.text('Relaxation Library'), findsOneWidget);
  });

  testWidgets('Wellbeing summary opens the self-check and history', (
    tester,
  ) async {
    wellbeingStore.addAssessment(const [0, 0, 0, 0, 0]);
    await pumpHome(tester);

    await tester.tap(find.text('View wellbeing history'));
    await tester.pumpAndSettle();
    expect(find.text('Reflection Progress'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Tapping the wellbeing summary card opens the self-check.
    await tester.tap(find.text('Everyday Balance'));
    await tester.pumpAndSettle();
    expect(find.text('Burnout Self-Check'), findsOneWidget);
  });
}
