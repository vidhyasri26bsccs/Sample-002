import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:caregiver_care/screens/community_screen.dart';

void main() {
  testWidgets('CommunityScreen requires title and description', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CommunityScreen()));

    await tester.tap(find.text('Add post'));
    await tester.pump();

    expect(find.text('Title is required.'), findsOneWidget);
  });

  testWidgets('CommunityScreen creates and shows a new post', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CommunityScreen()));

    await tester.enterText(find.byType(TextField).at(0), 'My new post');
    await tester.enterText(
      find.byType(TextField).at(1),
      'A brand new community post',
    );
    await tester.tap(find.text('Add post'));
    await tester.pump();

    expect(find.text('My new post'), findsWidgets);
    expect(find.text('A brand new community post'), findsOneWidget);
  });
}
