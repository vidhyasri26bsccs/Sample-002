import 'package:caregiver_care/screens/guided_breathing_screen.dart';
import 'package:caregiver_care/screens/relaxation_library_screen.dart';
import 'package:caregiver_care/screens/relaxation_timer_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  group('Relaxation library', () {
    testWidgets('lists activities with icons and durations', (tester) async {
      useTallSurface(tester);
      await tester.pumpWidget(
        const MaterialApp(home: RelaxationLibraryScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Relaxation Library'), findsOneWidget);
      for (final title in [
        'Guided Breathing',
        'Mindfulness Reset',
        'Positive Reflection',
        'Short Relaxation Break',
        'Gentle Stretch',
        'Quiet Listening Pause',
      ]) {
        expect(find.text(title), findsOneWidget, reason: 'missing $title');
      }
      expect(find.text('3 min'), findsOneWidget);
      expect(find.text('10 min'), findsOneWidget);
      expect(find.text('4 min'), findsNWidgets(2));
      expect(find.text('5 min'), findsNWidgets(2));
      expect(find.byIcon(Icons.air_rounded), findsOneWidget);
      expect(find.byIcon(Icons.headphones_outlined), findsOneWidget);
    });

    testWidgets('Guided Breathing opens the breathing exercise', (
      tester,
    ) async {
      useTallSurface(tester);
      await tester.pumpWidget(
        const MaterialApp(home: RelaxationLibraryScreen()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Guided Breathing'));
      await tester.pumpAndSettle();
      expect(find.byType(GuidedBreathingScreen), findsOneWidget);
      expect(find.text('Ready when you are'), findsOneWidget);
    });

    testWidgets('Activity steps sheet launches the timer with its duration', (
      tester,
    ) async {
      useTallSurface(tester);
      await tester.pumpWidget(
        const MaterialApp(home: RelaxationLibraryScreen()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Mindfulness Reset'));
      await tester.pumpAndSettle();
      // The subtitle appears on both the library card and the steps sheet.
      expect(find.text('Ground yourself in the present moment.'),
          findsNWidgets(2));
      expect(
        find.text('Sit comfortably and relax your jaw and shoulders.'),
        findsOneWidget,
      );
      expect(find.text('Start 5 min timer'), findsOneWidget);

      await tester.tap(find.text('Start 5 min timer'));
      await tester.pumpAndSettle();

      expect(find.byType(RelaxationTimerScreen), findsOneWidget);
      expect(find.text('05:00'), findsOneWidget);
      final chip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, '5 min'),
      );
      expect(chip.selected, isTrue);
    });

    testWidgets('Done closes the steps sheet without starting a timer', (
      tester,
    ) async {
      useTallSurface(tester);
      await tester.pumpWidget(
        const MaterialApp(home: RelaxationLibraryScreen()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Quiet Listening Pause'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.byType(RelaxationTimerScreen), findsNothing);
      expect(find.text('Relaxation Library'), findsOneWidget);
    });
  });

  group('Relaxation timer', () {
    testWidgets('starts from the requested duration and supports presets', (
      tester,
    ) async {
      useTallSurface(tester);
      await tester.pumpWidget(
        const MaterialApp(home: RelaxationTimerScreen(initialMinutes: 7)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Relaxation Timer'), findsOneWidget);
      expect(find.text('07:00'), findsOneWidget);
      expect(find.text('Ready for a break'), findsOneWidget);
      // Slider is bounded to 1–30 minutes.
      final slider = tester.widget<Slider>(find.byType(Slider));
      expect(slider.min, 1);
      expect(slider.max, 30);
      expect(slider.value, 7);

      for (final preset in ['3 min', '5 min', '10 min', '15 min']) {
        expect(find.text(preset), findsOneWidget);
      }

      await tester.tap(find.widgetWithText(ChoiceChip, '10 min'));
      await tester.pump();
      expect(find.text('10:00'), findsOneWidget);
      expect(find.text('Start'), findsOneWidget);
      expect(find.text('Reset'), findsNothing);
    });

    testWidgets('start, pause, resume, reset and completion message', (
      tester,
    ) async {
      useTallSurface(tester);
      await tester.pumpWidget(
        const MaterialApp(home: RelaxationTimerScreen(initialMinutes: 1)),
      );
      await tester.pumpAndSettle();
      expect(find.text('01:00'), findsOneWidget);

      await tester.tap(find.text('Start'));
      await tester.pump();
      expect(find.text('Pause'), findsOneWidget);
      expect(find.text('Reset'), findsOneWidget);
      expect(find.text('Take a quiet breath'), findsOneWidget);

      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(find.text('00:30'), findsOneWidget);

      await tester.tap(find.text('Pause'));
      await tester.pump();
      expect(find.text('Paused'), findsOneWidget);
      expect(find.text('Resume'), findsOneWidget);

      // While paused the countdown does not move.
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(find.text('00:30'), findsOneWidget);

      await tester.tap(find.text('Resume'));
      await tester.pump();
      expect(find.text('Pause'), findsOneWidget);
      expect(find.text('Take a quiet breath'), findsOneWidget);

      // Run out the remaining 30 seconds.
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      await tester.pump();

      expect(find.text('00:00'), findsOneWidget);
      expect(find.text('Complete'), findsOneWidget);
      expect(
        find.text(
          'Your break is complete. Thank you for taking a gentle moment for yourself.',
        ),
        findsOneWidget,
      );
      expect(find.text('Start Again'), findsOneWidget);
      expect(find.text('Pause'), findsNothing);

      // Start Again restarts from the full duration, and Reset stops it.
      await tester.tap(find.text('Start Again'));
      await tester.pump();
      expect(find.text('Pause'), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('00:58'), findsOneWidget);
      await tester.tap(find.text('Reset'));
      await tester.pump();
      expect(find.text('01:00'), findsOneWidget);
      expect(find.text('Start'), findsOneWidget);
      expect(find.text('Complete'), findsNothing);
    });
  });

  group('Guided breathing', () {
    testWidgets('pace selection, instructions and start/pause/stop controls', (
      tester,
    ) async {
      useTallSurface(tester);
      await tester.pumpWidget(
        const MaterialApp(home: GuidedBreathingScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Guided Breathing'), findsOneWidget);
      expect(find.text('Ready when you are'), findsOneWidget);
      expect(find.text('Choose a comfortable pace and tap Start.'),
          findsOneWidget);
      expect(find.text('Gentle 4–4–4'), findsOneWidget);
      expect(find.text('Calm 4–2–6'), findsOneWidget);
      expect(find.text('Easy 4–0–4'), findsOneWidget);
      expect(find.text('Start'), findsOneWidget);
      expect(find.text('Stop'), findsNothing);

      await tester.tap(find.text('Calm 4–2–6'));
      await tester.pump();
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Calm 4–2–6'))
            .selected,
        isTrue,
      );

      await tester.tap(find.text('Start'));
      await tester.pump();
      expect(find.text('Breathe in slowly…'), findsOneWidget);
      expect(find.text('Pause'), findsOneWidget);
      expect(find.text('Stop'), findsOneWidget);
      expect(find.text('Cycles completed: 0'), findsOneWidget);

      // Inhale for 4 seconds, hold for 2, exhale for 6 -> one full cycle.
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(find.text('Hold gently…'), findsOneWidget);

      for (var i = 0; i < 2; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(find.text('Breathe out softly…'), findsOneWidget);

      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(find.text('Cycles completed: 1'), findsOneWidget);
      expect(find.text('Breathe in slowly…'), findsOneWidget);

      await tester.tap(find.text('Pause'));
      await tester.pump();
      expect(find.text('Paused'), findsOneWidget);
      expect(find.text('Resume'), findsOneWidget);
      expect(find.text('Stop'), findsOneWidget);

      await tester.tap(find.text('Resume'));
      await tester.pump();
      expect(find.text('Pause'), findsOneWidget);
      expect(find.textContaining('Breathe'), findsWidgets);

      await tester.tap(find.text('Stop'));
      await tester.pumpAndSettle();
      expect(find.text('Ready when you are'), findsOneWidget);
      expect(find.text('Start'), findsOneWidget);
      expect(find.text('Stop'), findsNothing);
      expect(find.text('Choose a comfortable pace and tap Start.'),
          findsOneWidget);
    });

    testWidgets('pace choices lock while a session is running', (tester) async {
      useTallSurface(tester);
      await tester.pumpWidget(
        const MaterialApp(home: GuidedBreathingScreen()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Start'));
      await tester.pump();
      final chip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, 'Easy 4–0–4'),
      );
      expect(chip.onSelected, isNull);

      await tester.tap(find.text('Stop'));
      await tester.pumpAndSettle();
      final unlocked = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, 'Easy 4–0–4'),
      );
      expect(unlocked.onSelected, isNotNull);
    });
  });
}
