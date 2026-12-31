import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

/// Data returned when a caregiver saves a new respite schedule.
class NewRespiteSchedule {
  const NewRespiteSchedule({
    required this.date,
    required this.startTime,
    required this.breakType,
    this.notes,
  });

  final DateTime date;
  final TimeOfDay startTime;
  final String breakType;
  final String? notes;
}

/// Form screen for scheduling or editing a respite break with date picker,
/// start time picker, break type selector, and optional notes.
class AddRespiteScreen extends StatefulWidget {
  const AddRespiteScreen({super.key, this.initialSchedule});

  final NewRespiteSchedule? initialSchedule;

  @override
  State<AddRespiteScreen> createState() => _AddRespiteScreenState();
}

class _AddRespiteScreenState extends State<AddRespiteScreen> {
  static const List<String> _breakTypes = [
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
      _dateController.text = _formatDate(initial.date);
      _selectedTime = initial.startTime;
      _selectedBreakType = _breakTypes.contains(initial.breakType)
          ? initial.breakType
          : _breakTypes.first;
      _notesController.text = initial.notes ?? '';
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_selectedTime != null && _timeController.text.isEmpty) {
      _timeController.text = _selectedTime!.format(context);
    }
  }

  @override
  void dispose() {
    _dateController.dispose();
    _timeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedDate = picked;
      _dateController.text = _formatDate(picked);
    });
  }

  Future<void> _pickStartTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? const TimeOfDay(hour: 10, minute: 0),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedTime = picked;
      _timeController.text = picked.format(context);
    });
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final notes = _notesController.text.trim();
    Navigator.of(context).pop(
      NewRespiteSchedule(
        date: _selectedDate!,
        startTime: _selectedTime!,
        breakType: _selectedBreakType!,
        notes: notes.isEmpty ? null : notes,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Respite Schedule' : 'Add Respite Schedule'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: AppSpacing.screenPadding,
            children: [
              TextFormField(
                controller: _dateController,
                readOnly: true,
                onTap: _pickDate,
                decoration: const InputDecoration(
                  labelText: 'Date',
                  hintText: 'Select a date',
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (_) =>
                    _selectedDate == null ? 'Please select a date.' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _timeController,
                readOnly: true,
                onTap: _pickStartTime,
                decoration: const InputDecoration(
                  labelText: 'Start time',
                  hintText: 'Select a start time',
                  prefixIcon: Icon(Icons.schedule_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (_) =>
                    _selectedTime == null ? 'Please select a start time.' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: _selectedBreakType,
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
                controller: _notesController,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'Any care preferences or reminders...',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.notes_outlined),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.check),
                label: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Text(_isEditing ? 'Save Changes' : 'Save Schedule'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
