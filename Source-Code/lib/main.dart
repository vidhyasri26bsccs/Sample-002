import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'providers/app_data.dart';
import 'services/respite_reminder_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load saved settings, respite breaks, tasks, community posts and
  // wellbeing reflections from on-device storage before the first frame.
  await bootstrapAppData();

  // Prepare local notifications for upcoming respite breaks. This is a soft
  // failure on platforms where notifications are not available.
  await respiteReminders.initialize();

  runApp(const CaregiverCareApp());
}
