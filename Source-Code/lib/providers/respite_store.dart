import 'package:material_ui/material_ui.dart';

import '../models/respite_session.dart';
import '../services/local_store.dart';
import '../utils/formatters.dart';
import '../utils/id.dart';

/// Offline store for scheduled respite breaks.
///
/// Sessions are kept in Upcoming, Completed and Cancelled groups and every
/// change is persisted immediately so the dashboard survives restarts.
class RespiteStore with ChangeNotifier {
  static const String _storageKey = 'respite.sessions';

  LocalStore? _store;
  final List<RespiteSession> _sessions = [];

  List<RespiteSession> get sessions => List.unmodifiable(_sessions);

  /// Loads persisted sessions, or seeds a few sample breaks on first launch.
  void hydrate(LocalStore store) {
    _store = store;
    _sessions.clear();
    if (!store.hasKey(_storageKey)) {
      _sessions.addAll(_seedSessions(DateTime.now()));
      _persist();
    } else {
      for (final json in store.getJsonList(_storageKey)) {
        final session = RespiteSession.fromJson(json);
        if (session != null) _sessions.add(session);
      }
    }
    notifyListeners();
  }

  /// Upcoming sessions, soonest first.
  List<RespiteSession> get upcoming {
    final list = _sessions
        .where((session) => session.status == RespiteStatus.upcoming)
        .toList();
    list.sort((a, b) => a.startsAt.compareTo(b.startsAt));
    return list;
  }

  /// Completed sessions, most recent first.
  List<RespiteSession> get completed {
    final list = _sessions
        .where((session) => session.status == RespiteStatus.completed)
        .toList();
    list.sort((a, b) => b.startsAt.compareTo(a.startsAt));
    return list;
  }

  /// Cancelled sessions, most recent first.
  List<RespiteSession> get cancelled {
    final list = _sessions
        .where((session) => session.status == RespiteStatus.cancelled)
        .toList();
    list.sort((a, b) => b.startsAt.compareTo(a.startsAt));
    return list;
  }

  /// The next upcoming break whose start time is still in the future.
  RespiteSession? get nextUpcoming {
    final now = DateTime.now();
    for (final session in upcoming) {
      if (session.startsAt.isAfter(now)) return session;
    }
    return null;
  }

  RespiteSession? byId(String id) {
    for (final session in _sessions) {
      if (session.id == id) return session;
    }
    return null;
  }

  /// Schedules a new upcoming break.
  RespiteSession addSession({
    required String breakType,
    required DateTime date,
    required int startHour,
    required int startMinute,
    String? notes,
  }) {
    final session = RespiteSession(
      id: newId('respite_'),
      breakType: breakType,
      date: dateOnly(date),
      startHour: startHour,
      startMinute: startMinute,
      notes: _cleanNotes(notes),
    );
    _sessions.insert(0, session);
    _commit();
    return session;
  }

  /// Applies edited details to an existing break, keeping its status.
  void updateSession(
    String id, {
    required String breakType,
    required DateTime date,
    required int startHour,
    required int startMinute,
    String? notes,
  }) {
    final index = _indexOf(id);
    if (index == -1) return;
    _sessions[index] = _sessions[index].copyWith(
      breakType: breakType,
      date: dateOnly(date),
      startHour: startHour,
      startMinute: startMinute,
      notes: _cleanNotes(notes),
      clearNotes: _cleanNotes(notes) == null,
    );
    _commit();
  }

  void setStatus(String id, RespiteStatus status) {
    final index = _indexOf(id);
    if (index == -1) return;
    _sessions[index] = _sessions[index].copyWith(status: status);
    _commit();
  }

  void deleteSession(String id) {
    final index = _indexOf(id);
    if (index == -1) return;
    _sessions.removeAt(index);
    _commit();
  }

  /// Removes all sessions (used when clearing local data).
  void clearAll() {
    _sessions.clear();
    _commit();
  }

  int _indexOf(String id) =>
      _sessions.indexWhere((session) => session.id == id);

  static String? _cleanNotes(String? value) {
    final trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  void _commit() {
    _persist();
    notifyListeners();
  }

  void _persist() {
    _store?.setJsonList(
      _storageKey,
      [for (final session in _sessions) session.toJson()],
    );
  }

  /// Sample breaks shown on first launch so every tab has something to show.
  static List<RespiteSession> _seedSessions(DateTime now) {
    final today = dateOnly(now);
    return [
      RespiteSession(
        id: 'seed_upcoming_1',
        breakType: 'In-Home Relief Care',
        date: today.add(const Duration(days: 1)),
        startHour: 10,
        startMinute: 0,
        provider: 'Maya Lin, Certified Aide',
        notes: 'Morning medication is in the weekly organizer.',
      ),
      RespiteSession(
        id: 'seed_upcoming_2',
        breakType: 'Weekend Support Afternoon',
        date: today.add(const Duration(days: 3)),
        startHour: 14,
        startMinute: 0,
        provider: 'CareCircle Local Team',
      ),
      RespiteSession(
        id: 'seed_upcoming_3',
        breakType: 'Evening Walk & Companionship',
        date: today.add(const Duration(days: 5)),
        startHour: 17,
        startMinute: 0,
        provider: 'Daniel Brooks, Companion',
        location: 'Neighborhood Park',
      ),
      RespiteSession(
        id: 'seed_completed_1',
        breakType: 'Morning Coffee Break Relief',
        date: today.subtract(const Duration(days: 2)),
        startHour: 9,
        startMinute: 30,
        status: RespiteStatus.completed,
        provider: 'Maya Lin, Certified Aide',
      ),
      RespiteSession(
        id: 'seed_completed_2',
        breakType: 'Day Center Social Session',
        date: today.subtract(const Duration(days: 5)),
        startHour: 10,
        startMinute: 0,
        status: RespiteStatus.completed,
        provider: 'Sunnyvale Senior Center',
        location: 'Community Center',
      ),
      RespiteSession(
        id: 'seed_cancelled_1',
        breakType: 'Holiday Afternoon Cover',
        date: today.subtract(const Duration(days: 4)),
        startHour: 13,
        startMinute: 0,
        status: RespiteStatus.cancelled,
        provider: 'CareCircle Local Team',
      ),
    ];
  }
}

/// Shared respite store instance used across the app.
final RespiteStore respiteStore = RespiteStore();
