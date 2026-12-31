import 'package:caregiver_care/providers/app_data.dart';
import 'package:caregiver_care/providers/app_settings.dart';
import 'package:caregiver_care/screens/profile_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  setUp(() async {
    await resetAppData();
  });

  testWidgets(
    'ProfileScreen renders profile, preferences, theme and privacy sections',
    (tester) async {
      useTallSurface(tester);
      await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Profile details'), findsOneWidget);
      expect(find.text('Notification preferences'), findsOneWidget);
      expect(find.text('Theme'), findsOneWidget);
      expect(find.text('Privacy'), findsOneWidget);
    },
  );

  testWidgets('Saving a display name updates and persists the app settings', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));

    await tester.enterText(find.byType(TextField), 'Priya');
    await tester.tap(find.text('Save'));
    await tester.pump();

    expect(appSettings.displayName, 'Priya');

    await bootstrapAppData();
    expect(appSettings.displayName, 'Priya');
  });

  testWidgets('Empty display name shows validation and keeps the old name', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));

    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.text('Save'));
    await tester.pump();

    expect(find.text('Display name cannot be empty.'), findsOneWidget);
    expect(appSettings.displayName, 'Alex');
  });

  testWidgets('Theme selection, notifications and privacy toggles persist', (
    tester,
  ) async {
    useTallSurface(tester);
    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));

    await tester.tap(find.text('Dark'));
    await tester.pump();
    expect(appSettings.themeMode, ThemeMode.dark);

    final switches = find.byType(SwitchListTile);
    // Medication reminders, community notifications, respite reminders,
    // share profile, show care schedule.
    expect(switches, findsNWidgets(5));

    await tester.tap(switches.at(1)); // community notifications
    await tester.pump();
    expect(appSettings.communityNotifications, isTrue);

    await tester.tap(switches.at(3)); // share profile in community
    await tester.pump();
    expect(appSettings.shareProfileInCommunity, isTrue);

    await bootstrapAppData();
    expect(appSettings.themeMode, ThemeMode.dark);
    expect(appSettings.communityNotifications, isTrue);
    expect(appSettings.shareProfileInCommunity, isTrue);
    expect(appSettings.medicationReminders, isTrue);
  });

  testWidgets('Theme changes apply to the root app immediately', (tester) async {
    useTallSurface(tester);
    await tester.pumpWidget(
      ListenableBuilder(
        listenable: appSettings,
        builder: (context, _) => MaterialApp(
          key: const Key('root'),
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          themeMode: appSettings.themeMode,
          home: const ProfileScreen(),
        ),
      ),
    );

    await tester.tap(find.text('Light'));
    await tester.pump();
    expect(appSettings.themeMode, ThemeMode.light);
    final materialApp = tester.widget<MaterialApp>(
      find.byKey(const Key('root')),
    );
    expect(materialApp.themeMode, ThemeMode.light);
  });
}
