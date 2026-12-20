import 'package:entrenaop/features/physical_assessment/data/fas_periodic_reference_asset.dart';
import 'package:entrenaop/core/di/injection_container.dart';
import 'package:entrenaop/core/navigation/app_shell.dart';
import 'package:entrenaop/features/dashboard/presentation/pages/tool_clock_page.dart';
import 'package:entrenaop/features/exercises/domain/usecases/get_exercise_by_id_usecase.dart';
import 'package:entrenaop/features/exercises/presentation/bloc/exercise_library_cubit.dart';
import 'package:entrenaop/features/exercises/presentation/pages/exercise_library_page.dart';
import 'package:entrenaop/features/guest/data/guest_welcome_preferences.dart';
import 'package:entrenaop/features/guest/presentation/guest_account_prompt.dart';
import 'package:entrenaop/features/guest/presentation/guest_preview_page.dart';
import 'package:entrenaop/features/guided_programs/domain/guided_program_repository.dart';
import 'package:entrenaop/features/guided_programs/presentation/guided_program_cubits.dart';
import 'package:entrenaop/features/guided_programs/presentation/guided_program_page.dart';
import 'package:entrenaop/features/library/presentation/library_hub_page.dart';
import 'package:entrenaop/features/physical_assessment/presentation/pages/fas_periodic_calculator_page.dart';
import 'package:entrenaop/features/preparation_goal/presentation/bloc/preparation_goal_cubit.dart';
import 'package:entrenaop/features/preparation_goal/presentation/pages/preparation_goal_page.dart';
import 'package:entrenaop/features/pro/domain/pro_offer.dart';
import 'package:entrenaop/features/pro/presentation/widgets/adaptive_preparation_example.dart';
import 'package:entrenaop/features/running_tools/presentation/pages/running_pace_calculator_page.dart';
import 'package:entrenaop/features/workouts/domain/services/workout_cue_service.dart';
import 'package:entrenaop/features/workouts/domain/usecases/get_starter_workout_usecase.dart';
import 'package:entrenaop/features/workouts/presentation/bloc/workout_library_cubit.dart';
import 'package:entrenaop/features/workouts/presentation/bloc/workout_preview_cubit.dart';
import 'package:entrenaop/features/workouts/presentation/pages/workout_library_page.dart';
import 'package:entrenaop/features/workouts/presentation/pages/workout_preview_page.dart';
import 'package:entrenaop/features/workouts/presentation/widgets/session_creation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trainer_access/directory/data.dart';
import 'package:trainer_access/directory/domain.dart';
import 'package:trainer_access/directory/links.dart';
import 'package:trainer_access/directory/presentation.dart';

import 'material_app_route.dart';

const guestRoot = '/explorar';
const _training = '$guestRoot/entrena';
const _preparations = '$_training/preparaciones';
const _library = '$guestRoot/biblioteca';
const _profile = '$guestRoot/perfil';
const guestDirectoryPath = '$guestRoot/preparadores';
const _toolsSegment = 'herramientas';
const _tools = '$guestRoot/$_toolsSegment';

List<RouteBase> guestRoutes(
  GuestAccountPrompt account, {
  required GlobalKey<NavigatorState> rootNavigatorKey,
}) {
  void createExercise(BuildContext context) => account.show(
    context,
    message: 'Entra con tu cuenta para crear y guardar tus ejercicios.',
    returnLocation: '/library/exercises/new',
  );
  Future<void> createSession(BuildContext context) async {
    final path = await chooseSessionEditor(context);
    if (path == null || !context.mounted) return;
    await account.show(
      context,
      message: 'Entra con tu cuenta para crear y guardar tus sesiones.',
      returnLocation: path,
    );
  }

  return [
    materialAppRoute(path: _tools, redirect: (_, _) => guestRoot),
    materialAppRoute(path: _preparations, redirect: (_, _) => _training),
    StatefulShellRoute.indexedStack(
      pageBuilder: (context, state, shell) => MaterialPage<void>(
        key: state.pageKey,
        child: AppShell(
          navigationShell: shell,
          sectionRoots: const {
            guestRoot,
            _training,
            _library,
            _profile,
            guestDirectoryPath,
          },
        ),
      ),
      branches: [
        StatefulShellBranch(
          routes: [
            materialAppRoute(
              path: guestRoot,
              builder: (context, _) {
                final welcome = sl<GuestWelcomePreferences>();
                return GuestHomePage(
                  onExploreLibrary: () => context.go(_library),
                  onSeePlan: () => context.go(_training),
                  toolsPath: _tools,
                  onSignIn: () => account.signIn(context),
                  showWelcome: !welcome.isHidden,
                  hideWelcome: welcome.hide,
                );
              },
              routes: [
                materialAppRoute(
                  path: '$_toolsSegment/reloj',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (_, _) =>
                      ToolClockPage(cueService: sl<WorkoutCueService>()),
                ),
                materialAppRoute(
                  path: '$_toolsSegment/ritmos',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (_, _) => const RunningPaceCalculatorPage(),
                ),
                materialAppRoute(
                  path: '$_toolsSegment/tgcf',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (_, _) => FasPeriodicCalculatorPage.guest(
                    loadLegacyReference: loadFasPeriodicReferenceAsset,
                    onGuestAction: (context, action) => account.show(
                      context,
                      message: switch (action) {
                        FasGuestAccountAction.history => 'Entra con tu cuenta para consultar tu historial de pruebas.',
                        FasGuestAccountAction.save => 'Entra con tu cuenta para guardar tus pruebas. Las marcas de esta consulta no se guardan automáticamente.',
                      },
                      returnLocation: switch (action) {
                        FasGuestAccountAction.history =>
                          '/assessment/fas-history',
                        FasGuestAccountAction.save =>
                          '/assessment/fas-calculator',
                      },
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            materialAppRoute(
              path: _training,
              builder: (_, _) => BlocProvider(
                create: (_) =>
                    PreparationGoalCubit.preview(repository: sl())..load(),
                child: PreparationGoalPage.preview(
                  onSeePro: (context, program) => account.show(
                    context,
                    message: 'Seguir esta preparación con un plan adaptativo requiere EntrenaOP Pro. Entra con tu cuenta para ver las opciones de acceso.',
                    returnLocation: ProOfferContext(
                      preparationName: program.name,
                    ).location(),
                  ),
                  example: const AdaptivePreparationExample(),
                ),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            materialAppRoute(
              path: _library,
              builder: (_, state) => Builder(
                builder: (context) => LibraryHubPage(
                  initialTab: state.uri.queryParameters['tab'] ?? 'sessions',
                  guided: sl<GuidedProgramReader>(),
                  guestLibrary: _library,
                  onGuestOpenPersonal: (location) => account.show(
                    context,
                    message: 'Entra con tu cuenta para consultar tu biblioteca personal.',
                    returnLocation: location,
                  ),
                  onGuestCreateExercise: () => createExercise(context),
                  onGuestCreateSession: () => createSession(context),
                ),
              ),
              routes: [
                materialAppRoute(
                  path: 'ejercicios',
                  builder: (_, _) => BlocProvider(
                    create: (_) =>
                        ExerciseLibraryCubit(getExercises: sl(), userId: null)
                          ..load(),
                    child: Builder(
                      builder: (context) => ExerciseLibraryPage(
                        guestLibrary: _library,
                        onGuestCreate: () => createExercise(context),
                      ),
                    ),
                  ),
                ),
                materialAppRoute(
                  path: 'sesiones',
                  builder: (_, _) => BlocProvider(
                    create: (_) => WorkoutLibraryCubit.publicCatalog(
                      getPublicWorkouts: sl(),
                    )..load(),
                    child: Builder(
                      builder: (context) => WorkoutLibraryPage(
                        guestLibrary: _library,
                        onGuestCreateExercise: () => createExercise(context),
                        onGuestCreateSession: () => createSession(context),
                      ),
                    ),
                  ),
                  routes: [
                    materialAppRoute(
                      path: ':templateId',
                      builder: (_, state) {
                        final id = state.pathParameters['templateId']!;
                        final destination =
                            id == GetStarterWorkoutUseCase.starterTemplateId
                            ? '/plan/starter-session'
                            : '/plan/library/$id';
                        return _sessionPreview(
                          id,
                          destination,
                          account,
                          '$_library/sesiones',
                        );
                      },
                    ),
                  ],
                ),
                materialAppRoute(
                  path: 'programs/:guidedId',
                  builder: (_, state) {
                    final id = state.pathParameters['guidedId']!;
                    return BlocProvider(
                      key: ValueKey(id),
                      create: (_) => GuidedDetailCubit.preview(
                        sl<GuidedProgramReader>(),
                        id,
                      )..load(),
                      child: GuidedProgramPage(
                        guestLibrary: _library,
                        onGuestFollow: (context) => account.show(
                          context,
                          message: 'Crea una cuenta para seguir este programa y guardar tu progreso.',
                          returnLocation: '/library/programs/$id',
                        ),
                      ),
                    );
                  },
                  routes: [
                    materialAppRoute(
                      path: 'session/:phaseIndex/:sessionIndex',
                      builder: (_, state) {
                        final id = state.pathParameters['guidedId']!;
                        final phase = int.tryParse(
                          state.pathParameters['phaseIndex']!,
                        );
                        final session = int.tryParse(
                          state.pathParameters['sessionIndex']!,
                        );
                        return _GuestProgramSession(
                          key: ValueKey(state.uri.path),
                          load: () => sl<GuidedProgramReader>().detail(id),
                          phase: phase,
                          session: session,
                          preview: (templateId) => _sessionPreview(
                            templateId,
                            '/library/programs/$id/session/$phase/$session',
                            account,
                            '$_library/programs/$id',
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            materialAppRoute(
              path: _profile,
              builder: (context, _) => GuestPage(
                title: 'Perfil',
                children: [
                  const Text(
                    'Entra para ver tu perfil, tu historial y el progreso de tus entrenamientos.',
                  ),
                  FilledButton(
                    onPressed: () => context.push('/sign-up'),
                    child: const Text('Crear cuenta gratis'),
                  ),
                  OutlinedButton(
                    onPressed: () =>
                        account.signIn(context, returnLocation: '/profile'),
                    child: const Text('Iniciar sesión'),
                  ),
                ],
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            materialAppRoute(
              path: guestDirectoryPath,
              builder: (_, _) => _GuestDirectory(account: account),
              routes: [
                materialAppRoute(
                  path: ':profileId',
                  builder: (_, state) => _GuestDirectory(
                    account: account,
                    profileId: state.pathParameters['profileId'],
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ];
}

Widget _sessionPreview(
  String id,
  String destination,
  GuestAccountPrompt account,
  String backLocation,
) => BlocProvider(
  key: ValueKey(id),
  create: (_) => WorkoutPreviewCubit.readOnly(
    templateId: id,
    getWorkoutTemplate: sl(),
    getExercise: sl.isRegistered<GetExerciseByIdUseCase>() ? sl() : null,
  )..load(),
  child: WorkoutPreviewPage(
    routeBase: destination,
    backLocation: backLocation,
    onGuestStart: (context) => account.show(
      context,
      message: 'Entra con tu cuenta para entrenar y guardar tu progreso.',
      returnLocation: destination,
    ),
  ),
);

class _GuestProgramSession extends StatefulWidget {
  const _GuestProgramSession({
    required this.load,
    required this.phase,
    required this.session,
    required this.preview,
    super.key,
  });

  final Future<GuidedProgramDetail> Function() load;
  final int? phase, session;
  final Widget Function(String) preview;

  @override
  State<_GuestProgramSession> createState() => _GuestProgramSessionState();
}

class _GuestProgramSessionState extends State<_GuestProgramSession> {
  late Future<GuidedProgramDetail> _detail = widget.load();

  @override
  Widget build(BuildContext context) => FutureBuilder<GuidedProgramDetail>(
    future: _detail,
    builder: (context, snapshot) {
      final phase = widget.phase;
      final session = widget.session;
      final phases = snapshot.data?.program.phases;
      if (phases != null &&
          phase != null &&
          phase >= 0 &&
          phase < phases.length) {
        final sessions = phases[phase].sessions;
        if (session != null && session >= 0 && session < sessions.length) {
          return widget.preview(sessions[session].templateId);
        }
      }
      return Scaffold(
        appBar: AppBar(title: const Text('Vista de la sesión')),
        body: Center(
          child: snapshot.connectionState != ConnectionState.done
              ? const CircularProgressIndicator()
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('No hemos podido abrir esta sesión.'),
                    if (snapshot.hasError)
                      TextButton(
                        onPressed: () =>
                            setState(() => _detail = widget.load()),
                        child: const Text('Reintentar'),
                      ),
                  ],
                ),
        ),
      );
    },
  );
}

class _GuestDirectory extends StatefulWidget {
  const _GuestDirectory({required this.account, this.profileId});

  final GuestAccountPrompt account;
  final String? profileId;

  @override
  State<_GuestDirectory> createState() => _GuestDirectoryState();
}

class _GuestDirectoryState extends State<_GuestDirectory> {
  late final _repository = SupabaseDirectoryRepository(
    sl<SupabaseClient>(),
    owner: null,
    appGuest: true,
  );

  @override
  Widget build(BuildContext context) => TrainerDirectoryPage(
    repository: _repository,
    loadPhoto: _repository.photo,
    profileId: widget.profileId,
    onOpen: (id) =>
        context.push('$guestDirectoryPath/${Uri.encodeComponent(id)}'),
    onContact: (_) async => false,
    onGuestContact: (DirectoryProfile profile) {
      final id = Uri.encodeComponent(profile.id);
      widget.account.show(
        context,
        message: 'Entra con tu cuenta y confirma tu correo para contactar con este preparador.',
        returnLocation: profile.appContactEnabled
            ? '/contact-profile/$id'
            : '/directory/$id',
      );
    },
    onSignIn: () => widget.account.signIn(
      context,
      returnLocation: switch (widget.profileId) {
        final id? => '/directory/${Uri.encodeComponent(id)}',
        null => '/directory',
      },
    ),
    publicBase: trainerDirectoryPublicBase,
  );
}
