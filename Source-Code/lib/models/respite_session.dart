/// Lifecycle of a scheduled respite break.
enum RespiteStatus { upcoming, completed, cancelled }

/// A caregiver's scheduled break from caregiving duties.
///
/// Stored as plain JSON in on-device preferences so the respite dashboard
/// works fully offline.
class RespiteSession {
  const RespiteSession({
    required this.id,
    required this.breakType,
    required this.date,
    required this.startHour,
    required this.startMinute,
    this.status = RespiteStatus.upcoming,
    this.notes,
    this.provider = 'Self-arranged',
    this.location = 'Home',
  });

  final String id;
  final String breakType;

  /// Calendar day of the break (time component is ignored).
  final DateTime date;
  final int startHour;
  final int startMinute;
  final RespiteStatus status;
  final String? notes;
  final String provider;
  final String location;

  /// The exact local moment the break begins.
  DateTime get startsAt =>
      DateTime(date.year, date.month, date.day, startHour, startMinute);

  String get statusLabel => switch (status) {
        RespiteStatus.upcoming => 'Upcoming',
        RespiteStatus.completed => 'Completed',
        RespiteStatus.cancelled => 'Cancelled',
      };

  RespiteSession copyWith({
    String? breakType,
    DateTime? date,
    int? startHour,
    int? startMinute,
    RespiteStatus? status,
    String? notes,
    bool clearNotes = false,
    String? provider,
    String? location,
  }) {
    return RespiteSession(
      id: id,
      breakType: breakType ?? this.breakType,
      date: date ?? this.date,
      startHour: startHour ?? this.startHour,
      startMinute: startMinute ?? this.startMinute,
      status: status ?? this.status,
      notes: clearNotes ? null : (notes ?? this.notes),
      provider: provider ?? this.provider,
      location: location ?? this.location,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'breakType': breakType,
        'date': DateTime(date.year, date.month, date.day).toIso8601String(),
        'startHour': startHour,
        'startMinute': startMinute,
        'status': status.name,
        'notes': notes,
        'provider': provider,
        'location': location,
      };

  static RespiteSession? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final breakType = json['breakType'];
    final date = DateTime.tryParse(json['date'] as String? ?? '');
    final startHour = json['startHour'];
    final startMinute = json['startMinute'];
    if (id is! String ||
        breakType is! String ||
        date == null ||
        startHour is! int ||
        startMinute is! int) {
      return null;
    }

    final statusName = json['status'] as String?;
    final status = RespiteStatus.values.firstWhere(
      (value) => value.name == statusName,
      orElse: () => RespiteStatus.upcoming,
    );

    return RespiteSession(
      id: id,
      breakType: breakType,
      date: DateTime(date.year, date.month, date.day),
      startHour: startHour.clamp(0, 23),
      startMinute: startMinute.clamp(0, 59),
      status: status,
      notes: json['notes'] as String?,
      provider: json['provider'] as String? ?? 'Self-arranged',
      location: json['location'] as String? ?? 'Home',
    );
  }
}

/// Draft values returned by the add/edit respite form.
class RespiteDraft {
  const RespiteDraft({
    required this.date,
    required this.startHour,
    required this.startMinute,
    required this.breakType,
    this.notes,
  });

  final DateTime date;
  final int startHour;
  final int startMinute;
  final String breakType;
  final String? notes;
}
