import 'package:caregiver_care/app.dart';
import 'package:caregiver_care/screens/main_navigation_screen.dart';
import 'package:caregiver_care/screens/welcome_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  setUp(() async {
    await resetAppData();
  });

  testWidgets('Welcome screen shows the CaregiverCare name and tagline', (
    tester,
  ) async {
    await tester.pumpWidget(const CaregiverCareApp());

    expect(find.text('CaregiverCare'), findsOneWidget);
    expect(find.text('Care for others, Care for yourself'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
  });

  testWidgets('Get Started opens the five-destination navigation shell', (
    tester,
  ) async {
    // Phone-sized viewport so the compact bottom NavigationBar is used.
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CaregiverCareApp());

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.byType(MainNavigationScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);

    for (final label in ['Home', 'Respite', 'Tasks', 'Community', 'Profile']) {
      expect(find.text(label), findsWidgets, reason: 'missing nav $label');
    }
  });

  testWidgets('Wide layouts use a NavigationRail instead of bottom navigation', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: MainNavigationScreen()));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('Navigation switches between all five screens', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: MainNavigationScreen()));

    // Home dashboard.
    expect(find.textContaining('Here is a calm overview'), findsOneWidget);

    await tester.tap(find.text('Respite'));
    await tester.pumpAndSettle();
    expect(find.text('Add Break'), findsOneWidget);

    await tester.tap(find.text('Tasks'));
    await tester.pumpAndSettle();
    expect(find.text('Add Task'), findsOneWidget);

    await tester.tap(find.text('Community'));
    await tester.pumpAndSettle();
    expect(find.text('Create a post'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profile details'), findsOneWidget);
  });

  testWidgets('WelcomeScreen widget can be pumped on its own', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: WelcomeScreen()));
    expect(find.text('Get Started'), findsOneWidget);
  });
}
