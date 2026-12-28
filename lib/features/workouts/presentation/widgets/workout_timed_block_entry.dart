import 'dart:async';

import 'package:flutter/material.dart';

import '../../../exercises/domain/entities/exercise_entity.dart';
import '../../domain/entities/workout_execution.dart';
import '../../domain/entities/workout_template.dart';
import '../../domain/services/workout_block_timeline.dart';
import '../../domain/services/workout_cue_service.dart';
import '../../domain/services/workout_timer_store.dart';
import 'workout_block_overview.dart';
import 'workout_execution_layout.dart';
import 'workout_execution_labels.dart';
import 'workout_exercise_technique.dart';

/// Un único reloj para EMOM, intervalos y Tabata, independiente de la red.
class WorkoutTimedBlockEntry extends StatefulWidget {
  const WorkoutTimedBlockEntry({
    required this.executionId,
    required this.sets,
    required this.exercises,
    required this.timerStore,
    required this.cueService,
    required this.onIntervalsEnded,
    this.manual = false,
    this.autoStart = false,
    this.review,
    this.afterBlock,
    required this.records,
    this.onContinue,
    this.clock,
    this.wallClock,
    super.key,
  });

  final String executionId;
  final List<WorkoutExecutionSet> sets;
  final Map<String, ExerciseEntity> exercises;
  final WorkoutTimerStore timerStore;
  final WorkoutCueService cueService;
  final Future<bool> Function(Map<String, DateTime> ended) onIntervalsEnded;
  final bool manual, autoStart;
  final Widget? review;
  final WorkoutExecutionSet? afterBlock;
  final Widget records;
  final VoidCallback? onContinue;
  final Duration Function()? clock;
  final DateTime Function()? wallClock;

  @override
  State<WorkoutTimedBlockEntry> createState() => _WorkoutTimedBlockEntryState();
}

class _WorkoutTimedBlockEntryState extends State<WorkoutTimedBlockEntry> {
  static const _preparation = WorkoutBlockTimeline.preparation;
  late final _timeline = WorkoutBlockTimeline(widget.sets);
  late final AppLifecycleListener _lifecycle;
  bool get _tabata =>
      widget.sets.first.blockFormat == WorkoutBlockFormat.tabata;
  bool get _emom => widget.sets.first.blockFormat == WorkoutBlockFormat.emom;
  String get _name => _tabata
      ? 'Tabata'
      : _emom
      ? 'EMOM'
      : 'Intervalos';
  bool _waiting = false;
  DateTime? _anchor;
  final _clock = Stopwatch();
  final _endedIds = <String>{};
  Timer? _ticker;
  Duration _beforeRun = Duration.zero;
  Duration? _startedAt;
  bool _loading = true, _hasStarted = false, _syncing = false;
  bool _changing = false, _finished = false;
  bool _restoreFailed = false;
  String? _error;
  int _seconds = 0;

  Duration get _now => widget.clock?.call() ?? _clock.elapsed;
  DateTime get _wallNow => (widget.wallClock?.call() ?? DateTime.now()).toUtc();
  String get _timerId => blockTimerId(widget.executionId, widget.sets.first);
  int get _total => _timeline.total;
  bool get _running => _startedAt != null;
  Duration get _elapsed {
    if (_startedAt == null) return _beforeRun;
    // Algunos relojes monotónicos se detienen mientras el teléfono duerme.
    final elapsed = _now - _startedAt!;
    final wall = _wallNow.difference(_anchor!);
    return _beforeRun + (wall > elapsed ? wall : elapsed);
  }

  int get _round => _timeline.indexAt(_seconds);
  bool get _preparing => _seconds < _preparation;
  bool get _resting =>
      !_preparing &&
      (_seconds >= _timeline.intervals[_round].workEnd ||
          _endedIds.contains(widget.sets[_round].id));
  int get _remaining => _timeline.remainingAt(_seconds);

  @override
  void initState() {
    super.initState();
    _clock.start();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (_running) unawaited(_synchronise());
      },
    );
    _endedIds.addAll(
      widget.sets
          .where((s) => s.status != WorkoutSetStatus.pending)
          .map((s) => s.id),
    );
    unawaited(_restore());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _lifecycle.dispose();
    _clock.stop();
    super.dispose();
  }

  Future<void> _restore() async {
    try {
      final snapshot = await widget.timerStore.read(_timerId);
      if (!mounted) return;
      final firstPending = widget.sets.indexWhere(
        (s) => s.status == WorkoutSetStatus.pending,
      );
      final initial = firstPending > 0
          ? _timeline.intervals[firstPending].start
          : 0;
      _beforeRun = Duration(seconds: initial);
      if (snapshot != null && snapshot.targetSeconds == _total) {
        _hasStarted = true;
        var elapsed = snapshot.elapsedBeforeRun;
        if (snapshot.phase == WorkoutTimerPhase.running) {
          final sinceWrite = _wallNow.difference(snapshot.phaseStartedAt);
          if (!sinceWrite.isNegative) elapsed += sinceWrite;
        }
        final previous = snapshot.elapsedBeforeRun.inSeconds;
        final limit = _timeline.limit(
          elapsed.inSeconds,
          manual: widget.manual,
          previous: previous,
        );
        _waiting =
            widget.manual &&
            limit < _total &&
            limit > 0 &&
            _timeline.intervals.any((i) => i.end == limit);
        _beforeRun = _waiting ? Duration(seconds: limit) : elapsed;
        if (snapshot.phase == WorkoutTimerPhase.running && !_waiting) {
          _startedAt = _now;
          _anchor = _wallNow;
        }
      }
      _loading = false;
      _restoreFailed = false;
      _error = null;
      _seconds = _elapsed.inSeconds.clamp(0, _total);
      setState(() {});
      if (!_hasStarted && widget.autoStart) {
        await _toggle();
      } else if (_running || _waiting) {
        if (_running) _startTicker();
        await _synchronise();
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _restoreFailed = true;
        _error =
            'No se ha podido recuperar el reloj. Reintenta para continuar.';
      });
    }
  }

  Future<void> _persist() => widget.timerStore.write(
    _timerId,
    WorkoutTimerSnapshot(
      phase: _running ? WorkoutTimerPhase.running : WorkoutTimerPhase.paused,
      targetSeconds: _total,
      // La preparación forma parte del mismo reloj y también admite pausa.
      preparationSeconds: 0,
      phaseStartedAt: _wallNow,
      elapsedBeforeRun: _elapsed,
    ),
  );

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(
      const Duration(milliseconds: 100),
      (_) => unawaited(_synchronise()),
    );
  }

  Future<void> _toggle() async {
    if (_restoreFailed) return _restore();
    if (_changing || _finished) return;
    if (_running) {
      // Si acabamos de desbloquear, aplicar primero los límites vencidos.
      await _synchronise();
      if (!mounted || _finished || !_running) return;
    }
    _changing = true;
    if (_running) {
      _beforeRun = _elapsed;
      _startedAt = null;
      _ticker?.cancel();
    } else {
      if (!_hasStarted && _preparing) _signal(WorkoutCue.preparationTick);
      _hasStarted = true;
      _waiting = false;
      _startedAt = _now;
      _anchor = _wallNow;
    }
    setState(() => _error = null);
    try {
      await _persist();
      if (!mounted) return;
      if (_running) _startTicker();
      await _synchronise();
    } catch (_) {
      _stopWithError();
    } finally {
      _changing = false;
      if (mounted) setState(() {});
    }
  }

  void _stopWithError() {
    if (!mounted) return;
    _beforeRun = _elapsed;
    _startedAt = null;
    _ticker?.cancel();
    setState(() {
      _error =
          'No se ha podido conservar el progreso. Reanuda para reintentar.';
    });
    // Se intenta conservar la pausa sin ocultar el fallo original.
    unawaited(_persist().catchError((Object _) {}));
  }

  Future<void> _done() async {
    if (_syncing || !_running || _resting || _preparing) return;
    if (_timeline.indexAt(_elapsed.inSeconds) != _round ||
        _elapsed.inSeconds >= _total) {
      return _synchronise();
    }
    final id = widget.sets[_round].id;
    _syncing = true;
    try {
      if (!await widget.onIntervalsEnded({id: _wallNow})) {
        _stopWithError();
        return;
      }
      _endedIds.add(id);
      if (mounted) setState(() {});
    } catch (_) {
      _stopWithError();
    } finally {
      _syncing = false;
    }
  }

  void _signal(WorkoutCue cue) => unawaited(widget.cueService.signal(cue));

  Future<void> _synchronise() async {
    if (!mounted || _syncing || _finished) return;
    final previous = _seconds;
    final wasResting = _resting;
    final elapsed = _elapsed;
    _seconds = _timeline.limit(
      elapsed.inSeconds,
      manual: widget.manual,
      previous: previous,
    );
    if (widget.manual &&
        _running &&
        _seconds < _total &&
        _seconds == _timeline.intervals[_timeline.indexAt(previous)].end) {
      _ticker?.cancel();
      _beforeRun = Duration(seconds: _seconds);
      _startedAt = null;
      _waiting = true;
    }
    if (previous != _seconds) {
      setState(() {});
      // Un salto de reloj solo anuncia la fase actual, sin ráfagas atrasadas.
      if (_seconds >= _total) {
        _signal(WorkoutCue.workFinished);
      } else if (_preparing) {
        _signal(WorkoutCue.preparationTick);
      } else if (previous < _preparation ||
          _timeline.indexAt(previous) != _round) {
        _signal(_resting ? WorkoutCue.workFinished : WorkoutCue.workStarted);
      } else if (_resting && !wasResting) {
        // «Hecho» ya inició el descanso, aunque el minuto siga corriendo.
        // Solo una transición automática de trabajo a recuperación da el aviso.
        _signal(WorkoutCue.workFinished);
      } else if (_remaining <= 3) {
        _signal(WorkoutCue.workEndingTick);
      }
    }
    _syncing = true;
    try {
      if (_waiting) await _persist();
      final ends = <String, DateTime>{};
      for (var i = 0; i < widget.sets.length; i++) {
        final set = widget.sets[i];
        final interval = _timeline.intervals[i];
        final end = i == widget.sets.length - 1 ? _total : interval.workEnd;
        if (_seconds < end || _endedIds.contains(set.id)) continue;
        ends[set.id] = _wallNow.subtract(elapsed - Duration(seconds: end));
      }
      if (ends.isNotEmpty) {
        if (!await widget.onIntervalsEnded(ends)) {
          _stopWithError();
          return;
        }
        _endedIds.addAll(ends.keys);
        if (!mounted) {
          if (_seconds >= _total) await widget.timerStore.clear(_timerId);
          return;
        }
      }
      if (_seconds >= _total) {
        _ticker?.cancel();
        await widget.timerStore.clear(_timerId);
        if (!mounted) return;
        setState(() {
          _beforeRun = Duration(seconds: _total);
          _startedAt = null;
          _finished = true;
        });
      }
    } catch (_) {
      _stopWithError();
    } finally {
      _syncing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    final set = widget.sets[_round];
    final next = _round + 1 < widget.sets.length
        ? widget.sets[_round + 1]
        : widget.afterBlock;
    final phase = _finished
        ? '$_name completado'
        : !_hasStarted
        ? 'Listo para empezar'
        : _waiting
        ? 'Confirma para continuar'
        : !_running
        ? 'En pausa'
        : _preparing
        ? 'Prepárate…'
        : _resting
        ? 'Recuperación'
        : 'Trabajo';
    return WorkoutExecutionFrame(
      actions: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_finished && widget.review != null) ...[
            widget.review!,
            const SizedBox(height: 12),
          ],
          if (_emom && _running && !_preparing && !_resting) ...[
            OutlinedButton.icon(
              onPressed: _syncing ? null : _done,
              icon: const Icon(Icons.check),
              label: const Text('Hecho · descansar'),
            ),
            const SizedBox(height: 10),
          ],
          FilledButton.icon(
            onPressed: _finished
                ? widget.onContinue
                : _changing
                ? null
                : _toggle,
            icon: Icon(
              _finished
                  ? Icons.arrow_forward_rounded
                  : _running
                  ? Icons.pause_rounded
                  : Icons.play_arrow_rounded,
            ),
            label: Text(
              _finished
                  ? 'Continuar'
                  : _restoreFailed
                  ? 'Reintentar'
                  : _running
                  ? 'Pausar'
                  : _hasStarted
                  ? (_waiting ? 'Siguiente ejercicio' : 'Reanudar')
                  : 'Iniciar $_name',
            ),
          ),
          widget.records,
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _tabata
                ? '${widget.sets.first.blockName} · Tabata · 8 × 20/10'
                : widget.sets.first.blockName,
          ),
          const SizedBox(height: 16),
          WorkoutExerciseHeader(
            name: set.exerciseName,
            position: 'Intervalo ${_round + 1} de ${widget.sets.length}',
            imageUrl: set.imageForExecution(
              widget.exercises[set.exerciseId]?.thumbnailUrl,
            ),
            onTechnique: () => showWorkoutTechnique(context, set),
          ),
          if (!_tabata)
            Text(
              'Objetivo · ${workoutTargetLabel(set)}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: Text(
              phase,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          Semantics(
            excludeSemantics: true,
            label: '$phase, quedan $_remaining segundos',
            child: Text(
              workoutClock(
                !_hasStarted ? _timeline.intervals[_round].work : _remaining,
              ),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 64,
                fontWeight: FontWeight.w900,
                color: _resting ? Colors.greenAccent : const Color(0xFFFFA06F),
              ),
            ),
          ),
          if (next != null)
            WorkoutNextHint(current: set, next: next, emphasize: _resting)
          else if (_resting)
            const Text('Última recuperación', textAlign: TextAlign.center),
          const SizedBox(height: 12),
          Text(
            _finished
                ? 'Revisa las series antes de confirmar los resultados.'
                : widget.manual
                ? 'Confirma cada cambio para avanzar.'
                : 'Avance continuo · Revisa tus resultados al terminar.',
            textAlign: TextAlign.center,
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Colors.redAccent)),
          ],
        ],
      ),
    );
  }
}
