import 'dart:async';

import 'package:entrenaop/core/presentation/running_pace_label.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:workout_core/running_step.dart';

import '../../domain/entities/workout_execution.dart';
import '../../domain/services/phone_run_plan.dart';
import '../../domain/services/phone_running.dart';
import '../bloc/phone_run_cubit.dart';
import 'workout_execution_labels.dart';

const phoneRunPrivacy =
    'Al grabar usamos tu ubicación precisa para medir distancia incluso con la pantalla bloqueada.';

bool get phoneRunSupported =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

class PhoneRunPanel extends StatefulWidget {
  const PhoneRunPanel({
    required this.createRecorder,
    required this.set,
    required this.onSave,
    required this.onManual,
    this.steps = const [],
    this.onGuidedResults,
    this.nextExercise,
    this.autoStart = false,
    super.key,
  });

  final PhoneRunCubit Function() createRecorder;
  final WorkoutExecutionSet set;
  final Future<bool> Function(WorkoutSetResultInput) onSave;
  final Future<void> Function(PhoneRunTotals) onManual;
  final List<PhoneRunStep> steps;
  final Future<bool> Function(List<PhoneRunLap>, PhoneRunLap?)? onGuidedResults;
  final String? nextExercise;
  final bool autoStart;

  @override
  State<PhoneRunPanel> createState() => PhoneRunPanelState();
}

class PhoneRunPanelState extends State<PhoneRunPanel> {
  late final PhoneRunCubit _recorder;
  bool _saving = false;
  String? _saveError;

  Future<void> _open() async {
    await _recorder.open(
      steps: widget.steps,
      softGoalSeconds: widget.set.targetDurationSeconds,
    );
    if (mounted &&
        widget.autoStart &&
        _recorder.state.phase == PhoneRunPhase.idle) {
      await _recorder.start();
    }
  }

  @override
  void initState() {
    super.initState();
    _recorder = widget.createRecorder();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_open());
      }
    });
  }

  Future<void> pause() => _recorder.pause();

  @override
  void dispose() {
    unawaited(_recorder.close());
    super.dispose();
  }

  Future<void> _save(PhoneRunTotals totals) async {
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      final saved = await widget.onSave(
        WorkoutSetResultInput(
          resultId: widget.set.id,
          actualDurationSeconds: totals.seconds,
          actualDistanceMeters: totals.distanceMeters.roundToDouble(),
        ),
      );
      if (saved) {
        await _recorder.clearCheckpoint();
      } else {
        _saveError = 'No se ha podido guardar el rodaje. Puedes reintentar.';
      }
    } catch (_) {
      _saveError = 'Revisa el resultado antes de volver a guardarlo.';
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _manual() async {
    setState(() => _saving = true);
    try {
      await pause();
      if (!mounted) return;
      final onGuidedResults = widget.onGuidedResults;
      if (onGuidedResults == null) {
        await widget.onManual(_recorder.state.totals);
      } else if (await onGuidedResults(_recorder.laps, _recorder.partial)) {
        await _recorder.clearCheckpoint().catchError((Object _) {});
      } else {
        _saveError =
            'No se han podido trasladar los parciales. Puedes reintentar.';
      }
    } catch (_) {
      _saveError =
          'No se han podido trasladar los parciales. Puedes reintentar.';
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<PhoneRunCubit, PhoneRunState>(
    bloc: _recorder,
    listenWhen: (previous, current) =>
        widget.nextExercise != null &&
        previous.phase != current.phase &&
        current.phase == PhoneRunPhase.review &&
        _recorder.laps.length == widget.steps.length,
    listener: (_, _) => unawaited(_manual()),
    builder: (context, state) {
      final totals = state.totals;
      final review = state.phase == PhoneRunPhase.review;
      final gotDistance = totals.distanceMeters > 0;
      final canSave =
          totals.seconds > 0 &&
          totals.distanceMeters >= 1 &&
          totals.distanceReliable;
      final pace = totals.paceSecondsPerKm;
      final recent = state.recentPace;
      final guided = widget.steps.isNotEmpty;
      final step = state.step;
      final recordingStep = state.phase == PhoneRunPhase.recording
          ? step
          : null;
      final hasNextStep = state.nextStep != null;
      final advanceLabel = hasNextStep || widget.nextExercise != null
          ? 'Siguiente tramo'
          : 'Terminar tramo';
      final busy = state.busy || _saving;
      final theme = Theme.of(context);
      final distance =
          NumberFormat.decimalPatternDigits(
            locale: Localizations.localeOf(context).toString(),
            decimalDigits: 2,
          ).format(
            (guided ? state.sessionDistanceMeters : totals.distanceMeters) /
                1000,
          );
      final target = widget.set.targetDurationSeconds;
      final targetPace = guided
          ? runningPaceAndSpeedLabel(step?.fastestPace, step?.slowestPace)
          : runningPaceAndSpeedLabel(
              widget.set.targetPaceMinSecondsPerKm,
              widget.set.targetPaceMaxSecondsPerKm,
            );
      final status = switch (state.phase) {
        PhoneRunPhase.loading => 'Preparando grabación…',
        PhoneRunPhase.acquiring => 'Buscando señal GPS…',
        PhoneRunPhase.recording when state.signalLost => 'Sin señal GPS',
        PhoneRunPhase.recording => 'Grabando · puedes bloquear la pantalla',
        PhoneRunPhase.stopping => 'Deteniendo GPS…',
        PhoneRunPhase.paused => 'Grabación en pausa',
        PhoneRunPhase.review => 'Grabación detenida',
        PhoneRunPhase.idle => 'Grabación con el móvil',
      };
      return ListView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        children: [
          Text(status, style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          _RunMetrics(
            pace: review ? pace : recent,
            paceLabel: review
                ? (guided ? 'Ritmo medio del tramo' : 'Ritmo medio')
                : 'Ritmo reciente',
            averagePace: review ? null : pace,
            averageLabel: guided ? 'Media del tramo' : 'Media',
            time: workoutClock(totals.seconds),
            timeLabel: guided ? 'Tiempo del tramo' : 'Tiempo activo',
            distance: guided || gotDistance ? '$distance km' : '—',
            distanceLabel: guided ? 'Distancia total' : 'Distancia',
          ),
          if (!guided && target != null) ...[
            const SizedBox(height: 12),
            Text('Objetivo de tiempo · ${workoutClock(target)}'),
          ],
          if (guided && step != null) ...[
            const SizedBox(height: 12),
            Text(
              '${step.kind.label} · ${state.stepNumber} de ${state.stepCount}',
              style: theme.textTheme.titleLarge,
            ),
            Text(switch (step.completion) {
              RunningStepCompletion.time =>
                '${workoutClock((step.seconds! - totals.seconds).clamp(0, step.seconds!))} restantes',
              RunningStepCompletion.distance =>
                '${totals.distanceMeters.round()} / ${step.meters!.round()} m',
              RunningStepCompletion.manual => 'Hasta pulsar «$advanceLabel»',
            }),
            if (targetPace != null) Text('Ritmo objetivo · $targetPace'),
            if (state.nextStep case final next?)
              Text('Después · ${next.kind.label}')
            else if (widget.nextExercise case final next?)
              Text('Después · $next'),
          ],
          if (!guided && targetPace != null)
            Text('Ritmo orientativo · $targetPace'),
          if (!totals.distanceReliable) ...[
            const SizedBox(height: 8),
            const Text(
              'Falta señal en parte de la carrera. Puedes usar el tiempo y añadir una distancia conocida en el registro manual.',
            ),
          ],
          if (!guided && review && !gotDistance && totals.distanceReliable)
            const Text(
              'Hace falta una distancia medida para guardar en esta pauta.',
            ),
          if ((_saveError ?? state.message) case final message?) ...[
            const SizedBox(height: 12),
            Text(message, style: TextStyle(color: theme.colorScheme.error)),
          ],
          const SizedBox(height: 24),
          if (guided && review)
            FilledButton.icon(
              onPressed: busy ? null : _manual,
              icon: const Icon(Icons.fact_check_outlined),
              label: const Text('Revisar parciales'),
            )
          else if (review && canSave)
            FilledButton(
              onPressed: busy ? null : () => _save(totals),
              child: Text(
                _saving ? 'Guardando…' : 'Guardar y registrar esfuerzo',
              ),
            )
          else if (recordingStep != null)
            FilledButton.icon(
              onPressed: busy
                  ? null
                  : () => _recorder.markLap(recordingStep.id),
              icon: Icon(
                hasNextStep ? Icons.arrow_forward_rounded : Icons.flag_outlined,
              ),
              label: Text(advanceLabel),
            )
          else if (state.tracking)
            FilledButton.icon(
              onPressed: busy ? null : pause,
              icon: const Icon(Icons.pause_rounded),
              label: const Text('Pausar'),
            )
          else
            FilledButton.icon(
              onPressed: busy ? null : _recorder.start,
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text(
                state.phase == PhoneRunPhase.paused
                    ? 'Reanudar'
                    : guided
                    ? 'Empezar entrenamiento'
                    : 'Iniciar GPS',
              ),
            ),
          if (recordingStep != null) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: busy ? null : pause,
              icon: const Icon(Icons.pause_rounded),
              label: const Text('Pausar'),
            ),
          ],
          if (!review &&
              (state.tracking ||
                  totals.seconds > 0 ||
                  _recorder.laps.isNotEmpty)) ...[
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: busy ? null : _recorder.review,
              child: const Text('Terminar grabación'),
            ),
          ],
          const SizedBox(height: 8),
          if (!guided || !review)
            TextButton(
              onPressed: busy ? null : _manual,
              child: Text(
                totals.seconds > 0
                    ? 'Usar el registro manual'
                    : 'Volver al registro manual',
              ),
            ),
          if (!review) ...[
            if (guided && !state.tracking)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: state.trackMode,
                onChanged: busy
                    ? null
                    : (value) => _recorder.configure(trackMode: value),
                title: const Text('Modo pista'),
                subtitle: const Text(
                  'En los tramos por distancia, pulsa el botón de avance al cruzar la línea.',
                ),
              ),
            DropdownButtonFormField<PhoneRunVoice>(
              key: ValueKey(state.voice),
              initialValue: state.voice,
              decoration: const InputDecoration(labelText: 'Avisos de voz'),
              isExpanded: true,
              items: [
                const DropdownMenuItem(
                  value: PhoneRunVoice.off,
                  child: Text('Sin voz'),
                ),
                if (guided)
                  const DropdownMenuItem(
                    value: PhoneRunVoice.series,
                    child: Text('Final de serie'),
                  ),
                DropdownMenuItem(
                  value: PhoneRunVoice.splits,
                  child: Text(
                    guided ? 'Parciales y final de serie' : 'Cada kilómetro',
                  ),
                ),
              ],
              onChanged: busy
                  ? null
                  : (value) => _recorder.configure(voice: value),
            ),
            if (guided && widget.steps.any((step) => step.fastestPace != null))
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: state.paceAlerts,
                onChanged: busy
                    ? null
                    : (value) => _recorder.configure(paceAlerts: value),
                title: const Text('Avisar si me salgo del ritmo objetivo'),
              ),
          ],
        ],
      );
    },
  );
}

class _RunMetrics extends StatelessWidget {
  const _RunMetrics({
    required this.pace,
    required this.paceLabel,
    required this.averagePace,
    required this.averageLabel,
    required this.time,
    required this.timeLabel,
    required this.distance,
    required this.distanceLabel,
  });

  final int? pace;
  final String paceLabel;
  final int? averagePace;
  final String averageLabel;
  final String time;
  final String timeLabel;
  final String distance;
  final String distanceLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    const digits = [FontFeature.tabularFigures()];
    final caption = theme.textTheme.labelLarge?.copyWith(
      color: colors.onSurfaceVariant,
    );
    final stat = theme.textTheme.titleLarge?.copyWith(fontFeatures: digits);
    final currentPace = pace;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(paceLabel, style: caption),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    currentPace == null ? '—' : workoutClock(currentPace),
                    semanticsLabel: currentPace == null
                        ? 'Ritmo pendiente'
                        : null,
                    style: theme.textTheme.displayLarge?.copyWith(
                      height: 1.08,
                      fontSize: 60,
                      fontWeight: FontWeight.w800,
                      fontFeatures: digits,
                      color: currentPace == null
                          ? colors.onSurfaceVariant
                          : colors.secondary,
                    ),
                  ),
                ),
                Text('min/km', style: caption),
              ],
            ),
            if (averagePace case final average?)
              Text(
                '$averageLabel · ${workoutClock(average)} min/km',
                style: caption,
              ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(timeLabel, style: caption),
                      Text(time, style: stat),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(distanceLabel, style: caption),
                      Text(distance, style: stat),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
