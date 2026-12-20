import '../../../core/navigation/workspace_navigation_scope.dart';

import 'package:workout_core/workout_template.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trainer_access/application/trainer_access.dart';
import 'package:trainer_access/trainer_access.dart' show trainerError;
import 'package:trainer_access/application/trainer_appointments.dart';
import 'package:trainer_access/application/trainer_messages.dart';
import 'package:workout_editor_ui/exercise_catalog_filters.dart';
import 'package:workout_editor_ui/workout_editor_exercise.dart';
import 'package:workout_editor_ui/workout_editor_page.dart';
import 'package:workout_editor_ui/workout_template_content.dart';

import '../../../core/navigation/workflow_exit_guard.dart';
import '../domain/coach_planning_repository.dart';
import '../domain/coach_workspace_repository.dart';

import 'package:workout_core/workout_draft_codec.dart';
import 'package:workout_editor_ui/editor_work_checkpoint.dart';

import 'coach_mobile_style.dart';
import 'coach_pages.dart';
import 'coach_workspace_scope.dart';

String coachPlanningRoute(
  String path, {
  String? client,
  DateTime? day,
  String? session,
}) => Uri(
  path: '/coach/$path',
  queryParameters: {
    'client': ?client,
    if (day != null) 'day': appointmentDay(day),
    'session': ?session,
  },
).toString();

String _reviseSessionRoute(String id) =>
    '/coach/library/${Uri.encodeComponent(id)}/revise';

Future<DateTime?> coachPickDay(BuildContext context, DateTime day) =>
    showDatePicker(
      context: context,
      initialDate: day,
      firstDate: DateTime(2000),
      lastDate: DateTime(2200),
    );

Future<bool> coachConfirm(
  BuildContext context,
  String title,
  String message, {
  String action = 'Confirmar',
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(title),
        scrollable: true,
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(action),
          ),
        ],
      ),
    ) ==
    true;

/// Un intento incierto conserva identidad y campos. Cambiar de espacio conserva
/// la página; salir de ella exige confirmar y no provoca un segundo envío.
mixin CoachWriteState<T extends StatefulWidget> on State<T> {
  bool busy = false, done = false, dirty = false;
  String? operation, error;
  bool get frozen => operation != null;
  Future<void> write(Future<void> Function(String id) save) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
      operation ??= trainerMessageOperationId();
    });
    try {
      await save(operation!);
      if (!mounted) return;
      setState(() {
        done = true;
        busy = false;
      });
      context.pop(true);
    } catch (e) {
      if (mounted) {
        setState(
          () => error =
              'No se pudo confirmar. Reintenta con los mismos datos. ${trainerError(e)}',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget form(
    String title,
    List<Widget> children, {
    required VoidCallback? save,
    String label = 'Guardar',
  }) => WorkflowDraftGuard(
    hasUnsavedChanges: () => !done && (dirty || frozen),
    isBusy: () => busy,
    message: frozen
        ? 'El envío no está confirmado. Puedes volver y reintentar sin duplicarlo. Si sales, revisa la agenda antes de crear otro.'
        : 'Los cambios de esta pantalla todavía no están guardados.',
    child: Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: const [WorkspaceReturnAction()],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ...children,
          if (error != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(error!),
            ),
          if (busy) const LinearProgressIndicator(),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: busy ? null : save,
            child: Text(frozen ? 'Reintentar' : label),
          ),
          const SizedBox(height: 24),
        ],
      ),
    ),
  );
}

class CoachLibraryPage extends StatefulWidget {
  const CoachLibraryPage({super.key, this.pick = false});
  final bool pick;

  @override
  State<CoachLibraryPage> createState() => _CoachLibraryPageState();
}

class _CoachLibraryPageState extends State<CoachLibraryPage> {
  Future<void> _open(CoachLibrarySession session) async {
    final accepted = await context.push<bool>(
      '/coach/library/${Uri.encodeComponent(session.id)}${widget.pick ? '?pick=1' : ''}',
    );
    if (widget.pick && accepted == true && mounted) {
      // onExit se resuelve antes de que go_router retire el match anterior.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted &&
            GoRouter.of(context).state.uri.path == '/coach/library') {
          context.pop(session);
        }
      });
    }
  }

  Future<void> _create() async {
    final id = await context.push<String>('/coach/library/new');
    if (!mounted || id == null) return;
    if (!widget.pick) {
      await context.push<bool>('/coach/library/${Uri.encodeComponent(id)}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final scope = CoachWorkspaceScope.of(context);
    final repo = scope.planning!;
    return CoachPagedList<CoachLibrarySession>(
      key: ValueKey(scope.controller.libraryRevision),
      title: widget.pick ? 'Elegir sesión' : 'Biblioteca de sesiones',
      pageSize: 50,
      load: (before) => repo.sessions(before: before),
      filter: (s, q) => s.name.toLowerCase().contains(q),
      searchLabel: 'Buscar entre las sesiones cargadas',
      empty: 'Todavía no tienes sesiones guardadas.',
      header: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('Crear sesión'),
              onPressed: _create,
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.fitness_center),
              label: const Text('Consultar ejercicios y demostraciones'),
              onPressed: () => context.push('/coach/exercises'),
            ),
          ],
        ),
      ),
      row: (context, s) => CoachNavigationCard(
        title: s.name,
        subtitle:
            '${s.isRunning ? 'Con carrera' : 'Fuerza'} · Versión ${s.version}',
        icon: s.isRunning ? Icons.directions_run : Icons.fitness_center,
        onTap: () => _open(s),
      ),
    );
  }
}

class CoachSessionEditorPage extends StatefulWidget {
  const CoachSessionEditorPage({super.key, this.assignment, this.original})
    : assert(assignment == null || original != null);

  final CoachAssignment? assignment;
  final WorkoutTemplate? original;

  @override
  State<CoachSessionEditorPage> createState() => _CoachSessionEditorPageState();
}

class _CoachSessionEditorPageState extends State<CoachSessionEditorPage> {
  final _operationId = trainerMessageOperationId();
  String? _pendingRecipe;
  String? _fingerprint;

  Future<String> _save(
    CoachPlanningRepository repo,
    CreatePersonalWorkoutInput recipe,
  ) async {
    final assignment = widget.assignment;
    if (assignment == null) {
      return repo.saveSession(
        _operationId,
        recipe,
        previousId: widget.original?.id,
      );
    }

    final stamp = canonicalEditorState(workoutDraftToJson(recipe));
    if (_pendingRecipe != null && _pendingRecipe != stamp) {
      throw const FormatException(
        'Hay un guardado sin confirmar. Reintenta con los mismos cambios o vuelve a abrir la pauta.',
      );
    }
    if (_fingerprint == null) {
      final review = await repo.previewAdaptation(assignment, recipe);
      if (!mounted) throw StateError('La edición se ha cerrado.');
      if (review.hasDateCoincidence) {
        final confirmed = await coachConfirm(
          context,
          'Coincidencia en la agenda',
          'Ese día hay otra sesión pautada. Al guardar se conservan ambas.',
          action: 'Guardar adaptación',
        );
        if (!confirmed || !mounted) {
          throw const FormatException('Adaptación sin guardar.');
        }
      }
      // Si se pierde la respuesta, el reintento conserva receta, revisión e
      // identificador. El servidor puede devolver la escritura ya aplicada.
      _pendingRecipe = stamp;
      _fingerprint = review.fingerprint;
    }
    await repo.adapt(_operationId, assignment, recipe, _fingerprint!);
    return assignment.id;
  }

  @override
  Widget build(BuildContext context) {
    final scope = CoachWorkspaceScope.of(context);
    final repo = scope.planning!;
    final assignment = widget.assignment;
    final revising = assignment == null && widget.original != null;
    final retained = {
      for (final block in widget.original?.blocks ?? const <WorkoutBlock>[])
        for (final item in block.items) item.exerciseId,
    };
    return WorkoutEditorPage(
      originalTemplate: widget.original,
      loadWarmups: repo.warmups,
      loadExercises: () async => [
        for (final catalog in await Future.wait([
          repo.exercises(official: true),
          repo.exercises(official: false),
        ]))
          for (final exercise in catalog)
            if ((exercise.current || retained.contains(exercise.id)) &&
                exercise.id != runningExerciseId)
              WorkoutEditorExercise(
                id: exercise.id,
                name: exercise.name,
                thumbnailUrl: exercise.imageUrl,
                exerciseType: exercise.exerciseType,
                muscleGroups: exerciseMuscleLabels(exercise.muscleGroups),
                equipment: exercise.equipment,
                catalogScope: exercise.official ? 'EntrenaOP' : 'Míos',
                selectable: exercise.current,
              ),
      ],
      onSave: (input) => _save(repo, input),
      onSaved: (id) {
        if (assignment == null) scope.controller.sessionSaved();
        context.pop(assignment == null ? id : true);
      },
      title: assignment != null
          ? 'Adaptar pauta'
          : revising
          ? 'Revisar sesión privada'
          : 'Crear sesión privada',
      heading: assignment == null
          ? 'Diseña tu entrenamiento'
          : 'Entrenamiento de ${assignment.clientName}',
      instructions: assignment == null
          ? revising
                ? 'La nueva versión queda en tu biblioteca. Las pautas anteriores conservan la versión que recibieron.'
                : 'Guárdalo en tu biblioteca para asignarlo a tus alumnos.'
          : 'Los cambios se aplican solo a esta pauta de la agenda.',
      saveLabel: assignment != null
          ? 'Guardar adaptación'
          : revising
          ? 'Guardar nueva versión'
          : 'Guardar sesión',
      saveErrorMessage: assignment == null
          ? 'No se pudo confirmar el guardado. Reintenta con los mismos datos si falló la conexión.'
          : 'No se pudo guardar la adaptación. Reintenta con los mismos cambios o vuelve a abrir la pauta para comprobar su estado.',
    );
  }
}

class CoachReviseSessionPage extends StatelessWidget {
  const CoachReviseSessionPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => CoachLoad(
    key: ValueKey(id),
    load: () async {
      final template = await CoachWorkspaceScope.of(context).planning!
          .template(id);
      if (template.isPrivateWarmup) throw StateError('Sesión no disponible.');
      return template;
    },
    builder: (_, template, _) => CoachSessionEditorPage(original: template),
  );
}

class CoachAdaptAssignmentPage extends StatelessWidget {
  const CoachAdaptAssignmentPage({super.key, required this.assignmentId});

  final String assignmentId;

  @override
  Widget build(BuildContext context) {
    final scope = CoachWorkspaceScope.of(context);
    return CoachLoad(
      load: () async {
        final assignment = await scope.controller.repository.assignment(
          assignmentId,
        );
        final template = assignment.canAdapt
            ? await scope.planning!.template(
                assignment.templateId!,
                includeArchived: true,
              )
            : null;
        return (assignment, template);
      },
      builder: (context, data, _) => data.$2 == null
          ? Scaffold(
              appBar: AppBar(title: const Text('Adaptar pauta')),
              body: const Center(
                child: Text(
                  'Solo se puede adaptar una pauta pendiente sin iniciar.',
                ),
              ),
            )
          : CoachSessionEditorPage(
              key: ValueKey((data.$1.id, data.$1.planningRevision)),
              assignment: data.$1,
              original: data.$2,
            ),
    );
  }
}

class CoachSessionPreviewPage extends StatelessWidget {
  const CoachSessionPreviewPage({
    super.key,
    required this.id,
    this.pick = false,
  });
  final String id;
  final bool pick;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Vista previa'),
      actions: const [WorkspaceReturnAction()],
    ),
    body: CoachLoad(
      load: () => CoachWorkspaceScope.of(context).planning!.template(id),
      builder: (context, template, refresh) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FilledButton.icon(
            icon: const Icon(Icons.event_available),
            label: Text(pick ? 'Usar esta sesión' : 'Asignar sesión'),
            onPressed: () async {
              if (pick) {
                context.pop(true);
                return;
              }
              final changed = await context.push<bool>(
                coachPlanningRoute('assign', session: id),
              );
              if (changed == true && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Sesión asignada. Ya aparece en la agenda.'),
                  ),
                );
              }
            },
          ),
          if (!pick)
            OutlinedButton.icon(
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Crear nueva versión'),
              onPressed: () async {
                final revisedId = await context.push<String>(
                  _reviseSessionRoute(template.id),
                );
                if (revisedId != null && context.mounted) {
                  context.pop();
                }
              },
            ),
          const SizedBox(height: 16),
          WorkoutTemplateContent(template: template),
        ],
      ),
    ),
  );
}

class CoachClientPickerPage extends StatelessWidget {
  const CoachClientPickerPage({super.key});
  @override
  Widget build(BuildContext context) {
    final scope = CoachWorkspaceScope.of(context);
    return CoachPagedList<TrainerClient>(
      title: 'Elegir alumno',
      pageSize: 50,
      load: (before) => scope.controller.repository.clients(before: before),
      filter: (c, q) => c.name.toLowerCase().contains(q),
      header: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: OutlinedButton.icon(
          icon: const Icon(Icons.person_outline),
          label: const Text('Para mí · no ocupa plaza'),
          onPressed: () async {
            try {
              final person = await scope.planning!.self();
              if (context.mounted) context.pop(person);
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(trainerError(e))));
              }
            }
          },
        ),
      ),
      row: (context, c) => CoachNavigationCard(
        title: c.name,
        subtitle: 'Servicio activo',
        icon: Icons.person_outline,
        onTap: c.active ? () => context.pop(c) : null,
      ),
    );
  }
}

class CoachAssignPage extends StatefulWidget {
  const CoachAssignPage({super.key, this.clientId, this.sessionId, this.day});
  final String? clientId, sessionId;
  final DateTime? day;
  @override
  State<CoachAssignPage> createState() => _CoachAssignPageState();
}

class _CoachAssignPageState extends State<CoachAssignPage>
    with CoachWriteState<CoachAssignPage> {
  TrainerClient? _client;
  CoachLibrarySession? _session;
  String? _revisedSessionId;
  late DateTime _day = DateUtils.dateOnly(widget.day ?? DateTime.now());
  final _note = TextEditingController();
  bool _initialized = false, _loading = true, _initialError = false;
  List<Map<String, dynamic>>? _schedule;
  int _generation = 0;
  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _init();
    }
  }

  Future<void> _init() async {
    setState(() {
      _loading = true;
      _initialError = false;
      error = null;
    });
    final scope = CoachWorkspaceScope.of(context);
    try {
      final person = widget.clientId == null
          ? null
          : (await scope.controller.repository.client(widget.clientId!)).client;
      if (!mounted) return;
      setState(() => _client = person);
      final template = widget.sessionId == null
          ? null
          : await scope.planning!.template(widget.sessionId!);
      if (!mounted) return;
      setState(() {
        _client = person;
        if (template != null) {
          _session = _sessionFromTemplate(template);
        }
        _loading = false;
      });
      await _preview();
    } catch (e) {
      if (mounted) {
        setState(() {
          error = trainerError(e);
          _initialError = true;
          _loading = false;
        });
      }
    }
  }

  CoachLibrarySession _sessionFromTemplate(WorkoutTemplate template) =>
      CoachLibrarySession(
        id: template.id,
        name: template.name,
        version: template.version,
        isRunning: template.blocks.any(
          (block) => block.items.any(
            (item) =>
                item.exerciseId == runningExerciseId ||
                item.sets.any((set) => set.runningStep != null),
          ),
        ),
        createdAt: DateTime.now(),
      );

  Future<void> _reviseSelectedSession() async {
    final id = await context.push<String>(_reviseSessionRoute(_session!.id));
    if (!mounted || id == null) return;
    setState(() {
      _session = null;
      _revisedSessionId = id;
      dirty = true;
    });
    await _loadRevisedSession();
  }

  Future<void> _loadRevisedSession() async {
    final id = _revisedSessionId!;
    setState(() {
      _loading = true;
      error = null;
    });
    try {
      final template = await CoachWorkspaceScope.of(context).planning!
          .template(id);
      if (!mounted) return;
      setState(() {
        _session = _sessionFromTemplate(template);
        _revisedSessionId = null;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          error = 'Se guardó la nueva versión. ${trainerError(e)}';
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _preview() async {
    final generation = ++_generation, person = _client;
    setState(() => _schedule = null);
    if (person == null) return;
    try {
      final v = await CoachWorkspaceScope.of(context).planning!
          .schedule(person.personId, _day);
      if (mounted && generation == _generation) {
        setState(() {
          _schedule = v;
          error = null;
        });
      }
    } catch (e) {
      if (mounted && generation == _generation) {
        setState(() => error = trainerError(e));
      }
    }
  }

  @override
  Widget build(BuildContext context) => form(
    'Asignar sesión',
    [
      if (_loading) const LinearProgressIndicator(),
      if (_initialError && !frozen)
        TextButton(
          onPressed: _init,
          child: const Text('Reintentar carga inicial'),
        ),
      CoachNavigationCard(
        title: _client?.name ?? 'Elegir alumno',
        subtitle: _client?.isSelf == true
            ? 'Para mí · sin ocupar plaza'
            : 'Destinatario',
        icon: Icons.person_outline,
        onTap: frozen || _loading
            ? null
            : () async {
                final v = await context.push<TrainerClient>(
                  '/coach/choose-client',
                );
                if (v != null && mounted) {
                  setState(() {
                    _client = v;
                    dirty = true;
                    error = null;
                  });
                  _preview();
                }
              },
      ),
      CoachNavigationCard(
        title: _session?.name ?? 'Elegir sesión',
        subtitle: _session == null
            ? 'Tu biblioteca privada'
            : 'Versión ${_session!.version}',
        icon: _session?.isRunning == true
            ? Icons.directions_run
            : Icons.fitness_center,
        onTap: frozen || _loading
            ? null
            : () async {
                final v = await context.push<CoachLibrarySession>(
                  '/coach/library?pick=1',
                );
                if (v != null && mounted) {
                  setState(() {
                    _session = v;
                    _revisedSessionId = null;
                    dirty = true;
                    error = null;
                  });
                }
              },
      ),
      if (_session != null)
        OutlinedButton.icon(
          onPressed: frozen || _loading ? null : _reviseSelectedSession,
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Crear nueva versión'),
        ),
      if (_revisedSessionId != null && !_loading)
        TextButton(
          onPressed: _loadRevisedSession,
          child: const Text('Volver a cargar la nueva versión'),
        ),
      OutlinedButton.icon(
        icon: const Icon(Icons.calendar_today),
        label: Text(coachDate(_day)),
        onPressed: frozen
            ? null
            : () async {
                final v = await coachPickDay(context, _day);
                if (v != null && mounted) {
                  setState(() {
                    _day = v;
                    dirty = true;
                    error = null;
                  });
                  _preview();
                }
              },
      ),
      const SizedBox(height: 12),
      TextField(
        controller: _note,
        enabled: !frozen,
        maxLength: 500,
        maxLines: 3,
        onChanged: (_) => dirty = true,
        decoration: const InputDecoration(
          labelText: 'Indicaciones para esta sesión (opcional)',
        ),
      ),
      const Text(
        'Se añade a la planificación del alumno. No sustituye automáticamente otras sesiones.',
      ),
      if (_client != null) ...[
        const SizedBox(height: 12),
        if (_schedule == null)
          TextButton(
            onPressed: _preview,
            child: const Text('Comprobar planificación de ese día'),
          )
        else
          CoachScheduleNotice(value: _schedule!),
      ],
    ],
    label: 'Confirmar asignación',
    save:
        _loading ||
            _client?.active != true ||
            _session == null ||
            _schedule == null
        ? null
        : () => write(
            (id) => CoachWorkspaceScope.of(context).planning!.assign(
              operationId: id,
              relationId: _client!.activeRelationId!,
              templateId: _session!.id,
              date: _day,
              note: _note.text,
            ),
          ),
  );
}

class CoachScheduleNotice extends StatelessWidget {
  const CoachScheduleNotice({super.key, required this.value});
  final List<Map<String, dynamic>> value;
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(
          value.isEmpty
              ? 'No se detectan coincidencias con otras planificaciones.'
              : 'Coincide con otra planificación del alumno. Coordina la carga antes de asignar.',
        ),
      ),
    );
  }
}

class CoachNotesPage extends StatelessWidget {
  const CoachNotesPage({super.key, required this.clientId});
  final String clientId;
  @override
  Widget build(BuildContext context) => CoachLoad(
    load: () => CoachWorkspaceScope.of(context).planning!.notes(clientId),
    builder: (_, notes, refresh) => _CoachNotesForm(
      key: ValueKey(notes.revision),
      clientId: clientId,
      notes: notes,
    ),
  );
}

class _CoachNotesForm extends StatefulWidget {
  const _CoachNotesForm({
    super.key,
    required this.clientId,
    required this.notes,
  });
  final String clientId;
  final CoachPrivateNotes notes;
  @override
  State<_CoachNotesForm> createState() => _CoachNotesFormState();
}

class _CoachNotesFormState extends State<_CoachNotesForm>
    with CoachWriteState<_CoachNotesForm> {
  late final _notes = TextEditingController(text: widget.notes.notes),
      _goal = TextEditingController(text: widget.notes.goal);
  @override
  void dispose() {
    _notes.dispose();
    _goal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => form(
    'Notas privadas',
    [
      const Text(
        'Solo para ti. El alumno no las ve. El objetivo interno no cambia sus pruebas ni sus marcas.',
      ),
      const SizedBox(height: 16),
      TextField(
        controller: _goal,
        enabled: widget.notes.canEdit && !frozen,
        maxLength: 500,
        maxLines: 2,
        onChanged: (_) => dirty = true,
        decoration: const InputDecoration(labelText: 'Objetivo interno'),
      ),
      const SizedBox(height: 12),
      TextField(
        controller: _notes,
        enabled: widget.notes.canEdit && !frozen,
        maxLength: 2000,
        maxLines: 7,
        onChanged: (_) => dirty = true,
        decoration: const InputDecoration(labelText: 'Notas del preparador'),
      ),
    ],
    save: widget.notes.canEdit
        ? () => write(
            (id) => CoachWorkspaceScope.of(context).planning!.saveNotes(
              id,
              widget.clientId,
              widget.notes,
              _notes.text,
              _goal.text,
            ),
          )
        : null,
  );
}
