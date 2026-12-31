import 'dart:math';

final Random _random = Random();

/// Generates a short, unique-enough identifier for locally stored records.
String newId([String prefix = '']) {
  final timestamp = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
  final salt = _random.nextInt(1 << 32).toRadixString(36);
  return '$prefix${timestamp}_$salt';
}
