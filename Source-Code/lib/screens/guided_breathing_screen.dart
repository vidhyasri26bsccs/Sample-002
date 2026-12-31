import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

class _BreathingPace {
  const _BreathingPace({
    required this.label,
    required this.inhaleSeconds,
    required this.holdSeconds,
    required this.exhaleSeconds,
  });

  final String label;
  final int inhaleSeconds;
  final int holdSeconds;
  final int exhaleSeconds;
}

enum _BreathPhase { ready, inhale, hold, exhale }

/// Guided breathing exercise with a gentle expanding/contracting circle,
/// calm phase instructions, pace selection, and Start/Pause/Stop controls.
class GuidedBreathingScreen extends StatefulWidget {
  const GuidedBreathingScreen({super.key});

  @override
  State<GuidedBreathingScreen> createState() => _GuidedBreathingScreenState();
}

class _GuidedBreathingScreenState extends State<GuidedBreathingScreen>
    with SingleTickerProviderStateMixin {
  static const List<_BreathingPace> _paces = [
    _BreathingPace(
      label: 'Gentle 4–4–4',
      inhaleSeconds: 4,
      holdSeconds: 4,
      exhaleSeconds: 4,
    ),
    _BreathingPace(
      label: 'Calm 4–2–6',
      inhaleSeconds: 4,
      holdSeconds: 2,
      exhaleSeconds: 6,
    ),
    _BreathingPace(
      label: 'Easy 4–0–4',
      inhaleSeconds: 4,
      holdSeconds: 0,
      exhaleSeconds: 4,
    ),
  ];

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );

  _BreathingPace _pace = _paces.first;
  _BreathPhase _phase = _BreathPhase.ready;
  bool _isRunning = false;
  bool _isPaused = false;
  int _secondsLeft = 0;
  int _cyclesCompleted = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  String get _instruction => switch (_phase) {
        _BreathPhase.ready => 'Ready when you are',
        _BreathPhase.inhale => 'Breathe in slowly…',
        _BreathPhase.hold => 'Hold gently…',
        _BreathPhase.exhale => 'Breathe out softly…',
      };

  void _startPhase(_BreathPhase next) {
    final seconds = switch (next) {
      _BreathPhase.inhale => _pace.inhaleSeconds,
      _BreathPhase.hold => _pace.holdSeconds,
      _BreathPhase.exhale => _pace.exhaleSeconds,
      _BreathPhase.ready => 0,
    };

    if (next == _BreathPhase.hold && seconds == 0) {
      _startPhase(_BreathPhase.exhale);
      return;
    }

    setState(() {
      _phase = next;
      _secondsLeft = seconds;
    });

    if (next == _BreathPhase.inhale) {
      _controller.duration = Duration(seconds: seconds);
      _controller.forward(from: 0);
    } else if (next == _BreathPhase.exhale) {
      _controller.duration = Duration(seconds: seconds);
      _controller.reverse(from: 1);
    }
  }

  void _tick() {
    if (!_isRunning || _isPaused) return;
    if (_secondsLeft > 1) {
      setState(() => _secondsLeft--);
      return;
    }

    switch (_phase) {
      case _BreathPhase.inhale:
        _startPhase(_BreathPhase.hold);
      case _BreathPhase.hold:
        _startPhase(_BreathPhase.exhale);
      case _BreathPhase.exhale:
        setState(() => _cyclesCompleted++);
        _startPhase(_BreathPhase.inhale);
      case _BreathPhase.ready:
        _startPhase(_BreathPhase.inhale);
    }
  }

  void _start() {
    if (_isRunning && _isPaused) {
      setState(() => _isPaused = false);
      if (_phase == _BreathPhase.inhale) {
        _controller.forward();
      } else if (_phase == _BreathPhase.exhale) {
        _controller.reverse();
      }
      return;
    }

    _timer?.cancel();
    setState(() {
      _isRunning = true;
      _isPaused = false;
      _cyclesCompleted = 0;
    });
    _startPhase(_BreathPhase.inhale);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _pause() {
    if (!_isRunning || _isPaused) return;
    setState(() => _isPaused = true);
    _controller.stop();
  }

  void _stop() {
    _timer?.cancel();
    _controller.reset();
    setState(() {
      _isRunning = false;
      _isPaused = false;
      _phase = _BreathPhase.ready;
      _secondsLeft = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Guided Breathing'),
      ),
      body: SafeArea(
        child: Padding(
          padding: AppSpacing.screenPadding,
          child: Column(
            children: [
              // Pace selector
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                alignment: WrapAlignment.center,
                children: [
                  for (final pace in _paces)
                    ChoiceChip(
                      label: Text(pace.label),
                      selected: _pace == pace,
                      onSelected: _isRunning
                          ? null
                          : (selected) {
                              if (selected) setState(() => _pace = pace);
                            },
                    ),
                ],
              ),
              const Spacer(),

              // Visual breathing circle
              AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final eased = Curves.easeInOut.transform(_controller.value);
                  final outerSize = 160 + (eased * 88);
                  final innerSize = 112 + (eased * 56);

                  return SizedBox(
                    height: 260,
                    child: Center(
                      child: Container(
                        width: outerSize,
                        height: outerSize,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colorScheme.primaryContainer
                              .withValues(alpha: 0.45),
                        ),
                        child: Center(
                          child: Container(
                            width: innerSize,
                            height: innerSize,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colorScheme.primaryContainer,
                            ),
                            child: Center(
                              child: Text(
                                _isRunning ? '$_secondsLeft' : '•',
                                style: theme.textTheme.displaySmall?.copyWith(
                                  color: colorScheme.onPrimaryContainer,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.lg),

              Text(
                _isPaused ? 'Paused' : _instruction,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                _isRunning
                    ? 'Cycles completed: $_cyclesCompleted'
                    : 'Choose a comfortable pace and tap Start.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const Spacer(),

              // Controls: Start / Pause / Stop
              Row(
                children: [
                  if (!_isRunning || _isPaused)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _start,
                        icon: const Icon(Icons.play_arrow_rounded),
                        label: Text(_isPaused ? 'Resume' : 'Start'),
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
                  if (_isRunning) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _stop,
                        icon: const Icon(Icons.stop_rounded),
                        label: const Text('Stop'),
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
