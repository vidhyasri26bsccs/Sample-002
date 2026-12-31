import 'package:material_ui/material_ui.dart';

import '../services/local_store.dart';

/// Application-wide settings shared by the root MaterialApp, the profile
/// screen and the respite reminder preferences.
///
/// Every value is persisted on-device through [LocalStore], so preferences
/// survive app restarts and work completely offline.
class AppSettings with ChangeNotifier {
  static const String _displayNameKey = 'settings.displayName';
  static const String _themeModeKey = 'settings.themeMode';
  static const String _medicationRemindersKey = 'settings.medicationReminders';
  static const String _communityNotificationsKey =
      'settings.communityNotifications';
  static const String _respiteRemindersKey = 'settings.respiteReminders';
  static const String _reminderLeadKey = 'settings.reminderLeadMinutes';
  static const String _reminderSoundKey = 'settings.reminderSound';
  static const String _reminderVibrationKey = 'settings.reminderVibration';
  static const String _shareProfileKey = 'settings.shareProfileInCommunity';
  static const String _showCareScheduleKey = 'settings.showCareSchedule';

  /// Reminder lead-time choices, in minutes before the break starts.
  static const List<int> reminderLeadOptions = [15, 30, 60, 1440];

  LocalStore? _store;

  String displayName = 'Alex';
  ThemeMode themeMode = ThemeMode.system;

  bool medicationReminders = true;
  bool communityNotifications = false;
  bool respiteReminders = true;

  /// How many minutes before an upcoming respite break to send a reminder.
  int reminderLeadMinutes = 30;
  bool reminderSound = true;
  bool reminderVibration = true;

  bool shareProfileInCommunity = false;
  bool showCareSchedule = false;

  /// Loads persisted settings. Missing keys fall back to defaults.
  void hydrate(LocalStore store) {
    _store = store;
    final name = store.getString(_displayNameKey)?.trim();
    displayName = (name == null || name.isEmpty) ? 'Alex' : name;
    themeMode = _themeModeFromName(store.getString(_themeModeKey));
    medicationReminders = store.getBool(_medicationRemindersKey) ?? true;
    communityNotifications =
        store.getBool(_communityNotificationsKey) ?? false;
    respiteReminders = store.getBool(_respiteRemindersKey) ?? true;
    final lead = store.getInt(_reminderLeadKey) ?? 30;
    reminderLeadMinutes =
        reminderLeadOptions.contains(lead) ? lead : 30;
    reminderSound = store.getBool(_reminderSoundKey) ?? true;
    reminderVibration = store.getBool(_reminderVibrationKey) ?? true;
    shareProfileInCommunity = store.getBool(_shareProfileKey) ?? false;
    showCareSchedule = store.getBool(_showCareScheduleKey) ?? false;
    notifyListeners();
  }

  static ThemeMode _themeModeFromName(String? name) {
    return switch (name) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  void updateDisplayName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    displayName = trimmed;
    _store?.setString(_displayNameKey, trimmed);
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    if (themeMode == mode) return;
    themeMode = mode;
    _store?.setString(_themeModeKey, mode.name);
    notifyListeners();
  }

  void setMedicationReminders(bool value) {
    medicationReminders = value;
    _store?.setBool(_medicationRemindersKey, value);
    notifyListeners();
  }

  void setCommunityNotifications(bool value) {
    communityNotifications = value;
    _store?.setBool(_communityNotificationsKey, value);
    notifyListeners();
  }

  void setRespiteReminders(bool value) {
    respiteReminders = value;
    _store?.setBool(_respiteRemindersKey, value);
    notifyListeners();
  }

  void setReminderLeadMinutes(int minutes) {
    if (!reminderLeadOptions.contains(minutes)) return;
    reminderLeadMinutes = minutes;
    _store?.setInt(_reminderLeadKey, minutes);
    notifyListeners();
  }

  void setReminderSound(bool value) {
    reminderSound = value;
    _store?.setBool(_reminderSoundKey, value);
    notifyListeners();
  }

  void setReminderVibration(bool value) {
    reminderVibration = value;
    _store?.setBool(_reminderVibrationKey, value);
    notifyListeners();
  }

  void setShareProfileInCommunity(bool value) {
    shareProfileInCommunity = value;
    _store?.setBool(_shareProfileKey, value);
    notifyListeners();
  }

  void setShowCareSchedule(bool value) {
    showCareSchedule = value;
    _store?.setBool(_showCareScheduleKey, value);
    notifyListeners();
  }
}

/// Shared settings instance used across the app.
final AppSettings appSettings = AppSettings();
