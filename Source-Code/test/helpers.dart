import 'package:caregiver_care/providers/app_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Resets the mocked on-device preferences and re-hydrates every store from
/// scratch, giving each test a clean first-launch state.
Future<void> resetAppData([Map<String, Object> values = const {}]) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues(Map<String, Object>.of(values));
  await bootstrapAppData();
}

/// Gives the test a phone-width but tall surface so forms, sheets and lists
/// can be exercised without fragile scrolling.
void useTallSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(900, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
