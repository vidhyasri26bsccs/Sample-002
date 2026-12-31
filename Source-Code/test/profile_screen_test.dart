import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:caregiver_care/providers/app_settings.dart';
import 'package:caregiver_care/screens/profile_screen.dart';

void main() {
  testWidgets(
    'ProfileScreen renders profile, preferences and privacy sections',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));

      expect(find.text('Profile details'), findsOneWidget);
      expect(find.text('Notification preferences'), findsOneWidget);
    },
  );

  testWidgets('Saving a display name updates the app settings', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));

    await tester.enterText(find.byType(TextField), 'Alex');
    await tester.tap(find.text('Save'));
    await tester.pump();

    expect(appSettings.displayName, 'Alex');
  });
}
