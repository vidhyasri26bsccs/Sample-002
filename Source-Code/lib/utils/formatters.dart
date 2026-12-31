/// Small, dependency-free formatting helpers used across CaregiverCare.
///
/// Keeping these pure Dart makes them easy to reuse in models, providers and
/// widgets, and simple to unit test.
library;

const List<String> _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const List<String> _monthNamesLong = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const List<String> _weekdayNames = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

/// Strips the time component so only the calendar day remains.
DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

/// Returns `true` when both values fall on the same calendar day.
bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// `Dec 31, 2026`
String formatDate(DateTime date) =>
    '${_monthNames[date.month - 1]} ${date.day}, ${date.year}';

/// `Thu, Dec 31 · 10:00 AM`
String formatDateWithWeekday(DateTime date, {int? hour, int? minute}) {
  final weekday = _weekdayNames[date.weekday - 1];
  final base = '$weekday, ${formatDate(date)}';
  if (hour == null || minute == null) return base;
  return '$base · ${formatClock(hour, minute)}';
}

/// `December 31, 2026 at 9:05 PM`
String formatDateTimeLong(DateTime date) =>
    '${_monthNamesLong[date.month - 1]} ${date.day}, ${date.year} '
    'at ${formatClock(date.hour, date.minute)}';

/// `10:00 AM` / `12:00 AM` / `11:59 PM`
String formatClock(int hour, int minute) {
  final normalizedHour = hour % 24;
  final period = normalizedHour >= 12 ? 'PM' : 'AM';
  final twelveHour = normalizedHour % 12 == 0 ? 12 : normalizedHour % 12;
  final paddedMinute = minute.toString().padLeft(2, '0');
  return '$twelveHour:$paddedMinute $period';
}

/// A calming, time-of-day greeting.
String greetingForHour(int hour) {
  if (hour < 5) return 'Good night';
  if (hour < 12) return 'Good morning';
  if (hour < 17) return 'Good afternoon';
  return 'Good evening';
}

/// `just now`, `12m ago`, `3h ago`, `2d ago`, or a short date for older items.
String relativeTime(DateTime moment, {DateTime? now}) {
  final reference = now ?? DateTime.now();
  final difference = reference.difference(moment);
  if (difference.isNegative || difference.inSeconds < 45) return 'just now';
  if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
  if (difference.inHours < 24) return '${difference.inHours}h ago';
  if (difference.inDays < 7) return '${difference.inDays}d ago';
  return formatDate(moment);
}

/// Two-letter initials for avatars (e.g. "Hannah M." -> "HM").
String initialsFor(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) {
    final word = parts.first;
    return word.substring(0, word.length >= 2 ? 2 : 1).toUpperCase();
  }
  return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
}

/// Human friendly reminder lead time: 15 -> "15 min before".
String formatLeadTime(int minutes) {
  if (minutes >= 1440) {
    final days = minutes ~/ 1440;
    return days == 1 ? '1 day before' : '$days days before';
  }
  if (minutes >= 60) {
    final hours = minutes ~/ 60;
    return hours == 1 ? '1 hour before' : '$hours hours before';
  }
  return '$minutes min before';
}

/// Splits a whole number of minutes into a friendly duration label.
String formatDurationMinutes(int minutes) {
  if (minutes < 60) return '$minutes min';
  final hours = minutes ~/ 60;
  final remaining = minutes % 60;
  final hourLabel = hours == 1 ? '1 hr' : '$hours hrs';
  if (remaining == 0) return hourLabel;
  return '$hourLabel $remaining min';
}
