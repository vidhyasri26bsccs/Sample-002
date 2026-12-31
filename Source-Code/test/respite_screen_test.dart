import 'package:caregiver_care/models/respite_session.dart';
import 'package:caregiver_care/providers/app_data.dart';
import 'package:caregiver_care/providers/app_settings.dart';
import 'package:caregiver_care/providers/respite_store.dart';
import 'package:caregiver_care/screens/add_respite_screen.dart';
import 'package:caregiver_care/screens/respite_screen.dart';
import 'package:caregiver_care/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  setUp(() async {
    await resetAppData();
  });

  Future<void> pumpRespite(WidgetTester tester) async {
    useTallSurface(tester);
    await tester.pumpWidget(const MaterialApp(home: RespiteScreen()));
    await tester.pumpAndSettle();
  }

  testWidgets('Dashboard groups breaks into upcoming, completed and cancelled',
      (tester) async {
    await pumpRespite(tester);

    expect(find.text('Respite'), findsOneWidget);
    expect(find.text('Upcoming (3)'), findsOneWidget);
    expect(find.text('Completed (2)'), findsOneWidget);
    expect(find.text('Cancelled (1)'), findsOneWidget);

    expect(find.text('In-Home Relief Care'), findsOneWidget);
    expect(find.text('Weekend Support Afternoon'), findsOneWidget);
    expect(find.text('Evening Walk & Companionship'), findsOneWidget);
    // The seeded completed and cancelled breaks live on other tabs.
    expect(find.text('Morning Coffee Break Relief'), findsNothing);

    await tester.tap(find.text('Completed (2)'));
    await tester.pumpAndSettle();
    expect(find.text('Morning Coffee Break Relief'), findsOneWidget);
    expect(find.text('Day Center Social Session'), findsOneWidget);

    await tester.tap(find.text('Cancelled (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Holiday Afternoon Cover'), findsOneWidget);
  });

  testWidgets('Adding a break validates fields and persists the schedule', (
    tester,
  ) async {
    await pumpRespite(tester);

    await tester.tap(find.text('Add Break'));
    await tester.pumpAndSettle();
    expect(find.text('Add Respite Schedule'), findsOneWidget);

    // Saving an empty form surfaces validation messages.
    await tester.tap(find.text('Save Schedule'));
    await tester.pumpAndSettle();
    expect(find.text('Please select a date.'), findsOneWidget);
    expect(find.text('Please select a start time.'), findsOneWidget);
    expect(find.text('Please select a break type.'), findsOneWidget);
    expect(respiteStore.upcoming, hasLength(3));

    // Date picker accepts today by default.
    await tester.tap(find.byKey(const Key('respite-date-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    // Time picker defaults to 10:00 AM.
    await tester.tap(find.byKey(const Key('respite-time-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('respite-break-type-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Companion Visit').last);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('respite-notes-field')),
      'Bring a warm blanket',
    );
    await tester.tap(find.text('Save Schedule'));
    await tester.pumpAndSettle();

    expect(find.text('Upcoming (4)'), findsOneWidget);
    expect(find.text('Companion Visit'), findsOneWidget);
    expect(find.textContaining('scheduled for'), findsOneWidget);

    final added = respiteStore.upcoming
        .firstWhere((session) => session.breakType == 'Companion Visit');
    expect(isSameDay(added.date, DateTime.now()), isTrue);
    expect(added.startHour, 10);
    expect(added.startMinute, 0);
    expect(added.notes, 'Bring a warm blanket');

    await bootstrapAppData();
    expect(
      respiteStore.upcoming.any((s) => s.breakType == 'Companion Visit'),
      isTrue,
    );
  });

  testWidgets('Editing an existing break updates it in place', (tester) async {
    await pumpRespite(tester);

    await tester.tap(find.byTooltip('Break options').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Respite Schedule'), findsOneWidget);
    expect(find.text('In-Home Relief Care'), findsWidgets);

    await tester.tap(find.byKey(const Key('respite-break-type-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Short Break').last);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('respite-notes-field')),
      'Updated care notes',
    );
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();

    expect(find.text('Respite schedule updated.'), findsOneWidget);
    expect(find.text('Short Break'), findsOneWidget);
    expect(find.text('In-Home Relief Care'), findsNothing);
    final updated = respiteStore.byId('seed_upcoming_1');
    expect(updated?.breakType, 'Short Break');
    expect(updated?.notes, 'Updated care notes');
    expect(find.text('Upcoming (3)'), findsOneWidget);
  });

  testWidgets('Deleting a break asks for confirmation and removes it', (
    tester,
  ) async {
    await pumpRespite(tester);

    await tester.tap(find.byTooltip('Break options').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete schedule?'), findsOneWidget);
    // Keeping the break leaves it untouched.
    await tester.tap(find.text('Keep it'));
    await tester.pumpAndSettle();
    expect(find.text('Upcoming (3)'), findsOneWidget);
    expect(respiteStore.byId('seed_upcoming_1'), isNotNull);

    await tester.tap(find.byTooltip('Break options').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Respite schedule deleted.'), findsOneWidget);
    expect(find.text('Upcoming (2)'), findsOneWidget);
    expect(find.text('In-Home Relief Care'), findsNothing);
    expect(respiteStore.byId('seed_upcoming_1'), isNull);

    await bootstrapAppData();
    expect(respiteStore.byId('seed_upcoming_1'), isNull);
  });

  testWidgets('Upcoming break can be completed or cancelled', (tester) async {
    await pumpRespite(tester);

    await tester.tap(find.byTooltip('Break options').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark completed'));
    await tester.pumpAndSettle();

    expect(find.text('Respite break marked as completed.'), findsOneWidget);
    expect(find.text('Upcoming (2)'), findsOneWidget);
    expect(find.text('Completed (3)'), findsOneWidget);
    expect(respiteStore.byId('seed_upcoming_1')?.status,
        RespiteStatus.completed);
    // Let the snackbar time out before triggering the next one.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Completed (3)'));
    await tester.pumpAndSettle();
    expect(find.text('In-Home Relief Care'), findsOneWidget);

    // Cancel the next upcoming break.
    await tester.tap(find.text('Upcoming (2)'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Break options').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel break'));
    await tester.pumpAndSettle();

    expect(find.text('Respite break cancelled.'), findsOneWidget);
    expect(find.text('Upcoming (1)'), findsOneWidget);
    expect(find.text('Cancelled (2)'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cancelled (2)'));
    await tester.pumpAndSettle();
    // Cancelled list is most recent first, so the newly cancelled break is
    // visible near the top.
    expect(find.text('Weekend Support Afternoon'), findsOneWidget);

    // Restore it back to upcoming.
    await tester.tap(find.byTooltip('Break options').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Restore to upcoming'));
    await tester.pumpAndSettle();
    expect(find.text('Respite break restored to upcoming.'), findsOneWidget);
    expect(find.text('Upcoming (2)'), findsOneWidget);
    expect(find.text('Cancelled (1)'), findsOneWidget);
  });

  testWidgets('Reminder preferences toggle, change lead time and persist', (
    tester,
  ) async {
    await pumpRespite(tester);

    await tester.tap(find.byTooltip('Reminders on (30 min before)'));
    await tester.pumpAndSettle();

    expect(find.text('Respite Reminders'), findsOneWidget);
    expect(find.text('Enable local reminders'), findsOneWidget);
    for (final label in [
      '15 min before',
      '30 min before',
      '1 hour before',
      '1 day before',
    ]) {
      expect(find.text(label), findsWidgets, reason: 'missing lead $label');
    }

    // Change lead time to one hour.
    await tester.tap(find.widgetWithText(ChoiceChip, '1 hour before'));
    await tester.pumpAndSettle();
    expect(appSettings.reminderLeadMinutes, 60);
    expect(find.textContaining('will remind you 1 hour before'), findsOneWidget);

    // Turn sound off and vibration stays on.
    await tester.tap(find.widgetWithText(SwitchListTile, 'Sound'));
    await tester.pumpAndSettle();
    expect(appSettings.reminderSound, isFalse);
    expect(appSettings.reminderVibration, isTrue);

    // Disable reminders entirely.
    await tester.tap(find.text('Enable local reminders'));
    await tester.pumpAndSettle();
    expect(appSettings.respiteReminders, isFalse);
    expect(find.text('Reminders are turned off'), findsOneWidget);
    expect(find.text('Sound'), findsNothing);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    // The toolbar button reflects the disabled state and persisted settings
    // survive an app restart.
    expect(find.byTooltip('Reminders off'), findsOneWidget);
    await bootstrapAppData();
    expect(appSettings.respiteReminders, isFalse);
    expect(appSettings.reminderLeadMinutes, 60);
    expect(appSettings.reminderSound, isFalse);

    // Re-enable and verify the sheet hides the detail controls until enabled.
    await tester.tap(find.byTooltip('Reminders off'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enable local reminders'));
    await tester.pumpAndSettle();
    expect(appSettings.respiteReminders, isTrue);
    expect(find.text('Sound'), findsOneWidget);
  });

  testWidgets('Editing keeps a custom break type and allows clearing notes', (
    tester,
  ) async {
    await pumpRespite(tester);

    // The second seeded break uses a break type that is not one of the default
    // dropdown options; the edit form must still offer it.
    await tester.tap(find.byTooltip('Break options').at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Respite Schedule'), findsOneWidget);
    expect(find.text('Weekend Support Afternoon'), findsWidgets);

    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();
    expect(respiteStore.byId('seed_upcoming_2')?.breakType,
        'Weekend Support Afternoon');
    expect(find.text('Upcoming (3)'), findsOneWidget);

    // The first seeded break has notes; clearing them removes the notes.
    await tester.tap(find.byTooltip('Break options').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('respite-notes-field')), '   ');
    await tester.tap(find.text('Save Changes'));
    await tester.pumpAndSettle();
    expect(respiteStore.byId('seed_upcoming_1')?.notes, isNull);
  });

  testWidgets('AddRespiteScreen can be opened directly with prefilled values',
      (tester) async {
    useTallSurface(tester);
    final session = RespiteSession(
      id: 'direct',
      breakType: 'Overnight Relief',
      date: DateTime.now().add(const Duration(days: 1)),
      startHour: 21,
      startMinute: 15,
      notes: 'Call before bedtime',
    );
    await tester.pumpWidget(
      MaterialApp(home: AddRespiteScreen(initialSchedule: session)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Edit Respite Schedule'), findsOneWidget);
    expect(find.text('Overnight Relief'), findsOneWidget);
    expect(find.text('9:15 PM'), findsOneWidget);
    expect(find.text('Call before bedtime'), findsOneWidget);
  });
}
