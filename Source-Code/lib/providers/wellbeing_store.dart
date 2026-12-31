import 'package:material_ui/material_ui.dart';

import '../models/burnout_assessment.dart';
import '../services/local_store.dart';
import '../utils/id.dart';

/// Offline history of completed burnout self-check reflections.
class WellbeingStore with ChangeNotifier {
  static const String _storageKey = 'wellbeing.history';

  LocalStore? _store;
  final List<AssessmentRecord> _records = [];

  /// Saved reflections, newest first.
  List<AssessmentRecord> get records => List.unmodifiable(_records);

  AssessmentRecord? get latest => _records.isEmpty ? null : _records.first;

  /// The reflection immediately before [latest], if there is one.
  AssessmentRecord? get previous => _records.length < 2 ? null : _records[1];

  /// Loads saved reflections. A fresh install starts with an empty history.
  void hydrate(LocalStore store) {
    _store = store;
    _records.clear();
    for (final json in store.getJsonList(_storageKey)) {
      final record = AssessmentRecord.fromJson(json);
      if (record != null) _records.add(record);
    }
    _records.sort((a, b) => b.takenAt.compareTo(a.takenAt));
    notifyListeners();
  }

  /// Scores the selected answers, saves the reflection, and returns the record.
  AssessmentRecord addAssessment(List<int?> answers) {
    final completed = [
      for (final answer in answers)
        (answer ?? 0).clamp(0, BurnoutAssessment.maxPointsPerQuestion),
    ];
    final record = AssessmentRecord(
      id: newId('reflection_'),
      takenAt: DateTime.now(),
      answers: completed,
    );
    _records.insert(0, record);
    _persist();
    notifyListeners();
    return record;
  }

  /// Removes all saved reflections (used when clearing local data).
  void clearAll() {
    _records.clear();
    _persist();
    notifyListeners();
  }

  void _persist() {
    _store?.setJsonList(
      _storageKey,
      [for (final record in _records) record.toJson()],
    );
  }
}

/// Shared wellbeing history store instance used across the app.
final WellbeingStore wellbeingStore = WellbeingStore();
