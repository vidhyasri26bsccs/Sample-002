import 'package:caregiver_care/models/care_task.dart';
import 'package:caregiver_care/providers/app_data.dart';
import 'package:caregiver_care/providers/app_settings.dart';
import 'package:caregiver_care/providers/task_store.dart';
import 'package:caregiver_care/screens/shared_caregiving_screen.dart';
import 'package:caregiver_care/screens/tasks_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

Finder _cardFor(String title) => find.ancestor(
      of: find.text(title),
      matching: find.byType(Card),
    );

void main() {
  setUp(() async {
    await resetAppData();
  });

  Future<void> pumpTasks(WidgetTester tester) async {
    useTallSurface(tester);
    await tester.pumpWidget(const MaterialApp(home: TasksScreen()));
    await tester.pumpAndSettle();
  }

  testWidgets('Task list shows seeded tasks, progress and status filters', (
    tester,
  ) async {
    await pumpTasks(tester);

    expect(find.text('2 of 6 tasks completed'), findsOneWidget);
    expect(find.text('All (6)'), findsOneWidget);
    expect(find.text('Pending (3)'), findsOneWidget);
    expect(find.text('In Progress (1)'), findsOneWidget);
    expect(find.text('Completed (2)'), findsOneWidget);

    expect(find.text('Morning medication'), findsOneWidget);
    expect(find.text('Afternoon walk & mobility'), findsOneWidget);

    await tester.tap(find.text('Pending (3)'));
    await tester.pumpAndSettle();
    expect(find.text('Prepare evening medication'), findsOneWidget);
    expect(find.text('Refill weekly pill organizer'), findsOneWidget);
    expect(find.text('Weekly grocery drop-off'), findsOneWidget);
    expect(find.text('Morning medication'), findsNothing);

    await tester.tap(find.text('In Progress (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Afternoon walk & mobility'), findsOneWidget);
    expect(find.text('Prepare evening medication'), findsNothing);

    await tester.tap(find.text('Completed (2)'));
    await tester.pumpAndSettle();
    expect(find.text('Morning medication'), findsOneWidget);
    expect(find.text('Lunch preparation'), findsOneWidget);
    expect(find.text('Afternoon walk & mobility'), findsNothing);

    await tester.tap(find.text('All (6)'));
    await tester.pumpAndSettle();
    expect(find.text('All (6)'), findsOneWidget);
    expect(find.text('Morning medication'), findsOneWidget);
    expect(find.text('Afternoon walk & mobility'), findsOneWidget);
  });

  testWidgets('Adding a task validates input, assigns a caregiver and persists',
      (tester) async {
    await pumpTasks(tester);

    await tester.tap(find.text('Add Task'));
    await tester.pumpAndSettle();
    expect(find.text('Add Care Task'), findsOneWidget);

    // Empty submission surfaces validation errors.
    await tester.tap(find.text('Save Task'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a task title.'), findsOneWidget);
    expect(find.text('Please select a date.'), findsOneWidget);
    expect(taskStore.tasks, hasLength(6));

    await tester.enterText(
      find.byKey(const Key('task-title-field')),
      'Evening medication',
    );
    await tester.enterText(
      find.byKey(const Key('task-description-field')),
      'Tablets with a glass of water before bed.',
    );

    // Date picker accepts today by default.
    await tester.tap(find.byKey(const Key('task-date-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    // Assign to another family caregiver instead of the default "me".
    await tester.tap(find.byKey(const Key('task-assignee-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Maya · Sibling').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('task-priority-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('High').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('task-status-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('In Progress').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save Task'));
    await tester.pumpAndSettle();

    expect(find.text('Task added.'), findsOneWidget);
    expect(find.text('2 of 7 tasks completed'), findsOneWidget);
    expect(find.text('Evening medication'), findsOneWidget);
    final newCard = _cardFor('Evening medication');
    expect(
      find.descendant(of: newCard, matching: find.text('Assigned to Maya')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: newCard, matching: find.text('High priority')),
      findsOneWidget,
    );

    final added = taskStore.tasks.first;
    expect(added.title, 'Evening medication');
    expect(added.description, 'Tablets with a glass of water before bed.');
    expect(added.assigneeId, 'maya');
    expect(added.priority, TaskPriority.high);
    expect(added.status, TaskStatus.inProgress);
    expect(find.text('Pending (3)'), findsOneWidget);
    expect(find.text('In Progress (2)'), findsOneWidget);

    // Persisted through the local store and restored after a restart.
    await bootstrapAppData();
    expect(taskStore.tasks.any((t) => t.title == 'Evening medication'), isTrue);
    expect(
      taskStore.tasks.firstWhere((t) => t.title == 'Evening medication')
          .assigneeId,
      'maya',
    );
  });

  testWidgets('Editing a task updates its details and reassigns it', (
    tester,
  ) async {
    taskStore.addTask(
      TaskDraft(
        title: 'Night check-in',
        description: 'Call to say goodnight',
        date: DateTime.now(),
        priority: TaskPriority.medium,
        status: TaskStatus.pending,
        assigneeId: 'jordan',
      ),
    );
    await pumpTasks(tester);

    final card = _cardFor('Night check-in');
    expect(card, findsOneWidget);
    await tester.tap(
      find.descendant(of: card, matching: find.byTooltip('Task options')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Care Task'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('task-title-field')),
      'Bedtime check-in',
    );
    await tester.enterText(
      find.byKey(const Key('task-description-field')),
      'Call at 8pm to say goodnight',
    );
    await tester.tap(find.byKey(const Key('task-assignee-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sam · Family friend').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('task-status-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Completed').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('Task updated.'), findsOneWidget);
    expect(find.text('Bedtime check-in'), findsOneWidget);
    expect(find.text('Night check-in'), findsNothing);
    expect(
      find.descendant(
        of: _cardFor('Bedtime check-in'),
        matching: find.text('Assigned to Sam'),
      ),
      findsOneWidget,
    );
    expect(find.text('3 of 7 tasks completed'), findsOneWidget);

    final edited = taskStore.tasks.firstWhere((t) => t.title == 'Bedtime check-in');
    expect(edited.assigneeId, 'sam');
    expect(edited.status, TaskStatus.completed);
    expect(edited.description, 'Call at 8pm to say goodnight');
  });

  testWidgets('Status menu tracks progress and updates counts', (
    tester,
  ) async {
    await pumpTasks(tester);

    final card = _cardFor('Prepare evening medication');
    await tester.tap(
      find.descendant(of: card, matching: find.byTooltip('Change status')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Completed').last);
    await tester.pumpAndSettle();

    expect(
      find.text('"Prepare evening medication" moved to Completed.'),
      findsOneWidget,
    );
    expect(find.text('3 of 6 tasks completed'), findsOneWidget);
    expect(find.text('Pending (2)'), findsOneWidget);
    expect(find.text('Completed (3)'), findsOneWidget);
    expect(taskStore.byId('seed_task_3')?.status, TaskStatus.completed);

    // Move an in-progress task back to pending.
    final walkCard = _cardFor('Afternoon walk & mobility');
    await tester.tap(
      find.descendant(of: walkCard, matching: find.byTooltip('Change status')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pending').last);
    await tester.pumpAndSettle();
    expect(find.text('Pending (3)'), findsOneWidget);
    expect(find.text('In Progress (0)'), findsOneWidget);
    expect(taskStore.byId('seed_task_2')?.status, TaskStatus.pending);
  });

  testWidgets('Deleting a task asks for confirmation and removes it', (
    tester,
  ) async {
    await pumpTasks(tester);

    final card = _cardFor('Lunch preparation');
    await tester.tap(
      find.descendant(
        of: _cardFor('Lunch preparation'),
        matching: find.byTooltip('Task options'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete task?'), findsOneWidget);
    expect(card, findsOneWidget);
    // Cancel keeps the task.
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(taskStore.tasks, hasLength(6));

    await tester.tap(
      find.descendant(
        of: _cardFor('Lunch preparation'),
        matching: find.byTooltip('Task options'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Task deleted.'), findsOneWidget);
    expect(find.text('Lunch preparation'), findsNothing);
    expect(find.text('1 of 5 tasks completed'), findsOneWidget);
    expect(taskStore.byId('seed_task_6'), isNull);
  });

  testWidgets('Shared caregiving overview is computed from live tasks', (
    tester,
  ) async {
    useTallSurface(tester);
    await tester.pumpWidget(
      const MaterialApp(home: SharedCaregivingScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Shared Caregiving'), findsOneWidget);
    expect(find.text('Team Workload Balance'), findsOneWidget);
    expect(find.text('6 tasks shared across 4 caregivers'), findsOneWidget);
    expect(find.text('1/2 done'), findsNWidgets(2));
    expect(find.text('0/1 done'), findsNWidgets(2));
    expect(find.text('Assigned Responsibilities'), findsOneWidget);
    expect(find.text('Upcoming Tasks'), findsOneWidget);
    expect(find.text('Completed Activities'), findsOneWidget);
    expect(find.text('Prepare evening medication'), findsOneWidget);
    expect(find.text('Morning medication'), findsOneWidget);
    expect(find.text('Lunch preparation'), findsOneWidget);

    // Renaming the profile updates the self caregiver label everywhere.
    appSettings.updateDisplayName('Priya');
    await tester.pumpAndSettle();
    expect(find.textContaining('Priya · Primary caregiver'), findsWidgets);
    expect(find.textContaining('Alex · Primary caregiver'), findsNothing);

    // Assigning and completing a task updates workload and lists live.
    final task = taskStore.addTask(
      TaskDraft(
        title: 'Pick up prescriptions',
        description: 'Refill at the pharmacy',
        date: DateTime.now(),
        priority: TaskPriority.high,
        status: TaskStatus.pending,
        assigneeId: 'me',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('7 tasks shared across 4 caregivers'), findsOneWidget);
    expect(find.text('Pick up prescriptions'), findsOneWidget);
    expect(find.textContaining('2 active tasks'), findsOneWidget);
    expect(find.text('1/3 done'), findsOneWidget);

    taskStore.setStatus(task.id, TaskStatus.completed);
    await tester.pumpAndSettle();
    expect(find.text('2/3 done'), findsOneWidget);
    // Completed activities list now includes the finished task.
    expect(find.text('Pick up prescriptions'), findsOneWidget);
  });

  testWidgets('Overview shows friendly empty states', (tester) async {
    taskStore.clearAll();
    useTallSurface(tester);
    await tester.pumpWidget(
      const MaterialApp(home: SharedCaregivingScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('0 tasks shared across 1 caregiver'), findsOneWidget);
    expect(find.textContaining('No upcoming tasks'), findsOneWidget);
    expect(find.textContaining('No completed activities yet'), findsOneWidget);
  });
}
