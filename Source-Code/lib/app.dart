import 'package:material_ui/material_ui.dart';

import 'screens/main_navigation_screen.dart';
import 'theme/app_theme.dart';

class CaregiverCareApp extends StatelessWidget {
  const CaregiverCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CaregiverCare',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const MainNavigationScreen(),
    );
  }
}
