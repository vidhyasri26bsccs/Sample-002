import 'package:material_ui/material_ui.dart';

import '../models/respite_session.dart';
import '../theme/app_spacing.dart';
import '../utils/formatters.dart';

/// Form screen for scheduling or editing a respite break with a date picker,
/// start time picker, break type selector, and optional notes.
///
/// Pops a [RespiteDraft] when the form is valid and saved.
class AddRespiteScreen extends StatefulWidget {
  const AddRespiteScreen({super.key, this.initialSchedule});

  /// Existing break when editing; `null` when adding a new schedule.
  final RespiteSession? initialSchedule;

  @override
  State<AddRespiteScreen> createState() => _AddRespiteScreenState();
}

class _AddRespiteScreenState extends State<AddRespiteScreen> {
  static const List<String> _defaultBreakTypes = [
    'In-Home Relief Care',
    'Short Break',
    'Day Center Session',
    'Companion Visit',
    'Overnight Relief',
  ];

  final _formKey = GlobalKey<FormState>();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();
  final _notesController = TextEditingController();

  late final List<String> _breakTypes = [
    ..._defaultBreakTypes,
    if (widget.initialSchedule != null &&
        !_defaultBreakTypes.contains(widget.initialSchedule!.breakType))
      widget.initialSchedule!.breakType,
  ];

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  String? _selectedBreakType;

  bool get _isEditing => widget.initialSchedule != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialSchedule;
    if (initial != null) {
      _selectedDate = initial.date;
      _dateController.text = formatDate(initial.date);
      _selectedTime = TimeOfDay(
        hour: initial.startHour,
        minute: initial.startMinute,
      );
      _timeController.text = formatClock(initial.startHour, initial.startMinute);
      _selectedBreakType = initial.breakType;
      _notesController.text = initial.notes ?? '';
    }
  }

  @override
  void dispose() {
    _dateController.dispose();
    _timeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = dateOnly(now);
    final initialDate = _selectedDate ?? today;
    // When editing an older break, keep its date selectable.
    final firstDate = initialDate.isBefore(today) ? initialDate : today;
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: DateTime(now.year + 2, 12, 31),
      helpText: 'Select break date',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedDate = dateOnly(picked);
      _dateController.text = formatDate(picked);
    });
  }

  Future<void> _pickStartTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? const TimeOfDay(hour: 10, minute: 0),
      helpText: 'Select start time',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedTime = picked;
      _timeController.text = formatClock(picked.hour, picked.minute);
    });
  }

  String? _validateDate(String? _) {
    final selected = _selectedDate;
    if (selected == null) return 'Please select a date.';
    if (!_isEditing && selected.isBefore(dateOnly(DateTime.now()))) {
      return 'Please choose today or a later date.';
    }
    return null;
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final notes = _notesController.text.trim();
    Navigator.of(context).pop(
      RespiteDraft(
        date: _selectedDate!,
        startHour: _selectedTime!.hour,
        startMinute: _selectedTime!.minute,
        breakType: _selectedBreakType!,
        notes: notes.isEmpty ? null : notes,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edit Respite Schedule' : 'Add Respite Schedule',
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: AppSpacing.screenPadding,
            children: [
              Text(
                'Plan a break that lets you rest and recharge.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const Key('respite-date-field'),
                controller: _dateController,
                readOnly: true,
                onTap: _pickDate,
                decoration: const InputDecoration(
                  labelText: 'Date',
                  hintText: 'Select a date',
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: _validateDate,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const Key('respite-time-field'),
                controller: _timeController,
                readOnly: true,
                onTap: _pickStartTime,
                decoration: const InputDecoration(
                  labelText: 'Start time',
                  hintText: 'Select a start time',
                  prefixIcon: Icon(Icons.schedule_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (_) => _selectedTime == null
                    ? 'Please select a start time.'
                    : null,
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                key: const Key('respite-break-type-field'),
                initialValue: _selectedBreakType,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Break type',
                  hintText: 'Choose a break type',
                  prefixIcon: Icon(Icons.spa_outlined),
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final type in _breakTypes)
                    DropdownMenuItem(value: type, child: Text(type)),
                ],
                onChanged: (value) =>
                    setState(() => _selectedBreakType = value),
                validator: (value) =>
                    value == null ? 'Please select a break type.' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                key: const Key('respite-notes-field'),
                controller: _notesController,
                maxLines: 3,
                maxLength: 200,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'Any care preferences or reminders…',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.notes_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.check),
                  label: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xs,
                    ),
                    child: Text(
                      _isEditing ? 'Save Changes' : 'Save Schedule',
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
