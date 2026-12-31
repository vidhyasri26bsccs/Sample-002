import 'package:material_ui/material_ui.dart';

import 'providers/app_settings.dart';
import 'screens/welcome_screen.dart';
import 'theme/app_theme.dart';

class CaregiverCareApp extends StatelessWidget {
  const CaregiverCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appSettings,
      builder: (context, child) {
        return MaterialApp(
          title: 'CaregiverCare',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: appSettings.themeMode,
          home: const WelcomeScreen(),
        );
      },
    );
  }
}
