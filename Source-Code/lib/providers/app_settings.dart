import 'package:material_ui/material_ui.dart';

/// Application-wide settings shared by the root MaterialApp and the
/// profile screen.
class AppSettings with ChangeNotifier {
  String displayName = 'Caregiver';
  ThemeMode themeMode = ThemeMode.system;

  bool medicationReminders = true;
  bool communityNotifications = false;
  bool respiteReminders = true;

  bool shareProfileInCommunity = false;
  bool showCareSchedule = false;

  void updateDisplayName(String name) {
    displayName = name;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    themeMode = mode;
    notifyListeners();
  }

  void setMedicationReminders(bool value) {
    medicationReminders = value;
    notifyListeners();
  }

  void setCommunityNotifications(bool value) {
    communityNotifications = value;
    notifyListeners();
  }

  void setRespiteReminders(bool value) {
    respiteReminders = value;
    notifyListeners();
  }

  void setShareProfileInCommunity(bool value) {
    shareProfileInCommunity = value;
    notifyListeners();
  }

  void setShowCareSchedule(bool value) {
    showCareSchedule = value;
    notifyListeners();
  }
}

/// Shared settings instance used across the app.
final AppSettings appSettings = AppSettings();
