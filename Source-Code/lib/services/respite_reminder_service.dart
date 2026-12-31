import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/respite_session.dart';
import '../providers/app_settings.dart';
import '../providers/respite_store.dart';
import '../utils/formatters.dart';

/// Schedules on-device local notifications for upcoming respite breaks.
///
/// Reminders follow the lead time, sound and vibration preferences saved in
/// [appSettings]. Whenever respite sessions or those preferences change, the
/// pending notifications are rebuilt so edits and deletions take effect
/// immediately. All scheduling happens locally; no network is involved.
class RespiteReminderService {
  RespiteReminderService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const String _channelId = 'respite_reminders';
  static const String _channelName = 'Respite reminders';
  static const String _channelDescription =
      'Gentle reminders before your scheduled respite breaks.';

  final FlutterLocalNotificationsPlugin _plugin;

  bool _initialized = false;
  bool _scheduling = false;
  bool _rescheduleRequested = false;
  String? _lastSignature;
  int _scheduledCount = 0;

  /// Whether system notifications can be scheduled on this platform.
  bool get isSupported => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  /// Whether notification scheduling has been initialised successfully.
  bool get isInitialized => _initialized;

  /// Number of reminders currently scheduled with the operating system.
  int get scheduledCount => _scheduledCount;

  /// Initialises the notification plugin and registers listeners so future
  /// changes to respite sessions or reminder preferences reschedule
  /// notifications automatically.
  Future<void> initialize() async {
    if (!isSupported || _initialized) return;
    try {
      tz_data.initializeTimeZones();
      const settings = InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_care'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      );
      await _plugin.initialize(settings: settings);
      _initialized = true;
      appSettings.addListener(_onSourcesChanged);
      respiteStore.addListener(_onSourcesChanged);
      await _reschedule();
    } catch (error) {
      // Reminders are a helpful extra: the rest of the app keeps working even
      // if notifications are unavailable on this device.
      debugPrint('Respite reminders unavailable: $error');
      _initialized = false;
    }
  }

  /// Asks the operating system for permission to show notifications.
  ///
  /// Call this from a user action such as enabling reminders in settings.
  Future<bool> requestPermission() async {
    if (!isSupported) return false;
    try {
      if (!_initialized) await initialize();
      if (!_initialized) return false;
      if (Platform.isAndroid) {
        final android = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        final granted = await android?.requestNotificationsPermission();
        return granted ?? false;
      }
      if (Platform.isIOS) {
        final ios = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        final granted = await ios?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? false;
      }
    } catch (error) {
      debugPrint('Could not request notification permission: $error');
    }
    return false;
  }

  /// Re-reads preferences and reschedules reminders if anything relevant
  /// changed. Safe to call at any time; it is a no-op when the app is not
  /// running on a supported platform or nothing changed.
  Future<void> refresh() => _reschedule();

  void _onSourcesChanged() {
    unawaited(_reschedule());
  }

  String _signature() {
    final sessions = respiteStore.upcoming
        .map(
          (session) =>
              '${session.id}:${session.date.toIso8601String()}:'
              '${session.startHour}:${session.startMinute}',
        )
        .join('|');
    return '${appSettings.respiteReminders}|'
        '${appSettings.reminderLeadMinutes}|'
        '${appSettings.reminderSound}|'
        '${appSettings.reminderVibration}|$sessions';
  }

  Future<void> _reschedule() async {
    if (!_initialized) return;
    if (_scheduling) {
      _rescheduleRequested = true;
      return;
    }
    _scheduling = true;
    try {
      do {
        _rescheduleRequested = false;
        final signature = _signature();
        if (signature == _lastSignature) continue;
        _lastSignature = signature;

        await _plugin.cancelAllPendingNotifications();
        _scheduledCount = 0;

        if (!appSettings.respiteReminders) continue;

        final now = DateTime.now();
        final lead = Duration(minutes: appSettings.reminderLeadMinutes);
        for (final session in respiteStore.upcoming) {
          final remindAt = session.startsAt.subtract(lead);
          if (!remindAt.isAfter(now)) continue;
          await _plugin.zonedSchedule(
            id: notificationIdFor(session.id),
            title: 'Respite break coming up',
            body: reminderBodyFor(session, appSettings.reminderLeadMinutes),
            // Scheduling the UTC instant keeps reminders accurate in every
            // time zone, including daylight-saving changes.
            scheduledDate: tz.TZDateTime.from(remindAt.toUtc(), tz.UTC),
            notificationDetails: NotificationDetails(
              android: AndroidNotificationDetails(
                _channelId,
                _channelName,
                channelDescription: _channelDescription,
                importance: Importance.high,
                priority: Priority.high,
                playSound: appSettings.reminderSound,
                enableVibration: appSettings.reminderVibration,
                icon: 'ic_stat_care',
              ),
            ),
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            payload: session.id,
          );
          _scheduledCount++;
        }
      } while (_rescheduleRequested);
    } catch (error) {
      debugPrint('Could not schedule respite reminders: $error');
    } finally {
      _scheduling = false;
    }
  }

  /// Stable, positive notification id derived from a respite session id.
  static int notificationIdFor(String sessionId) =>
      sessionId.hashCode & 0x7fffffff;

  /// Reminder text shown in the notification body.
  static String reminderBodyFor(RespiteSession session, int leadMinutes) {
    final when =
        '${formatDate(session.date)} at ${formatClock(session.startHour, session.startMinute)}';
    final leadLabel = formatLeadTime(leadMinutes).replaceFirst(' before', '');
    return '${session.breakType} starts in $leadLabel ($when).';
  }
}

/// Shared reminder service instance used across the app.
final RespiteReminderService respiteReminders = RespiteReminderService();
