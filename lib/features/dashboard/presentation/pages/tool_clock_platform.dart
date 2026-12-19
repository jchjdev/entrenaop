import 'dart:convert';

import 'package:entrenaop/core/platform/screen_awake.dart';
import 'package:entrenaop/features/workouts/domain/services/workout_cue_service.dart';
import 'package:flutter/services.dart';

/// Los avisos y los cambios de fase se programan al iniciar la cuenta.
/// El mismo calendario se utiliza en ambos sistemas cuando Flutter se suspende.
class ToolClockPlan {
  ToolClockPlan({
    required this.mode,
    required this.label,
    required this.preparation,
    required this.work,
    required this.rest,
    required this.rounds,
    required this.totalSeconds,
  }) {
    if (mode == 'stopwatch') return;
    if (preparation > 0) {
      events.add(_event(0, 'Prepárate', WorkoutCue.preparationTick));
      for (var second = 1; second < preparation; second++) {
        events.add(_event(second, null, WorkoutCue.preparationTick));
      }
    }
    for (var round = 1; round <= rounds; round++) {
      final start = preparation + (round - 1) * (work + rest);
      final phase = mode == 'intervals'
          ? 'Trabajo · ronda $round de $rounds'
          : 'Cuenta atrás';
      events.add(
        _event(
          start,
          phase,
          mode == 'intervals' || preparation > 0
              ? WorkoutCue.workStarted
              : null,
        ),
      );
      events.add(_event(start + work / 2, null, WorkoutCue.halfway));
      if (round < rounds && rest > 0) {
        events.add(
          _event(
            start + work,
            'Descanso · ronda $round de $rounds',
            WorkoutCue.workFinished,
          ),
        );
      }
    }
    events.add(_event(totalSeconds, 'Terminado', WorkoutCue.workFinished));
  }

  final String mode;
  final String label;
  final int preparation;
  final int work;
  final int rest;
  final int rounds;
  final int totalSeconds;
  final events = <Map<String, Object?>>[];

  static Map<String, Object?> _event(
    num seconds,
    String? phase,
    WorkoutCue? cue,
  ) => {'at': (seconds * 1000).round(), 'phase': phase, 'cue': cue?.name};

  String encode(Duration elapsed, WorkoutCuePreferences preferences) =>
      jsonEncode({
        'mode': mode,
        'label': label,
        'total': totalSeconds * 1000,
        'elapsed': elapsed.inMilliseconds,
        'sound': preferences.soundEnabled,
        'haptics': preferences.hapticsEnabled,
        if (mode == 'intervals')
          'intervals': {
            'preparation': preparation,
            'work': work,
            'rest': rest,
            'rounds': rounds,
          },
        'events': events,
      });
}

class ToolClockPlatform {
  const ToolClockPlatform();
  static const _channel = MethodChannel('es.entrenaop/tool_clock');

  Future<void> start(
    ToolClockPlan plan,
    Duration elapsed,
    WorkoutCuePreferences preferences,
  ) async {
    await _invoke<void>('start', plan.encode(elapsed, preferences));
  }

  Future<void> background(WorkoutCuePreferences preferences) async {
    await _invoke<void>('background', {
      'sound': preferences.soundEnabled,
      'haptics': preferences.hapticsEnabled,
    });
  }

  Future<int?> foreground() => _invoke<int>('foreground');
  Future<void> refresh() async => _invoke<void>('refresh');
  Future<void> clear() async => _invoke<void>('clear');

  Future<T?> _invoke<T>(String method, [Object? arguments]) async {
    if (!ScreenAwake.supported) return null;
    try {
      return await _channel.invokeMethod<T>(method, arguments);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      // El reloj sigue midiendo aunque no se pueda mostrar la tarjeta.
      return null;
    }
  }
}
