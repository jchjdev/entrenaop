import 'dart:async';

import 'package:entrenaop/core/platform/screen_awake.dart';
import 'package:entrenaop/features/workouts/domain/services/workout_cue_service.dart';
import 'package:entrenaop/features/workouts/presentation/widgets/workout_cue_settings_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:workout_core/performance_time.dart';
import 'package:workout_editor_ui/duration_input_formatter.dart';

import 'tool_clock_platform.dart';

enum _ClockMode {
  stopwatch('Cronómetro'),
  countdown('Temporizador'),
  intervals('Intervalos');

  const _ClockMode(this.label);
  final String label;
}

class ToolClockPage extends StatefulWidget {
  const ToolClockPage({required this.cueService, this.clock, super.key});

  final WorkoutCueService cueService;
  final Duration Function()? clock;

  @override
  State<ToolClockPage> createState() => _ToolClockPageState();
}

class _ToolClockPageState extends State<ToolClockPage>
    with SingleTickerProviderStateMixin {
  static const _presets = {30: '30 s', 60: '1 min', 120: '2 min'};
  static const _preparationDuration = 3;

  final _clock = Stopwatch();
  final _laps = <Duration>[];
  final _stopwatchDisplay = ValueNotifier(Duration.zero);
  final _platform = const ToolClockPlatform();
  late final AppLifecycleListener _lifecycle;
  Ticker? _stopwatchTicker;
  Timer? _ticker;
  Duration _elapsed = Duration.zero;
  Duration? _sampleAt;
  DateTime? _hiddenAt;
  int _runRevision = 0;
  bool _started = false;
  bool _prepareCountdown = false;
  bool _prepareIntervals = false;
  var _mode = _ClockMode.stopwatch;
  int? _preset = 60;
  String _custom = '';
  String _work = '20';
  String _rest = '10';
  String _rounds = '8';

  bool get _running => _sampleAt != null;
  Duration get _now => widget.clock?.call() ?? _clock.elapsed;
  int get _elapsedSeconds => _elapsed.inSeconds;
  int get _workSeconds => int.tryParse(_work) ?? 0;
  int get _restSeconds => int.tryParse(_rest) ?? 0;
  int get _roundCount => int.tryParse(_rounds) ?? 0;
  int get _cycle => _workSeconds + _restSeconds;
  int get _countdownSeconds => _preset ?? parseDurationInput(_custom) ?? 0;
  bool get _prepareBeforeStart => switch (_mode) {
    _ClockMode.stopwatch => false,
    _ClockMode.countdown => _prepareCountdown,
    _ClockMode.intervals => _prepareIntervals,
  };
  int get _preparationSeconds => _prepareBeforeStart ? _preparationDuration : 0;
  bool get _preparing => _started && _elapsedSeconds < _preparationSeconds;
  bool get _configuringCountdown => !_started && _mode == _ClockMode.countdown;
  bool get _configuringPreparation =>
      !_started && _mode != _ClockMode.stopwatch;

  bool get _valid => switch (_mode) {
    _ClockMode.stopwatch => true,
    _ClockMode.countdown => _countdownSeconds > 0,
    _ClockMode.intervals =>
      _workSeconds > 0 && _rest.isNotEmpty && _roundCount > 0,
  };

  int get _total => switch (_mode) {
    _ClockMode.stopwatch => 0,
    _ClockMode.countdown => _preparationSeconds + _countdownSeconds,
    // El descanso separa rondas. La última termina al acabar el trabajo.
    _ClockMode.intervals =>
      _preparationSeconds + _cycle * _roundCount - _restSeconds,
  };

  bool get _finished =>
      _started && _mode != _ClockMode.stopwatch && _elapsedSeconds >= _total;
  int get _intervalElapsedSeconds =>
      (_elapsedSeconds - _preparationSeconds).clamp(0, _elapsedSeconds);
  int get _round => _cycle == 0 ? 1 : _intervalElapsedSeconds ~/ _cycle + 1;
  bool get _resting =>
      _cycle > 0 && _intervalElapsedSeconds % _cycle >= _workSeconds;

  int get _displaySeconds => switch (_mode) {
    _ClockMode.stopwatch => _elapsedSeconds,
    _ when _preparing => _preparationSeconds - _elapsedSeconds,
    _ClockMode.countdown => (_total - _elapsedSeconds).clamp(
      0,
      _countdownSeconds,
    ),
    _ClockMode.intervals when _finished || !_valid => 0,
    _ClockMode.intervals =>
      (_resting ? _cycle : _workSeconds) - _intervalElapsedSeconds % _cycle,
  };

  @override
  void initState() {
    super.initState();
    _clock.start();
    _lifecycle = AppLifecycleListener(onHide: _hide, onResume: _resume);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _stop();
    _stopwatchTicker?.dispose();
    _stopwatchDisplay.dispose();
    _clock.stop();
    super.dispose();
  }

  void _stop() {
    if (!_running) return;
    _runRevision++;
    _hiddenAt = null;
    _sampleAt = null;
    _stopPulses();
    unawaited(_platform.clear());
    unawaited(ScreenAwake.setEnabled(this, false));
  }

  void _stopPulses() {
    _stopwatchTicker?.stop();
    _ticker?.cancel();
    _ticker = null;
  }

  void _startPulses() {
    if (_mode == _ClockMode.stopwatch) {
      (_stopwatchTicker ??= createTicker((_) => _advance())).start();
    } else {
      _ticker = Timer.periodic(
        const Duration(milliseconds: 100),
        (_) => _tick(),
      );
    }
  }

  void _hide() {
    if (!_running) return;
    _runRevision++;
    if (_hiddenAt == null) {
      _advance();
      _hiddenAt = DateTime.now();
      _stopPulses();
    }
    unawaited(_platform.background(widget.cueService.preferences));
  }

  Future<void> _resume() async {
    if (!_running || _hiddenAt == null) return;
    final revision = ++_runRevision;
    final elapsed = await _platform.foreground();
    if (!mounted || revision != _runRevision || _hiddenAt == null) return;
    setState(() {
      // El reloj nativo incluye el tiempo que el sistema suspendió Flutter.
      if (elapsed != null && widget.clock == null) {
        _elapsed = Duration(milliseconds: elapsed);
        _sampleAt = _now;
        _hiddenAt = null;
      } else {
        _advanceHidden();
      }
      _stopwatchDisplay.value = _elapsed;
      if (_finished) {
        _elapsed = Duration(seconds: _total);
        _stop();
      } else {
        _startPulses();
      }
    });
  }

  void _advanceHidden() {
    final hiddenAt = _hiddenAt!;
    _hiddenAt = null;
    if (widget.clock != null) {
      _advance();
      return;
    }
    final delta = DateTime.now().difference(hiddenAt);
    if (!delta.isNegative) _elapsed += delta;
    _sampleAt = _now;
    _stopwatchDisplay.value = _elapsed;
  }

  void _advance() {
    final now = _now;
    // El pulso refresca la interfaz. El tiempo sale del reloj monotónico.
    _elapsed += now - _sampleAt!;
    _sampleAt = now;
    if (_mode == _ClockMode.stopwatch) _stopwatchDisplay.value = _elapsed;
  }

  void _pause() {
    if (!_running) return;
    setState(() {
      if (_hiddenAt != null) {
        _advanceHidden();
      } else {
        _advance();
      }
      _stop();
    });
  }

  void _signal(WorkoutCue cue) => unawaited(widget.cueService.signal(cue));

  void _tick() {
    final previousElapsed = _elapsed;
    final wasPreparing = _preparing;
    final previousRound = _round;
    final wasResting = _resting;
    setState(_advance);
    if (_finished) {
      _elapsed = Duration(seconds: _total);
      _stop();
      _signal(WorkoutCue.workFinished);
    } else if (wasPreparing) {
      if (!_preparing) {
        unawaited(_platform.refresh());
        _signal(WorkoutCue.workStarted);
      } else if (previousElapsed.inSeconds != _elapsedSeconds) {
        _signal(WorkoutCue.preparationTick);
      }
    } else if (_mode == _ClockMode.intervals &&
        (previousRound != _round || wasResting != _resting)) {
      unawaited(_platform.refresh());
      _signal(_resting ? WorkoutCue.workFinished : WorkoutCue.workStarted);
    } else if (_mode == _ClockMode.countdown || !_resting) {
      final halfway =
          Duration(seconds: _preparationSeconds) +
          (_mode == _ClockMode.countdown
              ? Duration(seconds: _countdownSeconds) ~/ 2
              : Duration(seconds: (_round - 1) * _cycle) +
                    Duration(seconds: _workSeconds) ~/ 2);
      if (previousElapsed < halfway && _elapsed >= halfway) {
        _signal(WorkoutCue.halfway);
      }
    }
  }

  void _start() {
    if (_running || !_valid) return;
    FocusScope.of(context).unfocus();
    setState(() {
      if (_finished) _reset();
      if (!_started) {
        if (_preparationSeconds > 0) {
          _signal(WorkoutCue.preparationTick);
        } else if (_mode == _ClockMode.intervals) {
          _signal(WorkoutCue.workStarted);
        }
      }
      _started = true;
      _sampleAt = _now;
      _runRevision++;
      _startPulses();
      final plan = ToolClockPlan(
        mode: _mode.name,
        label: _mode.label,
        preparation: _preparationSeconds,
        work: _mode == _ClockMode.intervals ? _workSeconds : _countdownSeconds,
        rest: _mode == _ClockMode.intervals ? _restSeconds : 0,
        rounds: _mode == _ClockMode.intervals ? _roundCount : 1,
        totalSeconds: _total,
      );
      unawaited(_platform.start(plan, _elapsed, widget.cueService.preferences));
      unawaited(ScreenAwake.setEnabled(this, true));
    });
  }

  void _reset() {
    _stop();
    _elapsed = Duration.zero;
    _stopwatchDisplay.value = Duration.zero;
    _laps.clear();
    _started = false;
  }

  void _lap() {
    if (!_running) return;
    setState(() {
      // La vuelta usa el instante de la pulsación, aunque aún no haya otro frame.
      _advance();
      _laps.add(_elapsed);
    });
  }

  String _formatStopwatch(Duration elapsed) {
    final time = formatPerformanceTime(elapsed.inSeconds).padLeft(5, '0');
    final hundredths = (elapsed.inMilliseconds ~/ 10 % 100).toString().padLeft(
      2,
      '0',
    );
    return '$time.$hundredths';
  }

  String get _status {
    if (_finished) return 'Terminado';
    if (_preparing) return _running ? 'Prepárate' : 'Preparación en pausa';
    if (_mode == _ClockMode.intervals && _started) {
      final phase = _resting ? 'Descanso' : 'Trabajo';
      final pause = _running ? '' : 'En pausa · ';
      return '$pause$phase · ronda $_round de $_roundCount';
    }
    if (_running) return 'En marcha';
    return _started ? 'En pausa' : 'Listo';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reloj'),
        actions: [WorkoutCueSettingsButton(cueService: widget.cueService)],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 550 &&
                MediaQuery.orientationOf(context) == Orientation.landscape) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: _face(),
                            ),
                          ),
                          if (_configuringPreparation) _preparationOption(),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 3,
                      child: _scrollPanel([
                        _modeSelector(),
                        ..._options(),
                        const SizedBox(height: 8),
                        _actions(compact: true),
                      ]),
                    ),
                  ],
                ),
              );
            }
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: _scrollPanel([
                    _modeSelector(),
                    const SizedBox(height: 12),
                    _face(),
                    const SizedBox(height: 8),
                    ..._options(),
                    if (_configuringPreparation) ...[
                      const SizedBox(height: 8),
                      Center(child: _preparationOption()),
                    ],
                    const SizedBox(height: 12),
                    _actions(),
                  ]),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _modeSelector() => Wrap(
    alignment: WrapAlignment.center,
    spacing: 8,
    children: [
      for (final mode in _ClockMode.values)
        ChoiceChip(
          label: Text(mode.label),
          selected: _mode == mode,
          onSelected: _running
              ? null
              : (selected) {
                  if (!selected) return;
                  setState(() {
                    _reset();
                    _mode = mode;
                  });
                },
        ),
    ],
  );

  Widget _face() {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final phaseColor = _mode == _ClockMode.intervals && _started && _resting
        ? colors.secondary
        : colors.primary;
    final style = theme.textTheme.displayLarge?.copyWith(
      fontSize: 96,
      fontWeight: FontWeight.w700,
      fontFeatures: const [FontFeature.tabularFigures()],
      color:
          _preparing ||
              (_mode == _ClockMode.intervals && _started && !_finished)
          ? phaseColor
          : null,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                Icon(
                  Icons.circle,
                  size: 8,
                  color: _running ? phaseColor : colors.onSurfaceVariant,
                ),
                Text(_status, textAlign: TextAlign.center),
              ],
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: _mode == _ClockMode.stopwatch
                  ? ValueListenableBuilder(
                      valueListenable: _stopwatchDisplay,
                      builder: (context, elapsed, _) =>
                          Text(_formatStopwatch(elapsed), style: style),
                    )
                  : Text(
                      formatPerformanceTime(_displaySeconds).padLeft(5, '0'),
                      style: style,
                    ),
            ),
            if (_mode == _ClockMode.intervals && _valid) ...[
              const SizedBox(height: 8),
              Text.rich(
                TextSpan(
                  text: _started ? 'Total restante · ' : 'Total de la tanda · ',
                  children: [
                    TextSpan(
                      text: formatPerformanceTime(
                        (_total - _elapsedSeconds).clamp(0, _total),
                      ).padLeft(5, '0'),
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _options() => [
    if (_configuringCountdown) _countdownOptions(),
    if (!_started && _mode == _ClockMode.intervals) _intervalOptions(),
  ];

  Widget _actions({bool compact = false}) {
    const shape = StadiumBorder();
    final secondaryStyle = OutlinedButton.styleFrom(
      shape: shape,
      iconSize: compact ? 16 : null,
      padding: compact
          ? const EdgeInsets.symmetric(horizontal: 6, vertical: 12)
          : null,
      textStyle: compact ? const TextStyle(fontSize: 14) : null,
    );
    final (label, icon) = switch ((_running, _finished, _started)) {
      (true, _, _) => ('Pausar', Icons.pause_rounded),
      (_, true, _) => ('Repetir', Icons.replay_rounded),
      (_, _, true) => ('Reanudar', Icons.play_arrow_rounded),
      _ => ('Iniciar', Icons.play_arrow_rounded),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          onPressed: _running ? _pause : (_valid ? _start : null),
          style: FilledButton.styleFrom(
            shape: shape,
            minimumSize: const Size(48, 52),
          ),
          icon: Icon(icon),
          label: Text(label),
        ),
        if (_started) ...[
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              if (_mode == _ClockMode.stopwatch && _running)
                OutlinedButton.icon(
                  onPressed: _lap,
                  style: secondaryStyle,
                  icon: const Icon(Icons.flag_outlined),
                  label: const Text('Vuelta'),
                ),
              OutlinedButton.icon(
                onPressed: () => setState(_reset),
                style: secondaryStyle,
                icon: const Icon(Icons.restart_alt_rounded),
                label: const Text('Reiniciar'),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _scrollPanel(List<Widget> header) => CustomScrollView(
    slivers: [
      SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: header,
        ),
      ),
      if (_laps.isNotEmpty)
        SliverList.builder(
          itemCount: _laps.length,
          itemBuilder: (context, index) {
            final theme = Theme.of(context);
            final lap = _laps.length - 1 - index;
            final split =
                _laps[lap] - (lap == 0 ? Duration.zero : _laps[lap - 1]);
            return DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  children: [
                    Text(
                      'Vuelta ${lap + 1}',
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      _formatStopwatch(split),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
    ],
  );

  Widget _countdownOptions() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        children: [
          for (final preset in _presets.entries)
            ChoiceChip(
              label: Text(preset.value),
              selected: _preset == preset.key,
              onSelected: (_) => setState(() => _preset = preset.key),
            ),
          ChoiceChip(
            label: const Text('Otro'),
            selected: _preset == null,
            onSelected: (_) => setState(() => _preset = null),
          ),
        ],
      ),
      if (_preset == null) ...[
        const SizedBox(height: 8),
        TextFormField(
          initialValue: _custom,
          decoration: const InputDecoration(
            labelText: 'Tiempo',
            hintText: '00:00',
          ),
          keyboardType: TextInputType.number,
          inputFormatters: const [DurationInputFormatter()],
          onChanged: (value) => setState(() => _custom = value),
        ),
      ],
    ],
  );

  Widget _preparationOption() => FilterChip(
    label: const Text('Preparación · $_preparationDuration s'),
    selected: _prepareBeforeStart,
    onSelected: (selected) => setState(() {
      if (_mode == _ClockMode.intervals) {
        _prepareIntervals = selected;
      } else {
        _prepareCountdown = selected;
      }
    }),
  );

  Widget _intervalOptions() => Wrap(
    alignment: WrapAlignment.center,
    spacing: 12,
    runSpacing: 8,
    children: [
      _intervalField('Trabajo (s)', _work, (value) => _work = value),
      _intervalField('Descanso (s)', _rest, (value) => _rest = value),
      _intervalField('Rondas', _rounds, (value) => _rounds = value),
    ],
  );

  Widget _intervalField(
    String label,
    String value,
    ValueChanged<String> update,
  ) => SizedBox(
    width: 128,
    child: TextFormField(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(3),
      ],
      onChanged: (value) => setState(() => update(value)),
    ),
  );
}
