import 'package:flutter_test/flutter_test.dart';

import 'package:caregiver_care/app.dart';

void main() {
  testWidgets('CaregiverCare app shell renders the home screen', (
    tester,
  ) async {
    await tester.pumpWidget(const CaregiverCareApp());

    expect(find.text('CaregiverCare'), findsOneWidget);
  });
}
