import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

/// Customizable relaxation timer for short caregiver breaks with live
/// remaining time, progress ring, controls, and a calm completion message.
class RelaxationTimerScreen extends StatefulWidget {
  const RelaxationTimerScreen({super.key, this.initialMinutes = 5});

  /// Starting duration in minutes. Relaxation library activities launch the
  /// timer with their own suggested duration.
  final int initialMinutes;

  @override
  State<RelaxationTimerScreen> createState() => _RelaxationTimerScreenState();
}

class _RelaxationTimerScreenState extends State<RelaxationTimerScreen> {
  static const List<int> _presetMinutes = [3, 5, 10, 15];

  late int _selectedMinutes;
  late int _remainingSeconds;
  bool _isRunning = false;
  bool _isPaused = false;
  bool _isCompleted = false;
  Timer? _timer;

  int get _totalSeconds => _selectedMinutes * 60;

  double get _progress =>
      _totalSeconds == 0 ? 0 : 1 - (_remainingSeconds / _totalSeconds);

  @override
  void initState() {
    super.initState();
    _selectedMinutes = widget.initialMinutes.clamp(1, 30);
    _remainingSeconds = _selectedMinutes * 60;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatTime(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void _setDuration(int minutes) {
    if (_isRunning) return;
    setState(() {
      _selectedMinutes = minutes;
      _remainingSeconds = minutes * 60;
      _isCompleted = false;
    });
  }

  void _start() {
    if (_isRunning && _isPaused) {
      setState(() => _isPaused = false);
      return;
    }

    _timer?.cancel();
    setState(() {
      if (_remainingSeconds == 0) {
        _remainingSeconds = _totalSeconds;
      }
      _isRunning = true;
      _isPaused = false;
      _isCompleted = false;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_isRunning || _isPaused) return;
      if (_remainingSeconds > 1) {
        setState(() => _remainingSeconds--);
      } else {
        _timer?.cancel();
        setState(() {
          _remainingSeconds = 0;
          _isRunning = false;
          _isPaused = false;
          _isCompleted = true;
        });
      }
    });
  }

  void _pause() {
    if (!_isRunning || _isPaused) return;
    setState(() => _isPaused = true);
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _remainingSeconds = _totalSeconds;
      _isRunning = false;
      _isPaused = false;
      _isCompleted = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Relaxation Timer'),
      ),
      body: SafeArea(
        child: Padding(
          padding: AppSpacing.screenPadding,
          child: Column(
            children: [
              // Duration presets
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                alignment: WrapAlignment.center,
                children: [
                  for (final minutes in _presetMinutes)
                    ChoiceChip(
                      label: Text('$minutes min'),
                      selected: _selectedMinutes == minutes,
                      onSelected: _isRunning
                          ? null
                          : (selected) {
                              if (selected) _setDuration(minutes);
                            },
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (!_isRunning)
                Slider(
                  value: _selectedMinutes.toDouble(),
                  min: 1,
                  max: 30,
                  divisions: 29,
                  label: '$_selectedMinutes min',
                  onChanged: (value) => _setDuration(value.round()),
                ),
              const Spacer(),

              // Circular countdown
              SizedBox(
                width: 220,
                height: 220,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 220,
                      height: 220,
                      child: CircularProgressIndicator(
                        value: _progress,
                        strokeWidth: 10,
                        backgroundColor: colorScheme.primaryContainer
                            .withValues(alpha: 0.4),
                        strokeCap: StrokeCap.round,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _formatTime(_remainingSeconds),
                          style: theme.textTheme.displayMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          _isCompleted
                              ? 'Complete'
                              : _isPaused
                                  ? 'Paused'
                                  : _isRunning
                                      ? 'Take a quiet breath'
                                      : 'Ready for a break',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              if (_isCompleted)
                Card(
                  color: colorScheme.secondaryContainer.withValues(alpha: 0.6),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          color: colorScheme.onSecondaryContainer,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Your break is complete. Thank you for taking a gentle moment for yourself.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSecondaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              const Spacer(),

              // Controls
              Row(
                children: [
                  if (!_isRunning || _isPaused)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _start,
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: Text(
                          _isPaused
                              ? 'Resume'
                              : _isCompleted
                                  ? 'Start Again'
                                  : 'Start',
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _pause,
                        icon: const Icon(Icons.pause_rounded),
                        label: const Text('Pause'),
                      ),
                    ),
                  if (_isRunning || _isCompleted || _remainingSeconds != _totalSeconds) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _reset,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Reset'),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}
