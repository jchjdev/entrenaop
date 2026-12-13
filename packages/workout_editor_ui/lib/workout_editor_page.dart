import 'package:workout_editor_ui/duration_input_formatter.dart';
import 'package:flutter/material.dart';

import 'dart:convert';
import 'dart:async';

import 'workout_editor_work.dart';
import 'editor_work_checkpoint.dart';
import 'running_editor_actions.dart';
import 'running_editor_groups.dart';
import 'running_step_card.dart';
import 'running_reorderable_steps.dart';
import 'workout_editor_card.dart';
import 'workout_reorderable_cards.dart';

import 'package:workout_core/workout_draft_codec.dart';

import 'package:entrena_ui/entrena_ui.dart';
import 'package:workout_core/workout_draft_validator.dart';
import 'package:workout_core/workout_template.dart';
import 'package:workout_core/running_workout_estimator.dart';
import 'package:workout_core/exercise_catalog_preferences.dart';
import 'package:workout_editor_ui/exercise_search_list.dart';
import 'package:workout_editor_ui/running_step_fields.dart';
import 'package:workout_editor_ui/workout_format_field.dart';
import 'package:workout_editor_ui/strength_set_fields.dart';
import 'package:workout_editor_ui/compact_field_layout.dart';

import 'workout_editor_exercise.dart';
import 'exercise_preferences_controller.dart';
import 'exercise_collections_dialog.dart';

/// Creador común: edita la receta; el consumidor aporta catálogo, guardado y salida.
/// La visibilidad y los permisos pertenecen a la aplicación y al servidor.
class WorkoutEditorPage extends StatefulWidget {
  const WorkoutEditorPage({
    super.key,
    required this.loadExercises,
    this.loadWarmups,
    required this.onSave,
    required this.onSaved,
    required this.title,
    required this.heading,
    required this.instructions,
    required this.saveLabel,
    this.wideTitle,
    this.originalTemplate,
    this.warmup = false,
    this.additionalFields,
    this.additionalStateStamp = '',
    this.emptyCatalogMessage = 'No hay ejercicios disponibles.',
    this.saveErrorMessage =
        'No se pudo guardar el borrador. Revisa permisos y conexión.',
    this.embedded = false,
    this.onCreateExercise,
    this.exercisePreferences,
    this.workBinding,
    this.initialEditorState,
    this.fixedRunningMode,
    this.fixedHybridMode = false,
    this.saveLocalDraft,
    this.onClose,
  });

  final Future<List<WorkoutEditorExercise>> Function() loadExercises;

  /// Recetas autorizadas: el consumidor aporta acceso y el editor composición.
  final Future<List<WorkoutTemplate>> Function()? loadWarmups;

  /// El consumidor crea en su catálogo autorizado y devuelve la identidad guardada.
  final Future<WorkoutEditorExercise?> Function(BuildContext)? onCreateExercise;
  final ExerciseCatalogPreferences? exercisePreferences;
  final WorkoutEditorWorkBinding? workBinding;
  final Map<String, dynamic>? initialEditorState;

  /// El acceso de carrera/fuerza del deportista conserva su modalidad.
  final bool? fixedRunningMode;
  final bool fixedHybridMode;

  /// Persistencia local aportada por el consumidor, sin SDK ni cuentas aquí.
  final Future<void> Function(Map<String, dynamic>)? saveLocalDraft;
  final VoidCallback? onClose;
  final Future<String> Function(CreatePersonalWorkoutInput) onSave;
  final ValueChanged<String> onSaved;
  final String title, heading, instructions, saveLabel;
  final String? wideTitle;
  final WorkoutTemplate? originalTemplate;
  final bool warmup;
  final bool embedded;

  /// Campos del contexto de autoría, sin trasladar su semántica al creador.
  final Widget? additionalFields;

  /// Firma del estado adicional para proteger también esos cambios al salir.
  final String additionalStateStamp;
  final String emptyCatalogMessage, saveErrorMessage;

  @override
  State<WorkoutEditorPage> createState() => _WorkoutEditorPageState();
}

class _WorkoutEditorPageState extends State<WorkoutEditorPage>
    with WidgetsBindingObserver {
  final _libraryOwner = Object();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _duration = TextEditingController();
  final _standaloneSegments = <_Segment>[_Segment()];
  List<_Segment> get _segments =>
      _activeHybridSection?.segments ?? _standaloneSegments;
  _Segment? _expandedSegment;
  _Segment? _invalidSegment;
  final _separateRepetitions = <_Segment>{};
  final _groupBreaks = <_Segment>{};
  final _standaloneBlocks = <_StrengthBlock>[_StrengthBlock()];
  List<_StrengthBlock> get _blocks =>
      _activeHybridSection?.blocks ?? _standaloneBlocks;
  _StrengthBlock? _expandedStrengthBlock;
  _Exercise? _selectedStrengthExercise;
  List<WorkoutEditorExercise> _catalog = const [];
  String? _libraryScope;
  String? _libraryLabel;
  bool _preferencesRebuildQueued = false;
  bool _running = true;
  bool _hybrid = false;
  final _hybridSections = <Map<String, dynamic>>[];
  _ActiveHybridSection? _activeHybridSection;
  bool get _editingRunning => _activeHybridSection?.running ?? _running;
  bool _busy = false;
  bool _creatingExercise = false;
  bool _loadingWarmups = false;
  String? _warmupTemplateId;
  String? _warmupName;
  bool _warmupCanBeSkipped = true;
  ExercisePreferencesController? _exercisePreferences;
  String? _error;
  WorkoutEditorWorkController? _work;
  Timer? _workTimer;
  String? _observedWork;
  String? _workLoadError;
  bool _canReopen = false;
  final _observedControllers = <TextEditingController>{};
  Future<void>? _localWrite;
  bool _localFinalized = false;

  Map<String, dynamic> _rawSnapshot() => {
    'schema': 1,
    'nameText': _name.text,
    'descriptionText': _description.text,
    'durationText': _duration.text,
    'running': _running,
    if (_hybrid)
      'hybridSections': [
        for (final (index, section) in _hybridSections.indexed)
          _activeHybridSection?.index == index
              ? _activeSectionSnapshot()
              : section,
      ],
    if (_warmupTemplateId != null) ...{
      'warmupTemplateId': _warmupTemplateId,
      'warmupName': _warmupName,
      'warmupCanBeSkipped': _warmupCanBeSkipped,
    },
    'segments': [for (final v in _standaloneSegments) v.raw],
    'blocks': [for (final block in _standaloneBlocks) _rawStrengthBlock(block)],
  };

  Map<String, dynamic> _activeSectionSnapshot() {
    final active = _activeHybridSection!;
    return {
      ..._hybridSections[active.index],
      'nameText': active.name.text,
      'segments': [for (final segment in active.segments) segment.raw],
      'blocks': [for (final block in active.blocks) _rawStrengthBlock(block)],
    };
  }

  Map<String, dynamic> _runningSnapshot() =>
      _activeHybridSection == null ? _rawSnapshot() : _activeSectionSnapshot();

  Map<String, dynamic> _rawStrengthBlock(_StrengthBlock b) => {
    'nameText': b.name.text,
    'format': b.format.name,
    'roundsText': b.rounds.text,
    'restText': b.rest.text,
    'capText': b.cap.text,
    'exercises': [
      for (final e in b.exercises)
        {
          'exerciseId': e.exerciseId,
          'targetType': e.type.name,
          'automaticSlot': e.automaticSlot,
          'customSets': e.customSets,
          'countText': e.count.text,
          'targetText': e.target.text,
          'restText': e.rest.text,
          'loadText': e.load.text,
          'rirText': e.rir.text,
          'amrapRepetitionsText': e.amrapRepetitions.text,
          'amrapRirText': e.amrapRir.text,
          'variations': [
            for (final v in e.variations.entries)
              if (v.value.hasValues)
                {
                  'setIndex': v.key,
                  'targetText': v.value.target.text,
                  'restText': v.value.rest.text,
                  'loadText': v.value.load.text,
                  'rirText': v.value.rir.text,
                },
          ],
        },
    ],
  };

  Map<String, dynamic> _workState({Map<String, dynamic>? intent}) => {
    'schema': 1,
    'editor': _rawSnapshot(),
    'context': widget.workBinding!.captureContext(),
    'intent': ?intent,
  };

  void _restoreRaw(Map<String, dynamic> raw) {
    WorkoutEditorSnapshot(raw);
    _name.text = raw['nameText'] as String;
    _description.text = raw['descriptionText'] as String;
    _duration.text = raw['durationText'] as String;
    _running = raw['running'] as bool;
    _hybrid = raw.containsKey('hybridSections');
    _hybridSections
      ..clear()
      ..addAll(
        (raw['hybridSections'] as List? ?? const []).map(
          (section) => Map<String, dynamic>.from(section as Map),
        ),
      );
    _warmupTemplateId = raw['warmupTemplateId'] as String?;
    _warmupName = raw['warmupName'] as String?;
    _warmupCanBeSkipped = raw['warmupCanBeSkipped'] != false;
    for (final v in _segments) {
      v.dispose();
    }
    _segments.clear();
    for (final row in raw['segments'] as List) {
      _segments.add(_Segment.fromRaw(row as Map));
    }
    for (final v in _blocks) {
      v.dispose();
    }
    _blocks.clear();
    _blocks.addAll(
      (raw['blocks'] as List).cast<Map>().map(_StrengthBlock.fromRaw),
    );
  }

  void _workChanged() {
    if (mounted) setState(() {});
  }

  void _observeWork() {
    if ((_work == null && widget.saveLocalDraft == null) ||
        _workLoadError != null ||
        _work?.finalizing == true ||
        _localFinalized) {
      return;
    }
    final fields = [
      _name,
      _description,
      _duration,
      if (_activeHybridSection case final active?) active.name,
      ..._recipeFields(),
    ];
    for (final field in fields) {
      if (_observedControllers.add(field)) field.addListener(_queueWork);
    }
    _queueWork();
  }

  Iterable<TextEditingController> _recipeFields() sync* {
    for (final s in _segments) {
      yield* [s.count, s.target, s.pace, s.paceMax, s.recoveryTime];
    }
    for (final b in _blocks) {
      yield* [b.name, b.rounds, b.rest, b.cap];
      for (final e in b.exercises) {
        yield* [
          e.count,
          e.target,
          e.rest,
          e.load,
          e.rir,
          e.amrapRepetitions,
          e.amrapRir,
        ];
        for (final v in e.variations.values) {
          yield* [v.target, v.rest, v.load, v.rir];
        }
      }
    }
  }

  void _queueWork() {
    if ((_work == null && widget.saveLocalDraft == null) ||
        _work?.finalizing == true ||
        _workLoadError != null ||
        _localFinalized ||
        _busy) {
      return;
    }
    if (_work == null) {
      final stamp = canonicalEditorState(_rawSnapshot());
      if (stamp == _observedWork) return;
      _observedWork = stamp;
      _workTimer?.cancel();
      _workTimer = Timer(const Duration(milliseconds: 700), _saveWork);
      return;
    }
    final state = _workState();
    final stamp = canonicalEditorState(state);
    if (stamp == _observedWork) return;
    _observedWork = stamp;
    _work!.update(state);
    _workTimer?.cancel();
    _workTimer = Timer(const Duration(milliseconds: 700), () async {
      await _saveWork();
    });
  }

  Future<bool> _saveWork() async {
    _workTimer?.cancel();
    if (_work == null) {
      if (_localFinalized || widget.saveLocalDraft == null) return true;
      final snapshot = _rawSnapshot();
      final previous = _localWrite;
      // Serializar también las escrituras locales: una antigua no puede
      // terminar después del borrado que sigue a guardar la sesión.
      final write = () async {
        try {
          await previous;
        } catch (_) {
          /* Permitir recuperar un fallo previo. */
        }
        await widget.saveLocalDraft!(snapshot);
      }();
      _localWrite = write;
      try {
        await write;
        return true;
      } catch (_) {
        return false;
      }
    }
    final work = _work!;
    if (!work.finalizing) work.update(_workState());
    try {
      await work.flush();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _saveBeforeExit() async {
    if (_workLoadError != null) return true;
    if (!await _saveWork()) throw StateError('Trabajo pendiente');
    return true;
  }

  Widget _workStatus() {
    final work = _work!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          work.finalizing
              ? 'Guardado final pendiente de confirmar. Tus datos se conservan.'
              : work.conflict
              ? 'Otra pestaña ha cambiado este trabajo. Conserva esta pantalla y abre la versión actual.'
              : work.error != null
              ? 'No se ha guardado el último cambio. Reintenta antes de cerrar.'
              : work.saving
              ? 'Guardando trabajo…'
              : work.dirty
              ? 'Cambios pendientes de guardar'
              : work.work.revision == 0
              ? 'El trabajo se guarda al empezar a editar'
              : 'Trabajo guardado · puedes retomarlo más tarde',
        ),
        if (!work.conflict)
          TextButton.icon(
            onPressed: _busy
                ? null
                : work.finalizing
                ? _save
                : _saveWork,
            icon: const Icon(Icons.cloud_upload_outlined),
            label: Text(
              work.finalizing ? 'Confirmar guardado' : 'Guardar trabajo ahora',
            ),
          ),
        if (_canReopen)
          OutlinedButton(
            onPressed: _busy
                ? null
                : () async {
                    setState(() => _busy = true);
                    try {
                      await _work!.reopen();
                      if (mounted) {
                        setState(() {
                          _canReopen = false;
                          _error = null;
                        });
                      }
                    } catch (_) {
                      if (mounted) {
                        setState(
                          () => _error = 'No se pudo volver a editar. Confirma primero el estado del guardado.',
                        );
                      }
                    } finally {
                      if (mounted) setState(() => _busy = false);
                    }
                  },
            child: const Text('Volver a editar el trabajo'),
          ),
        const SizedBox(height: 12),
      ],
    );
  }

  late String _savedStamp;
  String get _draftStamp => jsonEncode([
    _name.text,
    _description.text,
    _duration.text,
    _running,
    _hybrid,
    if (_hybrid) _rawSnapshot()['hybridSections'],
    _warmupTemplateId,
    _warmupCanBeSkipped,
    widget.additionalStateStamp,
    for (final segment in _standaloneSegments)
      [
        segment.count.text,
        segment.target.text,
        segment.pace.text,
        segment.paceMax.text,
        segment.recoveryTime.text,
        segment.byDistance,
        segment.kind?.name,
        segment.manual,
        segment.recoveryByDistance,
        segment.recovery?.name,
      ],
    for (final block in _standaloneBlocks)
      [
        block.name.text,
        block.rounds.text,
        block.rest.text,
        block.cap.text,
        block.format.name,
        for (final exercise in block.exercises)
          [
            exercise.exerciseId,
            exercise.type.name,
            exercise.customSets,
            exercise.count.text,
            exercise.target.text,
            exercise.amrapRepetitions.text,
            exercise.rest.text,
            exercise.load.text,
            exercise.rir.text,
            exercise.amrapRir.text,
            for (final entry in exercise.variations.entries)
              // Mostrar campos que heredan los valores comunes no es una edición.
              if (entry.value.hasValues)
                [
                  entry.key,
                  entry.value.target.text,
                  entry.value.rest.text,
                  entry.value.load.text,
                  entry.value.rir.text,
                ],
          ],
      ],
  ]);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _running = widget.fixedRunningMode ?? true;
    if (widget.fixedHybridMode) {
      _hybrid = true;
      _running = false;
    }
    _exercisePreferences = widget.exercisePreferences == null
        ? null
        : ExercisePreferencesController(widget.exercisePreferences!);
    _connectExercisePreferences();
    if (widget.originalTemplate case final original?) _populate(original);
    if (widget.initialEditorState case final raw?) _restoreRaw(raw);
    if (!_hybrid &&
        widget.fixedRunningMode != null &&
        _running != widget.fixedRunningMode) {
      _workLoadError =
          'El borrador pertenece a otra modalidad. Se conserva sin modificar.';
    }
    if (widget.warmup) {
      _running = false;
      for (final block in _blocks) {
        block.format = WorkoutBlockFormat.straightSets;
      }
    }
    final binding = widget.workBinding;
    if (binding != null) {
      try {
        final state = binding.work.state;
        if (binding.work.discarded) {
          throw const FormatException('Este trabajo está descartado.');
        }
        if (state.isNotEmpty) {
          if (state['schema'] != 1) {
            throw const FormatException('Trabajo incompatible.');
          }
          binding.restoreContext(
            Map<String, dynamic>.from(state['context'] as Map),
          );
          _restoreRaw(Map<String, dynamic>.from(state['editor'] as Map));
        }
        _work = WorkoutEditorWorkController(
          binding,
          state.isEmpty ? _workState() : state,
        )..addListener(_workChanged);
        _observedWork = canonicalEditorState(
          state.isEmpty ? _workState() : state,
        );
      } catch (_) {
        _workLoadError = 'No se puede recuperar este trabajo con esta versión del editor. Se conserva sin sobrescribir.';
      }
    }
    if (_segments.length == 1 &&
        !_segments.single.manual &&
        _segments.single.target.text.isEmpty) {
      _expandedSegment = _segments.single;
    }
    _expandedStrengthBlock = _blocks.firstOrNull;
    _savedStamp = _draftStamp;
    if (widget.saveLocalDraft != null) {
      _observedWork = canonicalEditorState(_rawSnapshot());
    }
    unawaited(_loadCatalog());
  }

  Future<void> _loadCatalog() => widget
      .loadExercises()
      .then((items) {
        if (mounted) {
          setState(
            () => _catalog = {
              // Los consumidores que solo aportan catálogo activo conservan
              // los nombres ya autorizados por la receta original.
              for (final block
                  in widget.originalTemplate?.blocks ?? <WorkoutBlock>[])
                for (final item in block.items)
                  item.exerciseId: WorkoutEditorExercise(
                    id: item.exerciseId,
                    name: item.exerciseName,
                    selectable: false,
                  ),
              for (final item in _catalog) item.id: item,
              for (final item in items) item.id: item,
            }.values.toList(),
          );
        }
      })
      .catchError((Object _) {
        if (mounted) {
          setState(() => _error = 'No se pudo cargar el catálogo.');
        }
      });
  @override
  void didUpdateWidget(covariant WorkoutEditorPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.exercisePreferences, widget.exercisePreferences)) {
      _exercisePreferences?.dispose();
      _exercisePreferences = widget.exercisePreferences == null
          ? null
          : ExercisePreferencesController(widget.exercisePreferences!);
      _libraryLabel = null;
      _connectExercisePreferences();
    }
  }

  void _connectExercisePreferences() {
    // El panel lateral no abre el buscador: carga su organización al entrar y
    // escucha los cambios de colecciones realizados desde el buscador.
    _exercisePreferences?.addListener(_exercisePreferencesChanged);
    _exercisePreferences?.load();
  }

  void _exercisePreferencesChanged() {
    if (!mounted || _preferencesRebuildQueued) return;
    _preferencesRebuildQueued = true;
    // El buscador puede pedir preferencias mientras construye su diálogo.
    // Agrupar las notificaciones evita reconstruir la ruta durante ese build.
    scheduleMicrotask(() {
      _preferencesRebuildQueued = false;
      if (!mounted) return;
      setState(() {
        if (_libraryLabel != null &&
            !_catalog.any(
              (item) =>
                  item.selectable &&
                  (_exercisePreferences
                          ?.labels(item.id)
                          .contains(_libraryLabel) ??
                      false),
            )) {
          _libraryLabel = null;
        }
      });
    });
  }

  void _populate(WorkoutTemplate template) {
    _name.text = template.name;
    _description.text = template.description ?? '';
    _duration.text = template.estimatedDurationMinutes?.toString() ?? '';
    _warmupTemplateId = template.warmupTemplateId;
    _warmupName = template.warmupName;
    _warmupCanBeSkipped = template.warmupCanBeSkipped;
    final mainBlocks = template.blocks.where((b) => !b.attachedWarmup).toList();
    _hybrid = isHybridWorkout(mainBlocks.map((block) => block.format));
    if (_hybrid) {
      _running = false;
      _hybridSections.clear();
      for (final block in mainBlocks) {
        final running = block.format == WorkoutBlockFormat.running;
        final segments = running
            ? block.items.single.sets.map(_Segment.fromSet).toList()
            : <_Segment>[];
        final strength = running ? null : _StrengthBlock.fromBlock(block);
        _hybridSections.add({
          'schema': 1,
          'running': running,
          'nameText': block.name,
          'descriptionText': '',
          'durationText': '',
          'segments': [for (final segment in segments) segment.raw],
          'blocks': [if (strength != null) _rawStrengthBlock(strength)],
        });
        for (final segment in segments) {
          segment.dispose();
        }
        strength?.dispose();
      }
      return;
    }
    _running =
        mainBlocks.length == 1 &&
        mainBlocks.single.format == WorkoutBlockFormat.running;
    if (_running) {
      for (final segment in _segments) {
        segment.dispose();
      }
      _segments.clear();
      for (final set in mainBlocks.single.items.single.sets) {
        if (_segments.isNotEmpty && _segments.last.matches(set)) {
          _segments.last.count.text =
              '${int.parse(_segments.last.count.text) + 1}';
        } else {
          _segments.add(_Segment.fromSet(set));
        }
      }
    } else {
      for (final block in _blocks) {
        block.dispose();
      }
      _blocks
        ..clear()
        ..addAll(mainBlocks.map(_StrengthBlock.fromBlock));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _workTimer?.cancel();
    _work?.dispose();
    _exercisePreferences?.dispose();
    _name.dispose();
    _description.dispose();
    _duration.dispose();
    _activeHybridSection?.dispose();
    for (final segment in _standaloneSegments) {
      segment.dispose();
    }
    for (final block in _standaloneBlocks) {
      block.dispose();
    }
    super.dispose();
  }

  CreatePersonalWorkoutInput _input() {
    if (_editingRunning &&
        _segments.any((s) => s.wantsPace && s.pace.text.trim().isEmpty)) {
      throw const FormatException('Indica el ritmo o selecciona Sin objetivo.');
    }
    return projectWorkoutEditorSnapshot(WorkoutEditorSnapshot(_rawSnapshot()));
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() => _invalidSegment = null);
    FocusScope.of(context).unfocus();
    try {
      if (_work?.finalizing == true) {
        setState(() {
          _busy = true;
          _error = null;
        });
        await _work!.flush();
        await _work!.finish(
          beforeAcknowledge: () {
            if (mounted) setState(() => _busy = false);
          },
        );
        return;
      }
      final input = _input();
      validateWorkoutDraft(input);
      if (!_running) {
        final retained = _catalog
            .where(
              (exercise) =>
                  !exercise.selectable &&
                  input.blocks.any(
                    (block) =>
                        block.format != WorkoutBlockFormat.running &&
                        block.exercises.any(
                          (item) => item.exerciseId == exercise.id,
                        ),
                  ),
            )
            .toList();
        if (retained.isNotEmpty) {
          throw FormatException(
            'Hay ejercicios retirados en este entrenamiento: ${retained.take(3).map((e) => e.name).join(', ')}. Sustitúyelos o recupéralos desde su biblioteca antes de guardar.',
          );
        }
      }
      setState(() {
        _busy = true;
        _error = null;
      });
      if (_work case final work?) {
        if (!await _saveWork()) throw StateError('Trabajo pendiente');
        final state = _workState(intent: workoutDraftToJson(input));
        work.update(state);
        await work.flush();
        await work.finish(
          beforeAcknowledge: () {
            if (mounted) setState(() => _busy = false);
          },
        );
        return;
      }
      _workTimer?.cancel();
      try {
        await _localWrite;
      } catch (_) {
        /* Guardar la receta sigue permitido. */
      }
      final savedId = await widget.onSave(input);
      if (mounted) {
        setState(() {
          _localFinalized = true;
          _busy = false;
          _savedStamp = _draftStamp;
        });
        widget.onSaved(savedId);
      }
    } on FormatException catch (error) {
      if (mounted) {
        setState(() => _error = error.message);
        _openInvalidRunningSegment();
      }
    } catch (error) {
      if (_work?.finalizing == true &&
          widget.workBinding!.definitiveError(error)) {
        _canReopen = true;
      }
      if (mounted) {
        setState(() => _error = widget.saveErrorMessage);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String? _runningEstimate() {
    if (!_editingRunning ||
        _segments.any(
          (segment) => !segment.manual && segment.target.text.trim().isEmpty,
        )) {
      return null;
    }
    try {
      final input = projectWorkoutEditorSnapshot(
        WorkoutEditorSnapshot(_runningSnapshot()),
      );
      final estimate = estimateRunningWorkout(
        input.blocks.single.exercises.single.sets,
      );
      if (!estimate.isComplete) {
        return _segments.any((s) => s.manual)
            ? 'Duración abierta: hay pasos hasta avance manual.'
            : 'Completa los ritmos para calcular la duración.';
      }
      final low = (estimate.minimumSeconds / 60).round();
      final high = (estimate.maximumSeconds / 60).round();
      return low == high
          ? 'Duración estimada: $low min'
          : 'Duración estimada: $low min–$high min';
    } on FormatException {
      return null;
    }
  }

  int get _runningCount =>
      _segments.fold(0, (sum, s) => sum + (int.tryParse(s.count.text) ?? 0));

  void _applyRunningAction(
    WorkoutEditorSnapshot snapshot, {
    int? expandedIndex,
  }) {
    final next = [
      for (final row in snapshot.value['segments'] as List)
        _Segment.fromRaw(row as Map),
    ];
    setState(() {
      for (final old in _segments) {
        old.dispose();
      }
      _segments
        ..clear()
        ..addAll(next);
      _expandedSegment = expandedIndex == null ? null : next[expandedIndex];
      _invalidSegment = null;
      _separateRepetitions.clear();
      _groupBreaks.clear();
      _error = null;
    });
  }

  Future<void> _repeatGroup() async {
    final snapshot = WorkoutEditorSnapshot(_runningSnapshot());
    final groups = _runningGroups;
    var count = '2';
    var first = groups.indexWhere(
      (g) =>
          _segments[g.first].kind != RunningStepKind.warmup &&
          _segments[g.first].kind != RunningStepKind.cooldown,
    );
    if (first < 0) first = 0;
    var last = groups.lastIndexWhere(
      (g) =>
          _segments[g.first].kind != RunningStepKind.warmup &&
          _segments[g.first].kind != RunningStepKind.cooldown,
    );
    if (last < first) last = first;
    var omit = false;
    String? error;
    final result = await showDialog<WorkoutEditorSnapshot>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, update) {
          final canOmit = canOmitRunningGroupRecovery(
            snapshot,
            first: groups[first].first,
            last: groups[last].last,
          );
          return AlertDialog(
            title: const Text('Repetir grupo'),
            constraints: const BoxConstraints(maxWidth: 560),
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 24,
            ),
            titlePadding: const EdgeInsets.all(16),
            contentPadding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            actionsPadding: const EdgeInsets.all(16),
            scrollable: true,
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Repite estos tramos en orden. Cada serie conserva su recuperación.',
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  key: ValueKey('group-first-$first'),
                  initialValue: first,
                  isExpanded: true,
                  itemHeight: null,
                  decoration: InputDecoration(
                    labelText: 'Desde tramo',
                    helperText:
                        (_segments[groups[first].first].kind ??
                                RunningStepKind.run)
                            .label,
                    helperMaxLines: 2,
                  ),
                  items: [
                    for (var i = 0; i < groups.length; i++)
                      DropdownMenuItem(value: i, child: Text('Tramo ${i + 1}')),
                  ],
                  onChanged: (value) => update(() {
                    if (value == null) return;
                    first = value;
                    if (last < first) last = first;
                    omit = false;
                    error = null;
                  }),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  key: ValueKey('group-last-$last'),
                  initialValue: last,
                  isExpanded: true,
                  itemHeight: null,
                  decoration: InputDecoration(
                    labelText: 'Hasta tramo',
                    helperText:
                        (_segments[groups[last].first].kind ??
                                RunningStepKind.run)
                            .label,
                    helperMaxLines: 2,
                  ),
                  items: [
                    for (var i = first; i < groups.length; i++)
                      DropdownMenuItem(value: i, child: Text('Tramo ${i + 1}')),
                  ],
                  onChanged: (value) => update(() {
                    if (value == null) return;
                    last = value;
                    omit = false;
                    error = null;
                  }),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: count,
                  onChanged: (value) => count = value,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Veces',
                    helperText: 'Incluye la primera vuelta.',
                  ),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text('Omitir último descanso'),
                  subtitle: Text(
                    canOmit
                        ? 'Solo se omite al terminar la última vuelta.'
                        : 'El grupo debe terminar en una recuperación.',
                  ),
                  value: omit,
                  onChanged: canOmit
                      ? (value) => update(() => omit = value ?? false)
                      : null,
                ),
                if (error != null)
                  Text(
                    error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: () {
                  try {
                    final next = repeatRunningEditorGroup(
                      snapshot,
                      first: groups[first].first,
                      last: groups[last].last,
                      repetitions: int.tryParse(count) ?? 0,
                      omitLastRecovery: omit,
                    );
                    Navigator.pop(dialogContext, next);
                  } on FormatException catch (failure) {
                    update(() => error = failure.message);
                  }
                },
                child: const Text('Aplicar'),
              ),
            ],
          );
        },
      ),
    );
    if (result != null && mounted) _applyRunningAction(result);
  }

  Future<void> _addPyramid() async {
    var distances = '200, 400, 600, 400, 200';
    final values = await showDialog<List<int>>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Crear pirámide'),
        content: TextFormField(
          autofocus: true,
          initialValue: distances,
          decoration: const InputDecoration(
            labelText: 'Distancias en metros',
            helperText: 'Ejemplo: 200, 400, 600, 400, 200',
          ),
          onChanged: (value) => distances = value,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final parsed = distances
                  .split(',')
                  .map((part) => int.tryParse(part.trim()))
                  .toList();
              if (parsed.isEmpty ||
                  parsed.length > 40 ||
                  parsed.any((value) => value == null || value <= 0)) {
                return;
              }
              Navigator.of(dialogContext).pop(parsed.cast<int>());
            },
            child: const Text('Añadir tramos'),
          ),
        ],
      ),
    );
    if (values == null || !mounted) return;
    final total = _segments.fold<int>(
      0,
      (sum, segment) => sum + (int.tryParse(segment.count.text) ?? 1),
    );
    if (total + values.length > 40) {
      setState(() => _error = 'La carrera no puede superar 40 tramos.');
      return;
    }
    setState(() {
      for (final distance in values) {
        _segments.add(_Segment()..target.text = '$distance');
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // El guardado final ya espera a los borradores pendientes. No encolar uno
    // nuevo al suspender durante esa operación: podría resucitarlo tras limpiarlo.
    if (_busy || _localFinalized) return;
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      if (_work != null || widget.saveLocalDraft != null) {
        unawaited(_saveWork());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    _observeWork();
    if (_workLoadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(_workLoadError!),
        ),
      );
    }
    return WorkflowDraftGuard(
      hasUnsavedChanges: () => _draftStamp != _savedStamp,
      isBusy: () => _busy || _creatingExercise,
      saveDraftBeforeExit: _work == null && widget.saveLocalDraft == null
          ? null
          : _saveBeforeExit,
      child: AbsorbPointer(
        absorbing: _busy || _creatingExercise,
        child: _work?.finalizing == true
            ? Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [_workStatus(), if (_error != null) Text(_error!)],
                ),
              )
            : _buildPage(context),
      ),
    );
  }

  Widget _buildPage(BuildContext context) => widget.embedded
      ? _editorContent()
      : Scaffold(
          appBar: AppBar(
            leading: widget.onClose == null
                ? null
                : IconButton(
                    tooltip: 'Volver',
                    onPressed: _busy ? null : widget.onClose,
                    icon: const Icon(Icons.arrow_back),
                  ),
            toolbarHeight: MediaQuery.textScalerOf(context).scale(16) > 24
                ? 128
                : null,
            title: Text(
              MediaQuery.sizeOf(context).width < 600
                  ? widget.title
                  : widget.wideTitle ?? widget.title,
              softWrap: true,
              maxLines: 3,
            ),
          ),
          body: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => FocusScope.of(context).unfocus(),
            child: _editorContent(),
          ),
        );

  Widget _modeSelector() => SegmentedButton<String>(
    key: const ValueKey('workout-mode-selector'),
    showSelectedIcon: false,
    segments: const [
      ButtonSegment(value: 'running', label: Text('Carrera')),
      ButtonSegment(value: 'strength', label: Text('Fuerza')),
      ButtonSegment(value: 'hybrid', label: Text('Híbrido')),
    ],
    selected: {_hybrid ? 'hybrid' : (_running ? 'running' : 'strength')},
    onSelectionChanged: (selection) => setState(() {
      _selectHybridSection(null);
      _hybrid = selection.first == 'hybrid';
      _running = selection.first == 'running';
    }),
  );

  Widget _saveButton() => FilledButton.icon(
    onPressed: _busy ? null : _save,
    icon: const Icon(Icons.save_outlined),
    label: Text(_busy ? 'Guardando…' : widget.saveLabel),
  );

  void _selectHybridSection(int? index) {
    final previous = _activeHybridSection;
    if (previous?.index == index) return;
    if (previous != null) {
      _hybridSections[previous.index] = _activeSectionSnapshot();
      _observedControllers.removeAll([previous.name, ..._recipeFields()]);
      _activeHybridSection = null;
      previous.dispose();
    }
    if (index != null) {
      _activeHybridSection = _ActiveHybridSection(
        index,
        _hybridSections[index],
      );
    }
    _expandedSegment = _segments.firstOrNull;
    _invalidSegment = null;
    _separateRepetitions.clear();
    _groupBreaks.clear();
    _expandedStrengthBlock = _blocks.firstOrNull;
    _selectedStrengthExercise = null;
    _error = null;
  }

  void _addHybridSection({required bool running}) {
    if (_busy || _hybridSections.length >= 40) return;
    final title = running ? 'Carrera' : 'Fuerza';
    final stage = running ? _Segment() : null;
    final block = running ? null : _StrengthBlock();
    final raw = {
      'schema': 1,
      'running': running,
      'nameText': title,
      'descriptionText': '',
      'durationText': '',
      'segments': [if (stage != null) stage.raw],
      'blocks': [if (block != null) _rawStrengthBlock(block)],
    };
    stage?.dispose();
    block?.dispose();
    setState(() {
      _hybridSections.add(raw);
      _selectHybridSection(_hybridSections.length - 1);
    });
  }

  Future<void> _repeatHybridSequence() async {
    final sections = (_rawSnapshot()['hybridSections'] as List)
        .cast<Map<String, dynamic>>();
    var first = sections.indexWhere((section) => !_hybridBookend(section));
    var last = sections.lastIndexWhere((section) => !_hybridBookend(section));
    if (first < 0) first = 0;
    if (last < first) last = sections.length - 1;
    var rounds = 2;
    final repeat = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, update) {
          final length = last - first + 1;
          final maximum = (1 + (40 - sections.length) ~/ length).clamp(1, 20);
          final options = [
            for (final (index, section) in sections.indexed)
              DropdownMenuItem(
                value: index,
                child: Text(
                  '${index + 1}. ${_hybridTitle(section)}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ];
          return AlertDialog(
            scrollable: true,
            title: const Text('Repetir bloques'),
            content: SizedBox(
              width: 400,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InputDecorator(
                    decoration: const InputDecoration(labelText: 'Desde'),
                    child: DropdownButton<int>(
                      isExpanded: true,
                      value: first,
                      items: options,
                      onChanged: (value) => update(() {
                        first = value!;
                        if (last < first) last = first;
                        rounds = 2;
                      }),
                    ),
                  ),
                  const SizedBox(height: 8),
                  InputDecorator(
                    decoration: const InputDecoration(labelText: 'Hasta'),
                    child: DropdownButton<int>(
                      isExpanded: true,
                      value: last,
                      items: options.skip(first).toList(),
                      onChanged: (value) => update(() {
                        last = value!;
                        rounds = 2;
                      }),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (maximum < 2)
                    const Text(
                      'Selecciona menos bloques para poder repetirlos.',
                    )
                  else
                    InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Rondas en total',
                      ),
                      child: DropdownButton<int>(
                        isExpanded: true,
                        value: rounds,
                        items: [
                          for (var n = 2; n <= maximum; n++)
                            DropdownMenuItem(value: n, child: Text('$n')),
                        ],
                        onChanged: (value) => update(() => rounds = value!),
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: maximum < 2
                    ? null
                    : () => Navigator.of(context).pop(true),
                child: const Text('Repetir bloques'),
              ),
            ],
          );
        },
      ),
    );
    if (!mounted || repeat != true) return;
    final range = sections.sublist(first, last + 1);
    setState(() {
      _selectHybridSection(null);
      _hybridSections.insertAll(last + 1, [
        for (var round = 1; round < rounds; round++)
          for (final section in range) Map<String, dynamic>.of(section),
      ]);
    });
  }

  RunningStepKind? _hybridPhase(Map<String, dynamic> section) {
    if (section['running'] != true) return null;
    final kinds = (section['segments'] as List)
        .cast<Map>()
        .map((step) => step['stepKind'] ?? RunningStepKind.run.name)
        .toSet();
    return kinds.length == 1
        ? RunningStepKind.values.byName(kinds.single as String)
        : RunningStepKind.run;
  }

  bool _hybridBookend(Map<String, dynamic> section) =>
      _hybridPhase(section) == RunningStepKind.warmup ||
      _hybridPhase(section) == RunningStepKind.cooldown;

  String _hybridTitle(Map<String, dynamic> section) {
    final blocks = section['blocks'] as List;
    return section['running'] == false && blocks.length == 1
        ? (blocks.single as Map)['nameText'] as String
        : section['nameText'] as String;
  }

  List<Widget> _addHybridButtons() => [
    OutlinedButton.icon(
      onPressed: _busy || _hybridSections.length >= 40
          ? null
          : () => _addHybridSection(running: true),
      icon: const Icon(Icons.directions_run_rounded),
      label: const Text('Añadir carrera'),
    ),
    OutlinedButton.icon(
      onPressed: _busy || _hybridSections.length >= 40
          ? null
          : () => _addHybridSection(running: false),
      icon: const Icon(Icons.fitness_center_rounded),
      label: const Text('Añadir fuerza'),
    ),
  ];

  String _hybridSummary(Map<String, dynamic> section) {
    if (section['running'] == true) {
      final steps = (section['segments'] as List).cast<Map>();
      return steps
          .take(3)
          .map((step) {
            final count = (int.tryParse(step['countText'] as String) ?? 1);
            final target = step['targetText'] as String;
            final pace = step['paceText'] as String;
            final paceMax = step['paceMaxText'] as String;
            final recovery = step['recoveryTimeText'] as String;
            final recoveryKind = switch (step['recoveryType']) {
              'passive' => 'pasiva',
              'walking' => 'andando',
              'jogging' => 'trotando',
              _ => null,
            };
            final distance = step['byDistance'] == true;
            final approach = step['manual'] == true
                ? 'Hasta Lap'
                : target.isEmpty
                ? (distance ? 'Distancia pendiente' : 'Tiempo pendiente')
                : '${count > 1 ? '$count × ' : ''}$target ${distance ? 'm' : 'min'}';
            return [
              approach,
              if (pace.isNotEmpty)
                '$pace${paceMax.isEmpty || paceMax == pace ? '' : '–$paceMax'} min/km',
              if (recoveryKind != null)
                'Rec. $recovery ${step['recoveryByDistance'] == true ? 'm' : 'min'} $recoveryKind',
            ].join(' · ');
          })
          .followedBy([if (steps.length > 3) '+${steps.length - 3} tramos'])
          .join('\n');
    }
    return (section['blocks'] as List)
        .cast<Map>()
        .map((block) {
          final format = WorkoutBlockFormat.values.byName(
            block['format'] as String,
          );
          final items = (block['exercises'] as List).cast<Map>();
          final names = items.map((item) {
            final name = _catalog
                .where((exercise) => exercise.id == item['exerciseId'])
                .firstOrNull
                ?.name;
            if (name == null) return 'Elegir ejercicio';
            final amrap = format == WorkoutBlockFormat.amrap;
            final target =
                (amrap && item['targetType'] != 'repetitions'
                        ? item['amrapRepetitionsText']
                        : item['targetText'])
                    as String;
            final unit = switch (amrap ? 'repetitions' : item['targetType']) {
              'duration' => 's',
              'distance' => 'm',
              _ => 'rep.',
            };
            if (target.isEmpty || format == WorkoutBlockFormat.tabata) {
              return name;
            }
            final count = int.tryParse(item['countText'] as String) ?? 1;
            final series =
                format == WorkoutBlockFormat.straightSets && count > 1
                ? '$count × '
                : '';
            final load = item['loadText'] as String;
            return '$name $series$target $unit${load.isEmpty ? '' : ' · $load kg'}';
          });
          final formatDetail = switch (format) {
            WorkoutBlockFormat.superset ||
            WorkoutBlockFormat.circuit ||
            WorkoutBlockFormat.intervals ||
            WorkoutBlockFormat.emom => ' · ${block['roundsText']} rondas',
            WorkoutBlockFormat.tabata => ' · 20 s / 10 s',
            WorkoutBlockFormat.amrap => ' · ${block['capText']} min',
            _ => '',
          };
          return '${_strengthFormatName(format)}$formatDetail\n${names.take(3).join(' / ')}${items.length > 3 ? ' / …' : ''}';
        })
        .take(3)
        .join('\n');
  }

  void _moveHybridSection(int index, int position) {
    setState(() {
      _selectHybridSection(null);
      final moved = _hybridSections.removeAt(index);
      if (position >= 0) _hybridSections.insert(position, moved);
    });
  }

  Widget _hybridEditor({required bool hasLibrary, required bool properties}) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Orden del entrenamiento',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          WorkoutReorderableCards(
            identities: [..._hybridSections],
            enabled: !_busy,
            keyPrefix: 'hybrid-block-drag-handle',
            itemLabel: 'bloque híbrido',
            onReorder: _moveHybridSection,
            itemBuilder: (_, index, handle) =>
                _hybridCard(index, properties: properties, handle: handle),
            feedbackBuilder: (_, index) =>
                _hybridCard(index, properties: properties, feedback: true),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (!hasLibrary) ..._addHybridButtons(),
              if (_hybridSections.isNotEmpty && _hybridSections.length < 40)
                TextButton.icon(
                  onPressed: _busy ? null : _repeatHybridSequence,
                  icon: const Icon(Icons.repeat_rounded),
                  label: const Text('Repetir bloques'),
                ),
            ],
          ),
        ],
      );

  Widget _hybridCard(
    int index, {
    required bool properties,
    Widget? handle,
    bool feedback = false,
  }) {
    final initial = _hybridSections[index];
    final selected = _activeHybridSection?.index == index;
    final section = selected ? _activeSectionSnapshot() : initial;
    final phase = _hybridPhase(section);
    return WorkoutEditorCard(
      key: feedback ? null : ValueKey(initial),
      index: index,
      title: _hybridTitle(section),
      summary: _hybridSummary(section),
      color: phase == null
          ? _strengthColor(WorkoutBlockFormat.straightSets)
          : _runningColor(phase),
      expanded: selected && !feedback,
      selected: selected,
      propertiesInPanel: properties,
      headerKeyPrefix: 'hybrid-block-header',
      dragHandle: handle,
      onToggle: () => setState(() {
        FocusScope.of(context).unfocus();
        _selectHybridSection(selected ? null : index);
      }),
      menu: feedback
          ? const SizedBox.shrink()
          : PopupMenuButton<int>(
              tooltip: 'Opciones del bloque ${index + 1}',
              enabled: !_busy,
              onSelected: (position) => _moveHybridSection(index, position),
              itemBuilder: (context) => [
                if (index > 0)
                  PopupMenuItem(value: index - 1, child: const Text('Subir')),
                if (index + 1 < _hybridSections.length)
                  PopupMenuItem(value: index + 1, child: const Text('Bajar')),
                const PopupMenuItem(value: -1, child: Text('Quitar bloque')),
              ],
            ),
      editor: selected && !feedback
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!properties && (_editingRunning || _blocks.length > 1))
                  _hybridNameField(),
                if (_editingRunning)
                  _catalogDrop<RunningStepKind>(
                    _runningEditor(properties: properties),
                    (_) => _runningCount < 40,
                    _insertRunningKind,
                    'Soltar para añadir un tramo',
                  )
                else
                  _strengthEditor(properties: properties),
              ],
            )
          : const SizedBox.shrink(),
    );
  }

  Widget _editorContent() => LayoutBuilder(
    builder: (context, constraints) {
      final desktop =
          ProfessionalWorkspaceScope.isDesktop(context) &&
          constraints.hasBoundedHeight;
      final hasLibrary = desktop && constraints.maxWidth >= 900;
      final properties = ProfessionalEditorWorkspace.hasInspector(
        context,
        constraints,
      );
      final embeddedFlow =
          widget.embedded && (!desktop || constraints.maxWidth < 900);
      final children = <Widget>[
        if (!desktop) ...[
          Text(
            widget.heading,
            style: widget.embedded
                ? Theme.of(context).textTheme.titleLarge
                : Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          if (widget.instructions.isNotEmpty) Text(widget.instructions),
          const SizedBox(height: 24),
        ],
        if (_work != null) _workStatus(),
        TextField(
          key: const ValueKey('workout-name'),
          controller: _name,
          maxLength: 80,
          decoration: const InputDecoration(labelText: 'Nombre de la sesión'),
        ),
        const SizedBox(height: 12),
        if (desktop)
          ExpansionTile(
            key: const PageStorageKey('workout-metadata'),
            maintainState: true,
            tilePadding: EdgeInsets.zero,
            title: const Text('Indicaciones y duración'),
            children: [
              TextField(
                key: const PageStorageKey('workout-description'),
                controller: _description,
                maxLength: 500,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Indicaciones (opcional)',
                ),
              ),
              if (!_running)
                _field(_duration, 'Duración estimada (min, opcional)', 265),
            ],
          )
        else ...[
          TextField(
            controller: _description,
            maxLength: 500,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Indicaciones (opcional)',
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (!widget.warmup &&
            widget.fixedRunningMode == null &&
            !widget.fixedHybridMode) ...[
          if (desktop) const SizedBox(height: 8),
          if (ProfessionalWorkspaceScope.isDesktop(context))
            Align(alignment: Alignment.centerLeft, child: _modeSelector())
          else
            _modeSelector(),
        ],
        if (widget.additionalFields case final fields?) ...[
          const SizedBox(height: 8),
          fields,
        ],
        if (!widget.warmup && widget.loadWarmups != null) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: _busy || _loadingWarmups ? null : _insertWarmup,
                icon: const Icon(Icons.wb_sunny_outlined),
                label: Text(
                  _loadingWarmups
                      ? 'Cargando calentamientos…'
                      : _warmupTemplateId == null
                      ? 'Elegir calentamiento'
                      : 'Cambiar calentamiento',
                ),
              ),
              if (_warmupTemplateId != null)
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => setState(() {
                          _warmupTemplateId = null;
                          _warmupName = null;
                          _warmupCanBeSkipped = true;
                        }),
                  child: const Text('Quitar calentamiento'),
                ),
            ],
          ),
          if (_warmupName case final name?) ...[
            const SizedBox(height: 8),
            Text(name),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Permitir omitir el calentamiento'),
              value: _warmupCanBeSkipped,
              onChanged: _busy
                  ? null
                  : (value) => setState(() => _warmupCanBeSkipped = value),
            ),
          ],
        ],
        const SizedBox(height: 20),
        if (_hybrid)
          _hybridEditor(hasLibrary: hasLibrary, properties: properties)
        else if (_running)
          _catalogDrop<RunningStepKind>(
            _runningEditor(properties: properties),
            (_) => _runningCount < 40,
            _insertRunningKind,
            'Soltar para añadir un tramo',
          )
        else
          _strengthEditor(properties: properties),
        if (_error != null && _invalidSegment == null) ...[
          const SizedBox(height: 16),
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: 24),
        if (!desktop)
          Align(alignment: Alignment.centerLeft, child: _saveButton()),
      ];
      final content = Center(
        child: ConstrainedBox(
          constraints: ProfessionalWorkspaceScope.pageConstraints(
            context,
            maxWidth: 900,
          ),
          child: embeddedFlow
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
                )
              : ListView(
                  key: const ValueKey('professional-editor-scroll'),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.all(desktop ? 20 : 24),
                  children: children,
                ),
        ),
      );
      return embeddedFlow
          ? content
          : ProfessionalEditorWorkspace(
              library: _hybrid
                  ? _hybridLibrary()
                  : _running
                  ? _runningLibrary()
                  : _exerciseLibrary(),
              inspector: _hybrid && _activeHybridSection == null
                  ? const ProfessionalInspector(
                      title: 'Propiedades del bloque',
                      subtitle: 'Selecciona un bloque para editarlo.',
                      children: [],
                    )
                  : _recipeInspector(),
              footer: desktop
                  ? Row(
                      children: [
                        Expanded(
                          child: Text(
                            _error ?? 'Los cambios pertenecen al borrador.',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: _error == null
                                      ? null
                                      : Theme.of(context).colorScheme.error,
                                ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        _saveButton(),
                      ],
                    )
                  : null,
              child: content,
            );
    },
  );

  Widget _hybridLibrary() => _activeHybridSection == null
      ? ProfessionalInspector(
          title: 'Bloques del entrenamiento',
          children: _addHybridButtons(),
        )
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: _addHybridButtons(),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: _editingRunning ? _runningLibrary() : _exerciseLibrary(),
            ),
          ],
        );

  Widget _hybridNameField() => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: _activeHybridSection!.name,
      decoration: InputDecoration(
        labelText: _editingRunning ? 'Nombre del bloque' : 'Nombre de la etapa',
      ),
      maxLength: 60,
      onChanged: (_) => setState(() {}),
    ),
  );

  Widget _recipeInspector() {
    if (_editingRunning) {
      final groups = _runningGroups;
      final row = groups.indexWhere(_runningGroupExpanded);
      return ProfessionalInspector(
        title: 'Propiedades del tramo',
        subtitle: row < 0
            ? 'Selecciona un tramo del lienzo.'
            : '${row + 1}. ${(_segments[groups[row].first].kind ?? RunningStepKind.run).label}',
        children: [
          if (_activeHybridSection != null) _hybridNameField(),
          if (row >= 0) _runningGroupEditor(groups[row], row),
        ],
      );
    }
    final block = _blocks.where((b) => b == _expandedStrengthBlock).firstOrNull;
    final item = block == null
        ? null
        : block.exercises
                  .where((e) => e == _selectedStrengthExercise)
                  .firstOrNull ??
              block.exercises.firstOrNull;
    return ProfessionalInspector(
      title: 'Propiedades del ejercicio',
      subtitle: block == null
          ? 'Selecciona un bloque o ejercicio del lienzo.'
          : block.name.text,
      children: [
        if (_activeHybridSection != null && _blocks.length > 1)
          _hybridNameField(),
        if (block != null) ...[
          ExpansionTile(
            key: PageStorageKey('block-properties-${identityHashCode(block)}'),
            tilePadding: EdgeInsets.zero,
            maintainState: true,
            initiallyExpanded: true,
            title: const Text('Configuración del bloque'),
            children: [_strengthSettings(block)],
          ),
          if (item != null)
            _strengthExercise(block, block.exercises.indexOf(item)),
        ],
      ],
    );
  }

  Widget _professionalExerciseRow(
    _StrengthBlock block,
    int index,
    Widget handle,
  ) {
    final item = block.exercises[index];
    final exercise = _catalog.where((e) => e.id == item.exerciseId).firstOrNull;
    final selected =
        _expandedStrengthBlock == block &&
        (item == _selectedStrengthExercise ||
            (!block.exercises.contains(_selectedStrengthExercise) &&
                index == 0));
    final detail = [
      if (block.format == WorkoutBlockFormat.straightSets)
        '${item.count.text} series'
      else if (block.format == WorkoutBlockFormat.amrap)
        '${block.cap.text} de trabajo'
      else if (block.format == WorkoutBlockFormat.tabata)
        '20 s / 10 s'
      else
        '${block.rounds.text} rondas',
      if (item.targetFor(block.format).text.isNotEmpty)
        'Objetivo: ${item.targetFor(block.format).text}',
      if (item.load.text.isNotEmpty) 'Carga: ${item.load.text}',
      if (item.customSets) 'Ajustes por serie',
    ].join(' · ');
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(
          color: selected
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).dividerColor,
        ),
      ),
      child: Row(
        children: [
          handle,
          Expanded(
            child: ListTile(
              key: ValueKey('exercise-properties-${identityHashCode(item)}'),
              selected: selected,
              title: Text(exercise?.name ?? 'Elegir ejercicio'),
              subtitle: Text(detail),
              trailing: const Icon(Icons.tune, size: 18),
              onTap: () async {
                FocusScope.of(context).unfocus();
                setState(() {
                  _expandedStrengthBlock = block;
                  _selectedStrengthExercise = item;
                });
                if (item.exerciseId == null && !_busy && !_creatingExercise) {
                  final selected = await _chooseExercise();
                  if (selected != null &&
                      mounted &&
                      block.exercises.contains(item)) {
                    setState(() => item.selectExercise(selected, block.format));
                    _exercisePreferences?.recordSelection(selected.id);
                  }
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _exerciseLibrary() => ProfessionalLibraryPane<WorkoutEditorExercise>(
    title: 'Biblioteca de ejercicios',
    items: _catalog
        .where(
          (e) =>
              e.selectable &&
              (_libraryScope == null || e.catalogScope == _libraryScope) &&
              (_libraryLabel == null ||
                  (_exercisePreferences?.labels(e.id).contains(_libraryLabel) ??
                      false)),
        )
        .toList(),
    nameOf: (e) => e.name,
    subtitleOf: (e) => [
      if (e.catalogScope != null) e.catalogScope!,
      ...e.muscleGroups,
      ...e.equipment,
    ].join(' · '),
    dragOwner: _libraryOwner,
    leadingOf: (e) => ExerciseThumbnail(url: e.thumbnailUrl, size: 32),
    filters: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_catalog.any((e) => e.selectable && e.catalogScope != null))
          DropdownButtonFormField<String>(
            key: ValueKey('library-scope:$_libraryScope'),
            initialValue: _libraryScope ?? '',
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Origen'),
            items: [
              const DropdownMenuItem(value: '', child: Text('Todos')),
              for (final scope
                  in _catalog
                      .where((e) => e.selectable)
                      .map((e) => e.catalogScope)
                      .whereType<String>()
                      .toSet())
                DropdownMenuItem(value: scope, child: Text(scope)),
            ],
            onChanged: _busy
                ? null
                : (value) => setState(
                    () => _libraryScope = value == '' ? null : value,
                  ),
          ),
        if (_exercisePreferences?.labelsLoaded == true)
          ExerciseCollectionFilter(
            collections: _catalog
                .where((e) => e.selectable)
                .expand((e) => _exercisePreferences!.labels(e.id)),
            selected: _libraryLabel,
            onChanged: (value) => setState(() => _libraryLabel = value),
          ),
        if (_exercisePreferences?.labelsError case final error?)
          TextButton(
            onPressed: _exercisePreferences!.load,
            child: Text('$error Reintentar'),
          ),
      ],
    ),
    enabled: !_busy && !_creatingExercise,
    onSelected: _chooseBlockForExercise,
    footer: const Text('Arrastra al bloque de destino o pulsa para añadir.'),
  );

  Future<void> _chooseBlockForExercise(WorkoutEditorExercise exercise) async {
    if (_busy || _creatingExercise || !exercise.selectable) return;
    final available = _blocks.where(_canReceiveExercise).toList();
    final block = available.length == 1
        ? available.single
        : await showDialog<_StrengthBlock>(
            context: context,
            builder: (context) => SimpleDialog(
              title: const Text('Añadir a un bloque'),
              children: [
                if (available.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'No hay huecos disponibles. Añade un bloque o una posición.',
                    ),
                  ),
                for (final b in available)
                  SimpleDialogOption(
                    onPressed: () => Navigator.pop(context, b),
                    child: Text('${_blocks.indexOf(b) + 1}. ${b.name.text}'),
                  ),
              ],
            ),
          );
    if (mounted && block != null) _insertCatalogExercise(block, exercise);
  }

  bool _canReceiveExercise(_StrengthBlock block) =>
      block.exercises.any((e) => e.exerciseId == null) ||
      (block.exercises.length < 20 &&
          ![
            WorkoutBlockFormat.superset,
            WorkoutBlockFormat.intervals,
            WorkoutBlockFormat.tabata,
          ].contains(block.format));

  void _insertCatalogExercise(
    _StrengthBlock block,
    WorkoutEditorExercise exercise,
  ) {
    if (_busy ||
        _creatingExercise ||
        !_blocks.contains(block) ||
        !_canReceiveExercise(block) ||
        !_catalog.any((e) => e.id == exercise.id && e.selectable)) {
      return;
    }
    setState(() {
      final slot = block.exercises
          .where((e) => e.exerciseId == null)
          .firstOrNull;
      if (slot != null) {
        // Completar un hueco conserva las series, cargas y variantes ya escritas.
        slot.selectExercise(exercise, block.format);
        _selectedStrengthExercise = slot;
      } else {
        final next = _Exercise()..selectExercise(exercise, block.format);
        block.exercises.add(next);
        _selectedStrengthExercise = next;
      }
      _expandedStrengthBlock = block;
    });
    _exercisePreferences?.recordSelection(exercise.id);
  }

  Widget _runningLibrary() => ProfessionalLibraryPane<RunningStepKind>(
    title: 'Tramos de carrera',
    items: RunningStepKind.values,
    nameOf: (kind) => kind.label,
    subtitleOf: (_) => 'Completa la distancia o la duración del entrenamiento',
    dragOwner: _libraryOwner,
    enabled: !_busy && _runningCount < 40,
    onSelected: _insertRunningKind,
    footer: const Text(
      'Añade un tramo y ordénalo con su asa. Los ritmos se definen en el entrenamiento.',
    ),
  );

  void _insertRunningKind(RunningStepKind kind) {
    if (_busy || _runningCount >= 40) return;
    setState(() {
      final next = _Segment()..kind = kind;
      _segments.add(next);
      _groupBreaks.add(next);
      _expandedSegment = next;
      _invalidSegment = null;
    });
  }

  Widget _catalogDrop<T>(
    Widget child,
    bool Function(T) accepts,
    ValueChanged<T> insert,
    String label,
  ) => DragTarget<ProfessionalLibraryDrag<T>>(
    onWillAcceptWithDetails: (details) =>
        identical(details.data.owner, _libraryOwner) &&
        !_busy &&
        !_creatingExercise &&
        accepts(details.data.value),
    onAcceptWithDetails: (details) {
      if (identical(details.data.owner, _libraryOwner) &&
          accepts(details.data.value)) {
        insert(details.data.value);
      }
    },
    builder: (context, candidates, rejected) => DecoratedBox(
      decoration: BoxDecoration(
        border: candidates.isEmpty
            ? null
            : Border.all(
                color: Theme.of(context).colorScheme.primary,
                width: 2,
              ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (candidates.isNotEmpty)
            Padding(padding: const EdgeInsets.all(12), child: Text(label)),
          child,
        ],
      ),
    ),
  );

  List<RunningEditorGroup> get _runningGroups => runningEditorGroups(
    WorkoutEditorSnapshot(_runningSnapshot()),
    separateRepetitions: {
      for (var i = 0; i < _segments.length; i++)
        if (_separateRepetitions.contains(_segments[i])) i,
    },
    breakBefore: {
      for (var i = 0; i < _segments.length; i++)
        if (_groupBreaks.contains(_segments[i])) i,
    },
  );

  void _copySegment(_Segment source, _Segment target) {
    target.target.text = source.target.text;
    target.pace.text = source.pace.text;
    target.paceMax.text = source.paceMax.text;
    target.recoveryTime.text = source.recoveryTime.text;
    target.kind = source.kind;
    target.manual = source.manual;
    target.byDistance = source.byDistance;
    target.recovery = source.recovery;
    target.recoveryByDistance = source.recoveryByDistance;
    target.paceEnabled = source.paceEnabled;
  }

  void _editGrouped(
    List<int> indices,
    void Function(_Segment) edit, {
    bool omitLastRecovery = false,
  }) {
    setState(() {
      final first = _segments[indices.first];
      edit(first);
      for (final index in indices.skip(1)) {
        _copySegment(first, _segments[index]);
        if (omitLastRecovery && index == indices.last) {
          _segments[index].recovery = null;
        }
      }
      _invalidSegment = null;
    });
  }

  void _paceMode(
    List<int> indices,
    bool value, {
    bool omitLastRecovery = false,
  }) => _editGrouped(indices, (s) {
    s.paceEnabled = value;
    if (!value) {
      s.pace.clear();
      s.paceMax.clear();
    }
  }, omitLastRecovery: omitLastRecovery);

  void _addRunningSegment(int index) => setState(() {
    final next = _Segment();
    _segments.insert(index, next);
    _expandedSegment = next;
    _groupBreaks.add(next);
    _invalidSegment = null;
  });

  void _expandRecovery(
    RunningEditorGroup group, {
    bool pace = false,
    bool manual = false,
  }) {
    FocusScope.of(context).unfocus();
    if (pace &&
        _segments[group.first].recovery == RunningRecoveryType.passive) {
      return;
    }
    try {
      var next = WorkoutEditorSnapshot(_runningSnapshot());
      // La recuperación se representa con los mismos pasos V2 de siempre,
      // pero la presentación conserva cada pareja dentro de su serie.
      for (final index in group.work.reversed) {
        if (_segments[index].recovery == null) continue;
        next = separateRunningEditorRecovery(next, index);
      }
      _applyRunningAction(next, expandedIndex: group.first);
      final paired = _runningGroups.firstWhere((g) => g.first == group.first);
      if (pace) _paceMode(paired.recovery, true);
      if (manual) {
        _editGrouped(paired.recovery, (s) {
          s.manual = true;
          s.byDistance = false;
        });
      }
    } on FormatException catch (error) {
      setState(() => _error = error.message);
    }
  }

  Future<void> _repeatRunningRow(RunningEditorGroup group) async {
    var count = '${group.repetitions}';
    String? error;
    final next = await showDialog<WorkoutEditorSnapshot>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, update) => AlertDialog(
          title: const Text('Repeticiones del tramo'),
          scrollable: true,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                initialValue: count,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Veces'),
                onChanged: (v) => count = v,
              ),
              if (error != null)
                Text(
                  error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                try {
                  Navigator.pop(
                    dialogContext,
                    resizeRunningEditorGroup(
                      WorkoutEditorSnapshot(_runningSnapshot()),
                      group,
                      int.tryParse(count) ?? 0,
                      omitLastRecovery: group.omitLastRecovery,
                    ),
                  );
                } on FormatException catch (failure) {
                  update(() => error = failure.message);
                }
              },
              child: const Text('Aplicar'),
            ),
          ],
        ),
      ),
    );
    if (next != null && mounted) {
      _applyRunningAction(next, expandedIndex: group.first);
    }
  }

  void _setOmitLastRecovery(RunningEditorGroup group, bool omit) {
    FocusScope.of(context).unfocus();
    try {
      final next = resizeRunningEditorGroup(
        WorkoutEditorSnapshot(_runningSnapshot()),
        group,
        group.repetitions,
        omitLastRecovery: omit,
      );
      _applyRunningAction(next, expandedIndex: group.first);
    } on FormatException catch (failure) {
      setState(() {
        _invalidSegment = _segments[group.first];
        _error = failure.message;
      });
    }
  }

  void _runningMenu(
    String action,
    RunningEditorGroup group,
    int row,
    List<RunningEditorGroup> groups,
  ) {
    FocusScope.of(context).unfocus();
    try {
      switch (action) {
        case 'add':
          _addRunningSegment(group.last + 1);
        case 'repeat':
          unawaited(_repeatRunningRow(group));
        case 'duplicate':
          _applyRunningAction(
            duplicateRunningEditorGroup(
              WorkoutEditorSnapshot(_runningSnapshot()),
              group,
            ),
            expandedIndex: group.last + 1,
          );
          _groupBreaks.add(_segments[group.last + 1]);
          final after = group.last + 1 + group.last - group.first + 1;
          if (after < _segments.length) _groupBreaks.add(_segments[after]);
        case 'separate':
          final length = group.last - group.first + 1;
          _applyRunningAction(
            repeatRunningEditorGroup(
              WorkoutEditorSnapshot(_runningSnapshot()),
              first: group.first,
              last: group.last,
              repetitions: 1,
            ),
            expandedIndex: group.first,
          );
          final expandedLength = group.paired ? length : group.repetitions;
          _separateRepetitions.addAll(
            _segments.sublist(group.first, group.first + expandedLength),
          );
        case 'up':
          _applyRunningAction(
            moveRunningEditorGroup(
              WorkoutEditorSnapshot(_runningSnapshot()),
              group,
              groups[row - 1],
            ),
            expandedIndex: groups[row - 1].first,
          );
        case 'down':
          final next = groups[row + 1];
          _applyRunningAction(
            moveRunningEditorGroup(
              WorkoutEditorSnapshot(_runningSnapshot()),
              group,
              next,
            ),
            expandedIndex: group.first + next.last - next.first + 1,
          );
        case 'remove':
          setState(() {
            for (final segment in _segments.sublist(
              group.first,
              group.last + 1,
            )) {
              if (_expandedSegment == segment) _expandedSegment = null;
              _separateRepetitions.remove(segment);
              _groupBreaks.remove(segment);
              segment.dispose();
            }
            _segments.removeRange(group.first, group.last + 1);
          });
      }
    } on FormatException catch (error) {
      setState(() => _error = error.message);
    }
  }

  String _measureSummary(_Segment s) => s.manual
      ? 'Hasta Lap'
      : s.target.text.trim().isEmpty
      ? 'Completa ${s.byDistance ? 'la distancia' : 'el tiempo'}'
      : '${s.target.text}${s.byDistance ? ' m' : ' min'}';
  String _paceSummary(_Segment s) => s.pace.text.trim().isEmpty
      ? (s.wantsPace ? 'Completa el ritmo' : 'Sin objetivo')
      : '${s.pace.text}${s.paceMax.text.isNotEmpty && s.paceMax.text != s.pace.text ? '–${s.paceMax.text}' : ''} min/km';
  String _runningSummary(RunningEditorGroup group) {
    final work = _segments[group.first];
    final main = '${_measureSummary(work)} · ${_paceSummary(work)}';
    if (group.paired) {
      final soft = _segments[group.recovery.first];
      return '$main\nRec. ${_measureSummary(soft)} · ${_paceSummary(soft)}${group.omitLastRecovery ? ' · sin última rec.' : ''}';
    }
    return work.recovery == null
        ? main
        : '$main\nRec. ${work.recoveryTime.text}${work.recoveryByDistance ? ' m' : ' min'} · ${work.recovery!.name == 'passive'
              ? 'Pasiva'
              : work.recovery == RunningRecoveryType.walking
              ? 'Andando'
              : 'Trote'}${group.omitLastRecovery ? ' · sin última rec.' : ''}';
  }

  Color _runningColor(RunningStepKind kind) =>
      context.readableAccent(switch (kind) {
        RunningStepKind.warmup => Colors.orange.shade300,
        RunningStepKind.cooldown => Colors.teal.shade300,
        RunningStepKind.run => Theme.of(context).colorScheme.primary,
        _ => Theme.of(context).colorScheme.outline,
      });

  Widget _runningFields(RunningEditorGroup group, {bool recovery = false}) {
    final indices = recovery ? group.recovery : group.work;
    final s = _segments[indices.first];
    final kind = s.kind ?? RunningStepKind.run;
    void edit(void Function(_Segment) change) => _editGrouped(
      indices,
      change,
      omitLastRecovery: !recovery && group.omittedAttachedRecovery,
    );
    return RunningStepFields(
      key: ValueKey('${recovery ? 'recovery' : 'work'}-fields-${group.first}'),
      adminLabels: true,
      compact: true,
      stepKind: kind,
      kindLabel: 'Tipo de paso',
      objectiveLabel: 'Objetivo',
      stepKindOptions: recovery
          ? const [
              RunningStepKind.recovery,
              RunningStepKind.rest,
              RunningStepKind.walking,
              RunningStepKind.jogging,
            ]
          : null,
      showRecovery:
          !recovery &&
          (s.recovery != null ||
              !const [
                RunningStepKind.rest,
                RunningStepKind.recovery,
              ].contains(kind)),
      onStepKindChanged: (value) => edit((s) {
        s.kind = value;
        if (value == RunningStepKind.rest) {
          s.byDistance = false;
          s.target.text = '01:00';
          s.pace.clear();
          s.paceMax.clear();
          s.paceEnabled = false;
        }
      }),
      targetType: s.manual
          ? WorkoutTargetType.manual
          : s.byDistance
          ? WorkoutTargetType.distance
          : WorkoutTargetType.duration,
      targetController: s.target,
      paceMinController: s.pace,
      paceMaxController: s.paceMax,
      paceEnabled: s.wantsPace,
      onPaceModeChanged: (value) => _paceMode(
        indices,
        value,
        omitLastRecovery: !recovery && group.omittedAttachedRecovery,
      ),
      recoveryType: s.recovery,
      recoveryByDistance: s.recoveryByDistance,
      recoveryController: s.recoveryTime,
      onEdited: () => edit((_) {}),
      onTargetTypeChanged: (value) => edit((s) {
        s.manual = value == WorkoutTargetType.manual;
        s.byDistance = value == WorkoutTargetType.distance;
        s.target.text = s.byDistance ? '1000' : '20:00';
      }),
      onRecoveryTypeChanged: (value) => edit((s) {
        s.recovery = value;
        if (value == RunningRecoveryType.passive) {
          s.recoveryByDistance = false;
          s.recoveryTime.text = '01:00';
        } else if (value != null && s.recoveryTime.text.isEmpty) {
          s.recoveryTime.text = '01:00';
        }
      }),
      onRecoveryMeasureChanged: (value) => edit((s) {
        s.recoveryByDistance = value;
        s.recoveryTime.text = value ? '200' : '01:00';
      }),
      onRecoveryPaceModeChanged:
          recovery ||
              const [
                RunningStepKind.rest,
                RunningStepKind.recovery,
              ].contains(kind)
          ? null
          : (value) {
              if (value) _expandRecovery(group, pace: true);
            },
      onRecoveryTargetTypeChanged:
          recovery ||
              const [
                RunningStepKind.rest,
                RunningStepKind.recovery,
              ].contains(kind)
          ? null
          : (value) {
              if (value == WorkoutTargetType.manual) {
                _expandRecovery(group, manual: true);
              } else {
                edit((s) {
                  s.recoveryByDistance = value == WorkoutTargetType.distance;
                  s.recoveryTime.text = s.recoveryByDistance ? '200' : '01:00';
                });
              }
            },
      recoveryEditor: !recovery && group.paired
          ? DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: Theme.of(context).colorScheme.outlineVariant,
                    width: 2,
                  ),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Recuperación',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        TextButton(
                          onPressed: () => setState(() {
                            for (final index in group.recovery.reversed) {
                              _segments.removeAt(index).dispose();
                            }
                          }),
                          child: const Text('Quitar'),
                        ),
                      ],
                    ),
                    _runningFields(group, recovery: true),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  void _openInvalidRunningSegment() {
    if (!_editingRunning) return;
    for (var i = 0; i < _segments.length; i++) {
      final segment = _segments[i];
      try {
        if (segment.wantsPace && segment.pace.text.trim().isEmpty) {
          throw const FormatException('Ritmo incompleto');
        }
        validateWorkoutDraft(
          projectWorkoutEditorSnapshot(
            WorkoutEditorSnapshot({
              ..._runningSnapshot(),
              'nameText': 'Comprobar tramo',
              'segments': [segment.raw],
            }),
          ),
        );
      } on FormatException {
        final group = _runningGroups.firstWhere(
          (g) => i >= g.first && i <= g.last,
        );
        setState(() {
          _expandedSegment = _segments[group.first];
          _invalidSegment = segment;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final target = _segments[group.first].anchor.currentContext;
          if (mounted && target != null) {
            Scrollable.ensureVisible(
              target,
              duration: const Duration(milliseconds: 180),
              alignment: .1,
            );
          }
        });
        break;
      }
    }
  }

  bool _runningGroupExpanded(RunningEditorGroup group) {
    final index = _expandedSegment == null
        ? -1
        : _segments.indexOf(_expandedSegment!);
    return index >= group.first && index <= group.last;
  }

  void _reorderRunning(int from, int to) {
    if (_busy || from == to) return;
    final groups = _runningGroups;
    if (from < 0 || to < 0 || from >= groups.length || to >= groups.length) {
      return;
    }
    final chunks = [
      for (final group in groups)
        _segments.sublist(group.first, group.last + 1),
    ];
    final moved = chunks.removeAt(from);
    chunks.insert(to, moved);
    setState(() {
      // Mover los controladores conserva texto incompleto, foco lógico y las
      // excepciones. La receta solo cambia su orden al aceptar el destino.
      _segments
        ..clear()
        ..addAll(chunks.expand((chunk) => chunk));
      _groupBreaks
        ..clear()
        ..addAll(chunks.map((chunk) => chunk.first));
    });
  }

  Widget _runningDragFeedback(BuildContext context, int row) {
    final group = _runningGroups[row];
    final kind = _segments[group.first].kind ?? RunningStepKind.run;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: _runningColor(kind), width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${kind.label}${group.repetitions > 1 ? ' × ${group.repetitions}' : ''}',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          Text(
            _runningSummary(group),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _runningGroupEditor(RunningEditorGroup group, int row) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (group.paired || group.work.length > 1)
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            key: ValueKey('running-repeat-$row'),
            onPressed: () => _repeatRunningRow(group),
            icon: const Icon(Icons.repeat),
            label: Text(
              '${group.repetitions} ${group.repetitions == 1 ? 'vez' : 'veces'}',
            ),
          ),
        )
      else
        _field(
          _segments[group.first].count,
          'Veces',
          110,
          onChanged: (_) => setState(() {}),
        ),
      if (group.repetitions > 1 &&
          (group.paired || _segments[group.first].recovery != null))
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: const Text('Omitir último descanso'),
          value: group.omitLastRecovery,
          onChanged: _busy
              ? null
              : (value) => _setOmitLastRecovery(group, value ?? false),
        ),
      const SizedBox(height: 12),
      _runningFields(group),
      if (_invalidSegment != null &&
          group.first <= _segments.indexOf(_invalidSegment!) &&
          group.last >= _segments.indexOf(_invalidSegment!))
        Text(
          _error ?? 'Revisa este tramo.',
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      const SizedBox(height: 12),
      Align(
        alignment: Alignment.centerRight,
        child: TextButton.icon(
          onPressed: () {
            FocusScope.of(context).unfocus();
            setState(() => _expandedSegment = null);
          },
          icon: const Icon(Icons.check),
          label: const Text('Listo'),
        ),
      ),
    ],
  );

  Widget _runningEditor({bool properties = false}) {
    final groups = _runningGroups;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Tramos de carrera',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Text('$_runningCount/40'),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Arrastra el asa para ordenar. Las series iguales se editan juntas.',
        ),
        const SizedBox(height: 8),
        RunningReorderableSteps(
          identities: [for (final group in groups) _segments[group.first]],
          enabled: !_busy,
          onReorder: _reorderRunning,
          feedbackBuilder: _runningDragFeedback,
          itemBuilder: (context, row, handle) => RunningStepCard(
            dragHandle: handle,
            key: _segments[groups[row].first].anchor,
            index: row,
            title:
                '${(_segments[groups[row].first].kind ?? RunningStepKind.run).label}${groups[row].repetitions > 1 ? ' × ${groups[row].repetitions}' : ''}',
            summary: _runningSummary(groups[row]),
            color: _runningColor(
              _segments[groups[row].first].kind ?? RunningStepKind.run,
            ),
            expanded: !properties && _runningGroupExpanded(groups[row]),
            propertiesInPanel: properties,
            selected: properties && _runningGroupExpanded(groups[row]),
            onToggle: () {
              FocusScope.of(context).unfocus();
              setState(
                () => _expandedSegment = _runningGroupExpanded(groups[row])
                    ? null
                    : _segments[groups[row].first],
              );
            },
            menu: PopupMenuButton<String>(
              key: ValueKey('running-step-menu-$row'),
              tooltip: 'Opciones del tramo ${row + 1}',
              onSelected: (action) =>
                  _runningMenu(action, groups[row], row, groups),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'add',
                  enabled: _runningCount < 40,
                  child: const Text('Añadir debajo'),
                ),
                PopupMenuItem(
                  value: 'duplicate',
                  enabled:
                      _runningCount +
                          groups[row].repetitions *
                              (groups[row].paired ? 2 : 1) -
                          (groups[row].paired && groups[row].omitLastRecovery
                              ? 1
                              : 0) <=
                      40,
                  child: const Text('Duplicar tramo'),
                ),
                const PopupMenuItem(
                  value: 'repeat',
                  child: Text('Cambiar repeticiones'),
                ),
                if (groups[row].repetitions > 1)
                  const PopupMenuItem(
                    value: 'separate',
                    child: Text('Editar repeticiones por separado'),
                  ),
                PopupMenuItem(
                  value: 'up',
                  enabled: row > 0,
                  child: const Text('Subir tramo'),
                ),
                PopupMenuItem(
                  value: 'down',
                  enabled: row < groups.length - 1,
                  child: const Text('Bajar tramo'),
                ),
                PopupMenuItem(
                  value: 'remove',
                  enabled: groups.length > 1,
                  child: const Text('Eliminar tramo'),
                ),
              ],
            ),
            editor: _runningGroupEditor(groups[row], row),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            TextButton.icon(
              onPressed: _runningCount >= 40
                  ? null
                  : () => _addRunningSegment(_segments.length),
              icon: const Icon(Icons.add),
              label: const Text('Añadir tramo distinto'),
            ),
            TextButton.icon(
              onPressed: () => _repeatRunningRow(groups.last),
              icon: const Icon(Icons.repeat),
              label: const Text('Repetir último'),
            ),
            TextButton.icon(
              onPressed: _repeatGroup,
              icon: const Icon(Icons.repeat),
              label: const Text('Repetir grupo'),
            ),
            TextButton.icon(
              onPressed: _addPyramid,
              icon: const Icon(Icons.stacked_line_chart),
              label: const Text('Crear pirámide'),
            ),
          ],
        ),
        if (_runningEstimate() case final estimate?)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(estimate),
          ),
      ],
    );
  }

  String _strengthFormatName(WorkoutBlockFormat format) => switch (format) {
    WorkoutBlockFormat.straightSets => 'Por series',
    WorkoutBlockFormat.superset => 'Superserie',
    WorkoutBlockFormat.circuit => 'Circuito',
    WorkoutBlockFormat.intervals => 'Intervalos',
    WorkoutBlockFormat.emom => 'EMOM',
    WorkoutBlockFormat.amrap => 'AMRAP',
    WorkoutBlockFormat.tabata => 'Tabata',
    WorkoutBlockFormat.warmUp => 'Calentamiento',
    WorkoutBlockFormat.coolDown => 'Enfriamiento',
    WorkoutBlockFormat.running => 'Carrera',
  };

  Color _strengthColor(WorkoutBlockFormat format) =>
      context.readableAccent(switch (format) {
        WorkoutBlockFormat.straightSets => const Color(0xff82b1ff),
        WorkoutBlockFormat.superset => const Color(0xffce93d8),
        WorkoutBlockFormat.circuit => const Color(0xff80cbc4),
        WorkoutBlockFormat.intervals => const Color(0xffffb74d),
        WorkoutBlockFormat.emom => const Color(0xff81d4fa),
        WorkoutBlockFormat.amrap => const Color(0xffffd54f),
        WorkoutBlockFormat.tabata => const Color(0xffef9a9a),
        WorkoutBlockFormat.warmUp => const Color(0xffffb74d),
        WorkoutBlockFormat.coolDown => const Color(0xff80cbc4),
        WorkoutBlockFormat.running => Theme.of(context).colorScheme.primary,
      });

  String _strengthSummary(_StrengthBlock block) {
    final names = block.exercises.map(
      (item) =>
          _catalog
              .where((exercise) => exercise.id == item.exerciseId)
              .map((exercise) => exercise.name)
              .firstOrNull ??
          'Elegir ejercicio',
    );
    final dose = switch (block.format) {
      WorkoutBlockFormat.tabata => '8 × 20 s / 10 s',
      WorkoutBlockFormat.amrap => '${block.cap.text} de trabajo',
      WorkoutBlockFormat.emom => '${block.rounds.text} rondas · cada minuto',
      WorkoutBlockFormat.superset ||
      WorkoutBlockFormat.circuit ||
      WorkoutBlockFormat.intervals =>
        '${block.rounds.text} rondas · descanso ${block.rest.text}',
      _ =>
        '${block.exercises.length} ${block.exercises.length == 1 ? 'ejercicio' : 'ejercicios'}',
    };
    return '$dose · ${names.take(3).join(' / ')}${names.length > 3 ? ' / …' : ''}';
  }

  void _reorderStrength(int from, int to) {
    if (_busy || from == to) return;
    // Se mueve la identidad con todos sus controladores y excepciones por serie.
    // Reconstruir desde una receta válida perdería campos aún incompletos.
    setState(() => _blocks.insert(to, _blocks.removeAt(from)));
  }

  Widget _strengthCard(
    int index, {
    Widget? handle,
    bool feedback = false,
    bool properties = false,
  }) {
    final block = _blocks[index];
    return WorkoutEditorCard(
      key: ValueKey(block),
      index: index,
      headerKeyPrefix: 'strength-block-header',
      title: '${_strengthFormatName(block.format)} · ${block.name.text}',
      summary: _strengthSummary(block),
      color: _strengthColor(block.format),
      expanded: !feedback && _expandedStrengthBlock == block,
      onToggle: () {
        FocusManager.instance.primaryFocus?.unfocus();
        setState(
          () => _expandedStrengthBlock = _expandedStrengthBlock == block
              ? null
              : block,
        );
      },
      dragHandle: handle,
      menu: feedback
          ? const SizedBox.shrink()
          : PopupMenuButton<String>(
              tooltip: 'Acciones del bloque ${index + 1}',
              onSelected: (action) {
                if (action == 'up') _reorderStrength(index, index - 1);
                if (action == 'down') _reorderStrength(index, index + 1);
                if (action == 'duplicate') {
                  setState(() {
                    final copy = block.clone();
                    _blocks.insert(index + 1, copy);
                    _expandedStrengthBlock = copy;
                  });
                }
                if (action == 'remove') {
                  setState(() {
                    _blocks.removeAt(index).dispose();
                    if (_expandedStrengthBlock == block) {
                      _expandedStrengthBlock = null;
                    }
                  });
                }
              },
              itemBuilder: (_) => [
                if (index > 0)
                  const PopupMenuItem(value: 'up', child: Text('Subir bloque')),
                if (index < _blocks.length - 1)
                  const PopupMenuItem(
                    value: 'down',
                    child: Text('Bajar bloque'),
                  ),
                if (_blocks.length < 10)
                  const PopupMenuItem(
                    value: 'duplicate',
                    child: Text('Duplicar bloque'),
                  ),
                if (_blocks.length > 1)
                  const PopupMenuItem(
                    value: 'remove',
                    child: Text('Quitar bloque'),
                  ),
              ],
            ),
      editor: feedback
          ? const SizedBox.shrink()
          : _strengthBlock(index, block, properties: properties),
    );
  }

  Widget _strengthEditor({bool properties = false}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Bloques de fuerza y acondicionamiento',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const Text(
        'Organiza el trabajo en bloques. El formato define series, rondas y descansos.',
      ),
      const SizedBox(height: 12),
      if (!_catalog.any((e) => e.selectable)) Text(widget.emptyCatalogMessage),
      WorkoutReorderableCards(
        identities: _blocks,
        keyPrefix: 'strength-drag-handle',
        itemLabel: 'bloque',
        enabled: !_busy,
        onReorder: _reorderStrength,
        feedbackBuilder: (_, index) => _strengthCard(index, feedback: true),
        itemBuilder: (_, index, handle) => _catalogDrop<WorkoutEditorExercise>(
          _strengthCard(index, handle: handle, properties: properties),
          (exercise) =>
              exercise.selectable && _canReceiveExercise(_blocks[index]),
          (exercise) => _insertCatalogExercise(_blocks[index], exercise),
          'Soltar para añadir al bloque ${index + 1}',
        ),
      ),
      TextButton.icon(
        key: const ValueKey('add-workout-block'),
        onPressed: _blocks.length >= 10
            ? null
            : () => setState(() {
                final block = _StrengthBlock();
                _blocks.add(block);
                _expandedStrengthBlock = block;
              }),
        icon: const Icon(Icons.add),
        label: const Text('Añadir bloque'),
      ),
      const SizedBox(height: 12),
      if (!ProfessionalWorkspaceScope.isDesktop(context))
        _field(_duration, 'Duración estimada (min, opcional)', 265),
    ],
  );

  Widget _strengthSettings(_StrengthBlock block) {
    final format = block.format;
    final usesRounds =
        format == WorkoutBlockFormat.superset ||
        format == WorkoutBlockFormat.circuit ||
        format == WorkoutBlockFormat.intervals ||
        format == WorkoutBlockFormat.emom;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 14,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            _field(
              block.name,
              'Nombre del bloque',
              230,
              onChanged: (_) => setState(() {}),
            ),
            if (!widget.warmup)
              SizedBox(
                width: 265,
                child: WorkoutFormatField(
                  format: format,
                  exerciseCount: block.exercises
                      .where((exercise) => !exercise.isEmptyFormatSlot)
                      .length,
                  label: 'Formato',
                  onChanged: (value) {
                    setState(() {
                      // Las posiciones automáticas vacías pertenecen al formato,
                      // no son ejercicios añadidos por el usuario. Una posición
                      // elegida o modificada se conserva siempre.
                      final unused = block.exercises
                          .where((exercise) => exercise.isEmptyFormatSlot)
                          .toList();
                      block.exercises.removeWhere(unused.contains);
                      for (final exercise in unused) {
                        exercise.dispose();
                      }
                      block.format = value;
                      final minimum = value == WorkoutBlockFormat.tabata
                          ? 8
                          : value == WorkoutBlockFormat.superset ||
                                value == WorkoutBlockFormat.circuit
                          ? 2
                          : 1;
                      while (block.exercises.length < minimum) {
                        block.exercises.add(_Exercise(automaticSlot: true));
                      }
                    });
                  },
                ),
              ),
            if (usesRounds)
              _field(
                block.rounds,
                'Rondas',
                100,
                onChanged: (_) => setState(() {}),
              ),
            if (format == WorkoutBlockFormat.superset ||
                format == WorkoutBlockFormat.circuit ||
                format == WorkoutBlockFormat.intervals)
              _field(block.rest, 'Descanso entre rondas (m:ss)', 230),
            if (format == WorkoutBlockFormat.amrap)
              _field(block.cap, 'Límite global (m:ss)', 190),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          _formatHelp(format),
          style: TextStyle(color: Theme.of(context).colorScheme.secondary),
        ),
        if ((format == WorkoutBlockFormat.tabata ||
                format == WorkoutBlockFormat.amrap) &&
            block.exercises.any((item) => item.customSets))
          const Text(
            'Los ajustes por serie no se aplican en este formato. Puedes recuperarlos volviendo al formato anterior antes de guardar.',
          ),
        if (format == WorkoutBlockFormat.amrap &&
            block.exercises.any(
              (item) => item.type != WorkoutTargetType.repetitions,
            ))
          const Text(
            'AMRAP necesita un objetivo de repeticiones. Los tiempos y distancias anteriores se conservan mientras editas; no se convierten en repeticiones.',
          ),
      ],
    );
  }

  Widget _strengthBlock(
    int index,
    _StrengthBlock block, {
    bool properties = false,
  }) {
    final format = block.format;
    final canAddExercise =
        format != WorkoutBlockFormat.tabata &&
        format != WorkoutBlockFormat.intervals &&
        format != WorkoutBlockFormat.superset &&
        block.exercises.length < 20;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!properties) _strengthSettings(block),
        const SizedBox(height: 12),
        WorkoutReorderableCards(
          key: ValueKey(block),
          identities: block.exercises,
          keyPrefix: 'strength-exercise-handle-$index',
          itemLabel: 'ejercicio',
          enabled: !_busy,
          onReorder: (from, to) => setState(
            () => block.exercises.insert(to, block.exercises.removeAt(from)),
          ),
          feedbackBuilder: (_, position) => Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              _catalog
                      .where(
                        (e) => e.id == block.exercises[position].exerciseId,
                      )
                      .map((e) => e.name)
                      .firstOrNull ??
                  'Ejercicio ${position + 1}',
            ),
          ),
          itemBuilder: (_, position, handle) => Padding(
            key: ValueKey(block.exercises[position]),
            padding: const EdgeInsets.only(bottom: 12),
            child: properties
                ? _professionalExerciseRow(block, position, handle)
                : _strengthExercise(block, position, handle: handle),
          ),
        ),
        if (canAddExercise)
          TextButton.icon(
            onPressed: () => setState(() {
              final exercise = _Exercise();
              block.exercises.add(exercise);
              _selectedStrengthExercise = exercise;
              _expandedStrengthBlock = block;
            }),
            icon: const Icon(Icons.add),
            label: const Text('Añadir ejercicio o estación'),
          ),
      ],
    );
  }

  Widget _strengthExercise(_StrengthBlock block, int index, {Widget? handle}) {
    final item = block.exercises[index];
    final format = block.format;
    final fixedRounds = format != WorkoutBlockFormat.straightSets;
    final tabata = format == WorkoutBlockFormat.tabata;
    final amrap = format == WorkoutBlockFormat.amrap;
    final targetType = amrap ? WorkoutTargetType.repetitions : item.type;
    final targetInput = item.targetFor(format);
    final rirInput = item.rirFor(format);
    final canRemove = tabata
        ? block.exercises.length > 8
        : block.exercises.length > 1;
    return Container(
      // Cada selección monta sus campos con los valores de su propia posición.
      key: ValueKey(item),
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final actions = <Widget>[
                if (block.format != WorkoutBlockFormat.tabata &&
                    block.format != WorkoutBlockFormat.intervals &&
                    block.format != WorkoutBlockFormat.superset &&
                    block.exercises.length < 20)
                  IconButton(
                    tooltip: 'Duplicar posición',
                    onPressed: () => setState(
                      () => block.exercises.insert(index + 1, item.clone()),
                    ),
                    icon: const Icon(Icons.copy_outlined),
                  ),
                if (index > 0)
                  IconButton(
                    tooltip: 'Subir posición',
                    onPressed: () => setState(() {
                      final previous = block.exercises[index - 1];
                      block.exercises[index - 1] = item;
                      block.exercises[index] = previous;
                    }),
                    icon: const Icon(Icons.arrow_upward),
                  ),
                if (index < block.exercises.length - 1)
                  IconButton(
                    tooltip: 'Bajar posición',
                    onPressed: () => setState(() {
                      final next = block.exercises[index + 1];
                      block.exercises[index + 1] = item;
                      block.exercises[index] = next;
                    }),
                    icon: const Icon(Icons.arrow_downward),
                  ),
                if (canRemove)
                  IconButton(
                    tooltip: 'Quitar posición',
                    onPressed: () => setState(
                      () => block.exercises.removeAt(index).dispose(),
                    ),
                    icon: const Icon(Icons.delete_outline),
                  ),
              ];
              final title = Text(
                tabata
                    ? 'Intervalo ${index + 1}'
                    : format == WorkoutBlockFormat.superset
                    ? 'A${index + 1}'
                    : 'Posición ${index + 1}',
                style: Theme.of(context).textTheme.titleMedium,
              );
              if (constraints.maxWidth < 440) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        ?handle,
                        Expanded(child: title),
                      ],
                    ),
                    if (actions.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 4,
                        runSpacing: 8,
                        children: actions,
                      ),
                    ],
                  ],
                );
              }
              return Row(
                children: [
                  ?handle,
                  Expanded(child: title),
                  ...actions,
                ],
              );
            },
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed:
                !_catalog.any((e) => e.selectable) &&
                    widget.onCreateExercise == null
                ? null
                : () async {
                    final selected = await _chooseExercise();
                    if (selected != null &&
                        mounted &&
                        block.exercises.contains(item)) {
                      setState(
                        () => item.selectExercise(selected, block.format),
                      );
                      _exercisePreferences?.recordSelection(selected.id);
                    }
                  },
            icon: item.exerciseId == null
                ? const Icon(Icons.search)
                : ExerciseThumbnail(
                    url: _catalog
                        .where((exercise) => exercise.id == item.exerciseId)
                        .firstOrNull
                        ?.thumbnailUrl,
                    size: 28,
                  ),
            label: Text(
              item.exerciseId == null
                  ? 'Buscar ejercicio del catálogo'
                  : 'Cambiar ejercicio · ${_catalog.where((exercise) => exercise.id == item.exerciseId).map((exercise) => exercise.name).firstOrNull ?? 'Buscar ejercicio del catálogo'}',
            ),
          ),
          if (_catalog.any(
            (exercise) =>
                exercise.id == item.exerciseId && !exercise.selectable,
          ))
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Retirado de la biblioteca · se conserva en este entrenamiento.',
              ),
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 14,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              if (!fixedRounds)
                _field(
                  item.count,
                  'Series',
                  100,
                  onChanged: (_) => setState(() {}),
                ),
              if (!tabata && !amrap)
                SizedBox(
                  width: 225,
                  child: CompactFieldLayout(
                    label: 'Objetivo',
                    child: DropdownButtonFormField<WorkoutTargetType>(
                      isExpanded: true,
                      isDense: MediaQuery.textScalerOf(context).scale(16) <= 24,
                      itemHeight: null,
                      selectedItemBuilder: (_) => [
                        for (final label in [
                          'Repeticiones',
                          'Tiempo',
                          'Metros',
                        ])
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(label),
                          ),
                      ],
                      key: ValueKey(item.type),
                      initialValue: item.type,
                      style: Theme.of(context).textTheme.bodyLarge
                          ?.copyWith(fontSize: 16),
                      decoration: const InputDecoration(),
                      items: const [
                        DropdownMenuItem(
                          value: WorkoutTargetType.repetitions,
                          child: Text('Repeticiones'),
                        ),
                        DropdownMenuItem(
                          value: WorkoutTargetType.duration,
                          child: Text('Tiempo'),
                        ),
                        DropdownMenuItem(
                          value: WorkoutTargetType.distance,
                          child: Text('Metros'),
                        ),
                      ],
                      onChanged: (value) =>
                          setState(() => item.type = value ?? item.type),
                    ),
                  ),
                ),
            ],
          ),
          if (tabata)
            const Padding(
              padding: EdgeInsets.only(top: 15),
              child: Text('20 s de trabajo · 10 s de recuperación'),
            )
          else
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (item.customSets)
                    Text(
                      'Valores comunes',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  StrengthSetFields(
                    targetType: targetType,
                    targetText: targetInput.text,
                    restText: item.rest.text,
                    loadText: item.load.text,
                    rirText: rirInput.text,
                    targetLabel: targetType == WorkoutTargetType.duration
                        ? 'Tiempo'
                        : 'Cantidad',
                    restLabel: 'Descanso',
                    loadLabel: 'Carga',
                    rirLabel: 'RIR',
                    validateNumbers: false,
                    showRest:
                        !amrap &&
                        format != WorkoutBlockFormat.emom &&
                        format != WorkoutBlockFormat.intervals,
                    onTargetChanged: (value) => _changeExerciseValue(
                      item,
                      () => targetInput.text = value,
                    ),
                    onRestChanged: (value) => _changeExerciseValue(
                      item,
                      () => item.rest.text = value,
                    ),
                    onLoadChanged: (value) => _changeExerciseValue(
                      item,
                      () => item.load.text = value,
                    ),
                    onRirChanged: (value) =>
                        setState(() => rirInput.text = value),
                  ),
                ],
              ),
            ),
          if (!tabata && !amrap) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () =>
                  setState(() => item.customSets = !item.customSets),
              icon: Icon(item.customSets ? Icons.expand_less : Icons.tune),
              label: Text(
                item.customSets
                    ? 'Ocultar objetivos por serie'
                    : 'Personalizar cada serie',
              ),
            ),
            if (item.customSets) ...[
              const Divider(height: 24),
              Text(
                'Ajustes por serie',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 6),
              const Text(
                'Rellena solo lo que cambie. «Común» usa el valor de arriba; no significa cero.',
              ),
              const SizedBox(height: 12),
              for (
                var setIndex = 0;
                setIndex <
                    (fixedRounds
                            ? int.tryParse(block.rounds.text) ?? 0
                            : int.tryParse(item.count.text) ?? 0)
                        .clamp(0, 20);
                setIndex++
              )
                _variationFields(item, setIndex, showRest: !fixedRounds),
            ],
          ],
        ],
      ),
    );
  }

  void _changeExerciseValue(_Exercise item, VoidCallback change) {
    final wasEmpty = item.isEmptyFormatSlot;
    change();
    // Actualizar los formatos disponibles al empezar a completar un hueco,
    // sin reconstruir todo el editor por cada dígito de una receta existente.
    if (wasEmpty != item.isEmptyFormatSlot) {
      setState(() {});
    }
  }

  Widget _variationFields(_Exercise item, int index, {required bool showRest}) {
    final variation = item.variations.putIfAbsent(index, _SetVariation.new);
    if (_work != null || widget.saveLocalDraft != null) {
      // Estas filas nacen durante build, después de observar los campos comunes.
      // Sus cambios deben guardar borrador aunque no provoquen otro rebuild.
      for (final field in [
        variation.target,
        variation.rest,
        variation.load,
        variation.rir,
      ]) {
        if (_observedControllers.add(field)) field.addListener(_queueWork);
      }
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Serie ${index + 1}',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 6),
          StrengthSetFields(
            key: ValueKey(variation),
            targetType: item.type,
            targetText: variation.target.text,
            restText: variation.rest.text,
            loadText: variation.load.text,
            rirText: variation.rir.text,
            targetLabel: 'Objetivo',
            restLabel: 'Descanso',
            loadLabel: 'Carga',
            rirLabel: 'RIR',
            targetOptional: true,
            restOptional: true,
            inheritEmptyValues: true,
            validateNumbers: false,
            showRest: showRest,
            onTargetChanged: (value) => variation.target.text = value,
            onRestChanged: (value) => variation.rest.text = value,
            onLoadChanged: (value) => variation.load.text = value,
            onRirChanged: (value) => setState(() => variation.rir.text = value),
          ),
        ],
      ),
    );
  }

  Future<void> _insertWarmup() async {
    if (_busy || _loadingWarmups) return;
    setState(() => _loadingWarmups = true);
    try {
      final recipes = await widget.loadWarmups!();
      if (!mounted || _busy) return;
      final available = _catalog
          .where((e) => e.selectable)
          .map((e) => e.id)
          .toSet();
      final options = recipes
          .where(
            (t) =>
                t.blocks.isNotEmpty &&
                t.blocks.every(
                  (b) =>
                      b.format != WorkoutBlockFormat.running &&
                      b.items.isNotEmpty &&
                      b.items.every((i) => available.contains(i.exerciseId)),
                ),
          )
          .toList();
      final chosen = await showDialog<WorkoutTemplate>(
        context: context,
        builder: (dialog) => SimpleDialog(
          title: const Text('Elegir calentamiento'),
          children: [
            if (options.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'No hay calentamientos compatibles con los ejercicios disponibles.',
                ),
              ),
            for (final private in [true, false])
              if (options.any((t) => t.isPrivateWarmup == private)) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 4),
                  child: Text(
                    private ? 'Mis calentamientos' : 'EntrenaOP',
                    style: Theme.of(dialog).textTheme.titleSmall,
                  ),
                ),
                for (final template in options.where(
                  (t) => t.isPrivateWarmup == private,
                ))
                  SimpleDialogOption(
                    onPressed: () => Navigator.pop(dialog, template),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(template.name),
                    ),
                  ),
              ],
          ],
        ),
      );
      if (chosen == null || !mounted || _busy) return;
      setState(() {
        _warmupTemplateId = chosen.id;
        _warmupName = chosen.name;
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'No se pudieron cargar los calentamientos. Vuelve a intentarlo.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _loadingWarmups = false);
    }
  }

  Future<WorkoutEditorExercise?> _chooseExercise() async {
    final preferences = _exercisePreferences;
    var create = false;
    String? scope;
    final available = _catalog.where((e) => e.selectable).toList();
    final scopes = available
        .map((e) => e.catalogScope)
        .whereType<String>()
        .toSet();
    if (scopes.contains('EntrenaOP') || scopes.contains('Míos')) {
      scopes.addAll({'EntrenaOP', 'Míos'});
    }
    final selected = await showDialog<WorkoutEditorExercise>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, changeScope) => AlertDialog(
          title: const Text('Buscar ejercicio'),
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 20,
          ),
          titlePadding: const EdgeInsets.all(16),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          actionsPadding: const EdgeInsets.all(12),
          content: SizedBox(
            width: 480,
            height: 430,
            child: Column(
              children: [
                if (scopes.isNotEmpty) ...[
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final label in <String?>[null, ...scopes])
                        ChoiceChip(
                          label: Text(label ?? 'Todos'),
                          selected: scope == label,
                          onSelected: (_) => changeScope(() => scope = label),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                Expanded(
                  child: ExerciseSearchList<WorkoutEditorExercise>(
                    searchLabel: scopes.isEmpty
                        ? 'Buscar por nombre, músculo o material'
                        : 'Buscar',
                    exercises: scope == null
                        ? available
                        : available
                              .where((e) => e.catalogScope == scope)
                              .toList(),
                    idOf: (exercise) => exercise.id,
                    preferences: preferences,
                    nameOf: (exercise) => exercise.name,
                    searchTermsOf: (exercise) => [
                      exercise.name,
                      ...exercise.muscleGroups,
                      ...exercise.equipment,
                    ],
                    thumbnailOf: (exercise) => exercise.thumbnailUrl,
                    muscleGroupsOf: (exercise) => exercise.muscleGroups,
                    equipmentOf: (exercise) => exercise.equipment,
                    subtitleOf: (exercise) => [
                      if (exercise.catalogScope != null) exercise.catalogScope!,
                      ...exercise.muscleGroups,
                      ...exercise.equipment,
                    ].join(' · '),
                    onSelected: (exercise) =>
                        Navigator.of(dialogContext).pop(exercise),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            if (widget.onCreateExercise != null)
              TextButton.icon(
                onPressed: () {
                  create = true;
                  Navigator.of(dialogContext).pop();
                },
                icon: const Icon(Icons.add),
                label: const Text('Crear ejercicio'),
              ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancelar'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || !identical(preferences, _exercisePreferences)) return null;
    if (!create) return selected;
    setState(() {
      _creatingExercise = true;
      _error = null;
    });
    try {
      final created = await widget.onCreateExercise!(context);
      if (!mounted || !identical(preferences, _exercisePreferences)) {
        return null;
      }
      if (created != null && mounted) {
        setState(
          () => _catalog = {
            for (final exercise in _catalog) exercise.id: exercise,
            created.id: created,
          }.values.toList(),
        );
      }
      return created;
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              'No se pudo crear el ejercicio. La sesión conserva tus cambios.',
        );
      }
      return null;
    } finally {
      if (mounted) setState(() => _creatingExercise = false);
    }
  }

  String _formatHelp(WorkoutBlockFormat format) => switch (format) {
    WorkoutBlockFormat.straightSets =>
      'Cada ejercicio tiene sus propias series y descansos.',
    WorkoutBlockFormat.superset =>
      'Dos ejercicios alternados; una serie de cada uno por ronda.',
    WorkoutBlockFormat.circuit =>
      'Estaciones en orden; una pasada completa por ronda.',
    WorkoutBlockFormat.intervals =>
      'Un ejercicio repetido por rondas con descanso entre ellas.',
    WorkoutBlockFormat.emom =>
      'Cada estación ocupa un minuto; las rondas repiten la secuencia.',
    WorkoutBlockFormat.amrap =>
      'Tantas vueltas como sea posible hasta el límite global.',
    WorkoutBlockFormat.tabata =>
      'Ocho intervalos fijos de 20 s de trabajo y 10 s de recuperación.',
    _ => '',
  };

  Widget _field(
    TextEditingController controller,
    String label,
    double width, {
    ValueChanged<String>? onChanged,
  }) {
    final clock = label.contains('m:ss');
    final text = label.startsWith('Nombre');
    final minutes = label.contains('(min, opcional)');
    final caption =
        (label.startsWith('Descanso entre rondas') ? 'Descanso' : label)
            .replaceAll(' (m:ss)', '')
            .replaceAll(' (min, opcional)', '');
    final painter = TextPainter(
      text: TextSpan(
        text: caption,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 14),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final minimumWidth = painter.width + 24;
    painter.dispose();
    return SizedBox(
      // El texto puede vivir dentro de un desplegable con estado persistente.
      key: PageStorageKey(controller),
      width: width < minimumWidth ? minimumWidth : width,
      child: Padding(
        padding: EdgeInsets.only(
          top: MediaQuery.textScalerOf(context).scale(8),
        ),
        child: TextField(
          key: ValueKey('editor-field-$label'),
          controller: controller,
          onChanged: onChanged,
          keyboardType: text
              ? TextInputType.text
              : const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: clock ? const [DurationInputFormatter()] : null,
          decoration: InputDecoration(
            labelText: caption,
            hintText: clock ? '00:00' : null,
            helperText: label.startsWith('Descanso entre rondas')
                ? 'Vacío equivale a 00:00'
                : clock
                ? 'min:seg'
                : minutes
                ? 'min · opcional'
                : null,
          ),
        ),
      ),
    );
  }
}

class _Segment {
  _Segment();
  final anchor = GlobalKey();
  bool paceEnabled = false;
  bool get wantsPace =>
      paceEnabled ||
      pace.text.trim().isNotEmpty ||
      paceMax.text.trim().isNotEmpty;

  factory _Segment.fromRaw(Map row) => _Segment()
    ..count.text = row['countText'] as String
    ..target.text = row['targetText'] as String
    ..pace.text = row['paceText'] as String
    ..paceMax.text = row['paceMaxText'] as String
    ..paceEnabled =
        (row['paceText'] as String).isNotEmpty ||
        (row['paceMaxText'] as String).isNotEmpty
    ..recoveryTime.text = row['recoveryTimeText'] as String
    ..kind = row['stepKind'] == null
        ? null
        : RunningStepKind.values.byName(row['stepKind'] as String)
    ..manual = row['manual'] == true
    ..byDistance = row['byDistance'] as bool
    ..recoveryByDistance = row['recoveryByDistance'] as bool
    ..recovery = row['recoveryType'] == null
        ? null
        : RunningRecoveryType.values.byName(row['recoveryType'] as String);

  Map<String, dynamic> get raw => {
    'countText': count.text,
    'targetText': target.text,
    'paceText': pace.text,
    'paceMaxText': paceMax.text,
    'recoveryTimeText': recoveryTime.text,
    'byDistance': byDistance,
    if (kind != null) 'stepKind': kind!.name,
    if (manual) 'manual': true,
    'recoveryByDistance': recoveryByDistance,
    'recoveryType': recovery?.name,
  };

  factory _Segment.fromSet(WorkoutSet set) {
    final segment = _Segment();
    segment.kind = set.runningStep?.kind;
    segment.manual =
        set.runningStep?.completion == RunningStepCompletion.manual;
    segment.byDistance = set.targetDistanceMeters != null;
    segment.target.text = set.targetDistanceMeters != null
        ? _number(set.targetDistanceMeters!)
        : _time(set.targetDurationSeconds ?? 0);
    segment.pace.text = set.targetPaceMinSecondsPerKm == null
        ? ''
        : _time(set.targetPaceMinSecondsPerKm!);
    segment.paceMax.text =
        set.targetPaceMaxSecondsPerKm == null ||
            set.targetPaceMaxSecondsPerKm == set.targetPaceMinSecondsPerKm
        ? ''
        : _time(set.targetPaceMaxSecondsPerKm!);
    segment.paceEnabled =
        segment.pace.text.isNotEmpty || segment.paceMax.text.isNotEmpty;
    segment.recovery = set.recoveryType;
    segment.recoveryByDistance = set.recoveryDistanceMeters != null;
    segment.recoveryTime.text = set.recoveryDistanceMeters != null
        ? _number(set.recoveryDistanceMeters!)
        : _time(set.recoveryDurationSeconds ?? 60);
    return segment;
  }

  bool matches(WorkoutSet set) =>
      kind == set.runningStep?.kind &&
      manual == (set.runningStep?.completion == RunningStepCompletion.manual) &&
      byDistance == (set.targetDistanceMeters != null) &&
      target.text ==
          (set.targetDistanceMeters != null
              ? _number(set.targetDistanceMeters!)
              : _time(set.targetDurationSeconds ?? 0)) &&
      pace.text ==
          (set.targetPaceMinSecondsPerKm == null
              ? ''
              : _time(set.targetPaceMinSecondsPerKm!)) &&
      paceMax.text ==
          (set.targetPaceMaxSecondsPerKm == null ||
                  set.targetPaceMaxSecondsPerKm == set.targetPaceMinSecondsPerKm
              ? ''
              : _time(set.targetPaceMaxSecondsPerKm!)) &&
      recovery == set.recoveryType &&
      recoveryByDistance == (set.recoveryDistanceMeters != null) &&
      recoveryTime.text ==
          (set.recoveryDistanceMeters != null
              ? _number(set.recoveryDistanceMeters!)
              : _time(set.recoveryDurationSeconds ?? 60));

  final count = TextEditingController(text: '1');
  final target = TextEditingController();
  final pace = TextEditingController();
  final paceMax = TextEditingController();
  final recoveryTime = TextEditingController(text: '01:00');
  RunningStepKind? kind = RunningStepKind.run;
  bool manual = false;
  bool byDistance = true;
  bool recoveryByDistance = false;
  RunningRecoveryType? recovery;

  void dispose() {
    count.dispose();
    target.dispose();
    pace.dispose();
    paceMax.dispose();
    recoveryTime.dispose();
  }
}

class _ActiveHybridSection {
  _ActiveHybridSection(this.index, Map<String, dynamic> raw)
    : running = raw['running'] as bool,
      name = TextEditingController(text: raw['nameText'] as String),
      segments = (raw['segments'] as List)
          .cast<Map>()
          .map(_Segment.fromRaw)
          .toList(),
      blocks = (raw['blocks'] as List)
          .cast<Map>()
          .map(_StrengthBlock.fromRaw)
          .toList();

  final int index;
  final bool running;
  final TextEditingController name;
  final List<_Segment> segments;
  final List<_StrengthBlock> blocks;

  void dispose() {
    name.dispose();
    for (final segment in segments) {
      segment.dispose();
    }
    for (final block in blocks) {
      block.dispose();
    }
  }
}

class _StrengthBlock {
  _StrengthBlock();

  _StrengthBlock clone() {
    final copy = _StrengthBlock();
    copy.name.text = name.text;
    copy.rounds.text = rounds.text;
    copy.rest.text = rest.text;
    copy.cap.text = cap.text;
    copy.format = format;
    copy.exercises.single.dispose();
    copy.exercises
      ..clear()
      ..addAll(exercises.map((e) => e.clone(preserveAutomaticSlot: true)));
    return copy;
  }

  factory _StrengthBlock.fromBlock(WorkoutBlock source) {
    final block = _StrengthBlock();
    block.name.text = source.name;
    block.format = source.format;
    block.rounds.text = source.rounds.toString();
    block.rest.text = formatDurationSeconds(source.restAfterSeconds);
    block.cap.text = formatDurationSeconds(source.timeCapSeconds ?? 600);
    for (final exercise in block.exercises) {
      exercise.dispose();
    }
    block.exercises
      ..clear()
      ..addAll(source.items.map(_Exercise.fromItem));
    return block;
  }

  factory _StrengthBlock.fromRaw(Map row) {
    final block = _StrengthBlock()
      ..name.text = row['nameText'] as String
      ..format = WorkoutBlockFormat.values.byName(row['format'] as String)
      ..rounds.text = row['roundsText'] as String
      ..rest.text = row['restText'] as String
      ..cap.text = row['capText'] as String;
    block.exercises.single.dispose();
    block.exercises.clear();
    for (final raw in row['exercises'] as List) {
      final item = _Exercise(automaticSlot: raw['automaticSlot'] as bool)
        ..exerciseId = raw['exerciseId'] as String?
        ..type = WorkoutTargetType.values.byName(raw['targetType'] as String)
        ..customSets = raw['customSets'] as bool
        ..count.text = raw['countText'] as String
        ..target.text = raw['targetText'] as String
        ..rest.text = raw['restText'] as String
        ..load.text = raw['loadText'] as String
        ..rir.text = raw['rirText'] as String
        ..amrapRepetitions.text = raw['amrapRepetitionsText'] as String
        ..amrapRir.text = raw['amrapRirText'] as String;
      for (final variation in raw['variations'] as List) {
        item.variations[variation['setIndex'] as int] = _SetVariation()
          ..target.text = variation['targetText'] as String
          ..rest.text = variation['restText'] as String
          ..load.text = variation['loadText'] as String
          ..rir.text = variation['rirText'] as String;
      }
      block.exercises.add(item);
    }
    return block;
  }

  final name = TextEditingController(text: 'Fuerza');
  final rounds = TextEditingController(text: '3');
  final rest = TextEditingController(text: '01:00');
  final cap = TextEditingController(text: '10:00');
  final exercises = <_Exercise>[_Exercise()];
  WorkoutBlockFormat format = WorkoutBlockFormat.straightSets;

  void dispose() {
    name.dispose();
    rounds.dispose();
    rest.dispose();
    cap.dispose();
    for (final exercise in exercises) {
      exercise.dispose();
    }
  }
}

class _Exercise {
  _Exercise({this.automaticSlot = false});

  _Exercise clone({bool preserveAutomaticSlot = false}) {
    final copy =
        _Exercise(automaticSlot: preserveAutomaticSlot && automaticSlot)
          ..exerciseId = exerciseId
          ..type = type
          ..customSets = customSets;
    copy.count.text = count.text;
    copy.target.text = target.text;
    copy.amrapRepetitions.text = amrapRepetitions.text;
    copy.amrapRir.text = amrapRir.text;
    copy.rest.text = rest.text;
    copy.load.text = load.text;
    copy.rir.text = rir.text;
    for (final entry in variations.entries) {
      copy.variations[entry.key] = _SetVariation()
        ..target.text = entry.value.target.text
        ..rest.text = entry.value.rest.text
        ..load.text = entry.value.load.text
        ..rir.text = entry.value.rir.text;
    }
    return copy;
  }

  final bool automaticSlot;

  bool get isEmptyFormatSlot =>
      automaticSlot &&
      exerciseId == null &&
      type == WorkoutTargetType.repetitions &&
      !customSets &&
      count.text == '3' &&
      target.text.trim().isEmpty &&
      amrapRepetitions.text.trim().isEmpty &&
      rest.text == '60' &&
      load.text.trim().isEmpty &&
      rir.text.trim().isEmpty &&
      amrapRir.text.trim().isEmpty &&
      !variations.values.any((variation) => variation.hasValues);

  factory _Exercise.fromItem(WorkoutItem source) {
    final exercise = _Exercise()..exerciseId = source.exerciseId;
    if (source.sets.isEmpty) return exercise;
    final first = source.sets.first;
    exercise.count.text = source.sets.length.toString();
    exercise.type = first.targetDurationSeconds != null
        ? WorkoutTargetType.duration
        : first.targetDistanceMeters != null
        ? WorkoutTargetType.distance
        : WorkoutTargetType.repetitions;
    String targetText(WorkoutSet set) => switch (exercise.type) {
      WorkoutTargetType.duration => '${set.targetDurationSeconds ?? 0}',
      WorkoutTargetType.distance => _number(set.targetDistanceMeters ?? 0),
      _ => '${set.targetReps ?? 0}',
    };
    exercise.target.text = targetText(first);
    exercise.rest.text = first.restAfterSeconds.toString();
    final commonLoad = source.sets.any((s) => s.targetLoadKg == null)
        ? null
        : first.targetLoadKg;
    final commonRir = source.sets.any((s) => s.targetRir == null)
        ? null
        : first.targetRir;
    exercise.load.text = commonLoad?.toString() ?? '';
    exercise.rir.text = commonRir?.toString() ?? '';
    for (var index = 0; index < source.sets.length; index++) {
      final set = source.sets[index];
      if (targetText(set) != exercise.target.text ||
          set.restAfterSeconds != first.restAfterSeconds ||
          set.targetLoadKg != commonLoad ||
          set.targetRir != commonRir) {
        exercise.customSets = true;
        final variation = exercise.variations.putIfAbsent(
          index,
          _SetVariation.new,
        );
        variation.target.text = targetText(set);
        variation.rest.text = set.restAfterSeconds.toString();
        variation.load.text = set.targetLoadKg?.toString() ?? '';
        variation.rir.text = set.targetRir?.toString() ?? '';
      }
    }
    return exercise;
  }

  final count = TextEditingController(text: '3');
  final target = TextEditingController();
  // Al imponer AMRAP no se reinterpretan segundos o metros como repeticiones,
  // ni se reutiliza esfuerzo histórico incompatible con la tarea anterior.
  final amrapRepetitions = TextEditingController();
  final amrapRir = TextEditingController();
  bool _usesAmrapInputs(WorkoutBlockFormat format) =>
      format == WorkoutBlockFormat.amrap &&
      type != WorkoutTargetType.repetitions;
  TextEditingController targetFor(WorkoutBlockFormat format) =>
      _usesAmrapInputs(format) ? amrapRepetitions : target;
  TextEditingController rirFor(WorkoutBlockFormat format) =>
      _usesAmrapInputs(format) ? amrapRir : rir;
  final rest = TextEditingController(text: '60');
  final load = TextEditingController();
  final rir = TextEditingController();
  String? exerciseId;
  WorkoutTargetType type = WorkoutTargetType.repetitions;
  bool customSets = false;
  final variations = <int, _SetVariation>{};

  void selectExercise(
    WorkoutEditorExercise exercise,
    WorkoutBlockFormat format,
  ) {
    // La biblioteca solo propone la medida para un hueco sin objetivo escrito.
    if (exerciseId == null &&
        format != WorkoutBlockFormat.tabata &&
        format != WorkoutBlockFormat.amrap &&
        type == WorkoutTargetType.repetitions &&
        target.text.isEmpty &&
        rir.text.isEmpty &&
        variations.values.every(
          (set) => set.target.text.isEmpty && set.rir.text.isEmpty,
        )) {
      type = exercise.defaultTargetType;
    }
    exerciseId = exercise.id;
  }

  void dispose() {
    count.dispose();
    target.dispose();
    amrapRepetitions.dispose();
    amrapRir.dispose();
    rest.dispose();
    load.dispose();
    rir.dispose();
    for (final variation in variations.values) {
      variation.dispose();
    }
  }
}

String _time(int seconds) => formatDurationSeconds(seconds);

String _number(double value) => value == value.roundToDouble()
    ? value.round().toString()
    : value.toString();

class _SetVariation {
  final target = TextEditingController();
  final rest = TextEditingController();
  final load = TextEditingController();
  final rir = TextEditingController();

  bool get hasValues =>
      [target, rest, load, rir].any((controller) => controller.text.isNotEmpty);

  void dispose() {
    target.dispose();
    rest.dispose();
    load.dispose();
    rir.dispose();
  }
}
