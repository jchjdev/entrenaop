import '../../features/pro/data/supabase_pro_contracts.dart';

import 'package:entrenaop/features/physical_assessment/data/repositories/builtin_assessment_reference_repository.dart';
import 'package:entrenaop/features/guest/data/guest_welcome_preferences.dart';

import '../../features/workouts/data/repositories/workout_effort_repository.dart';
import '../../features/preparation_goal/domain/repositories/preparation_setup_progress_store.dart';
import '../../features/preparation_goal/data/repositories/shared_preferences_preparation_setup_progress_store.dart';
import '../../features/workouts/domain/usecases/record_workout_effort.dart';
import '../../features/workouts/data/open_workout_rpc.dart';

import 'package:entrenaop/features/workouts/domain/usecases/workout_result_review_usecase.dart';
import 'package:trainer_access/profile_photo/domain.dart';
import 'package:trainer_access/profile_photo/data.dart';
import 'package:entrenaop/features/workouts/domain/services/workout_session_draft_store.dart';

import '../../features/workouts/data/services/method_channel_phone_run_location.dart';
import '../../features/workouts/data/services/method_channel_phone_run_feedback.dart';
import '../../features/workouts/data/services/shared_preferences_phone_run_checkpoints.dart';
import '../../features/workouts/domain/services/phone_running.dart';
import '../../features/workouts/presentation/bloc/phone_run_cubit.dart';

import 'package:entrenaop/features/guided_programs/domain/guided_program_repository.dart';
import 'package:entrenaop/features/guided_programs/data/supabase_guided_program_repository.dart';
import 'package:entrenaop/features/guided_programs/data/supabase_published_guided_program_reader.dart';

import '../../features/workouts/domain/services/workout_amrap_draft_store.dart';
import '../../features/workouts/data/services/shared_preferences_workout_amrap_draft_store.dart';

import 'package:entrenaop/features/workouts/data/services/shared_preferences_workout_session_draft_store.dart';
import 'package:entrenaop/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:entrenaop/features/auth/data/datasources/auth_remote_datasource_impl.dart';
import 'package:entrenaop/features/preparation_goal/data/repositories/running_week_plan_repository.dart';
import 'package:entrenaop/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:entrenaop/features/auth/domain/repositories/auth_repository.dart';
import 'package:entrenaop/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:entrenaop/features/auth/domain/usecases/sign_in_usecase.dart';
import 'package:entrenaop/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:entrenaop/features/auth/domain/usecases/sign_up_usecase.dart';
import 'package:entrenaop/features/auth/domain/usecases/watch_current_user_usecase.dart';
import 'package:entrenaop/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:entrenaop/features/dashboard/domain/usecases/get_preparation_overview_usecase.dart';
import 'package:entrenaop/features/dashboard/presentation/bloc/dashboard_cubit.dart';
import 'package:entrenaop/features/exercises/data/datasources/exercise_remote_datasource.dart';
import 'package:entrenaop/features/exercises/data/datasources/exercise_remote_datasource_impl.dart';
import 'package:entrenaop/features/exercises/data/repositories/exercise_repository_impl.dart';
import 'package:entrenaop/features/exercises/domain/repositories/exercise_repository.dart';
import 'package:entrenaop/features/exercises/domain/usecases/create_exercise_usecase.dart';
import 'package:entrenaop/features/exercises/domain/usecases/delete_exercise_usecase.dart';
import 'package:entrenaop/features/exercises/domain/usecases/get_exercise_by_id_usecase.dart';
import 'package:entrenaop/features/exercises/domain/usecases/get_exercises_by_muscle_group_usecase.dart';
import 'package:entrenaop/features/exercises/domain/usecases/get_exercises_usecase.dart';
import 'package:entrenaop/features/exercises/domain/usecases/update_exercise_usecase.dart';
import 'package:entrenaop/features/exercises/presentation/bloc/exercises_cubit.dart';
import 'package:entrenaop/features/physical_assessment/domain/services/assessment_evaluator.dart';
import 'package:entrenaop/features/physical_assessment/domain/services/assessment_progress_calculator.dart';
import 'package:entrenaop/features/physical_assessment/data/datasources/physical_assessment_remote_datasource.dart';
import 'package:entrenaop/features/physical_assessment/data/datasources/physical_assessment_remote_datasource_impl.dart';
import 'package:entrenaop/features/physical_assessment/data/repositories/physical_assessment_repository_impl.dart';
import 'package:entrenaop/features/physical_assessment/data/repositories/fas_periodic_assessment_repository.dart';
import 'package:entrenaop/features/profile/data/profile_birth_date_repository.dart';
import 'package:entrenaop/features/profile/data/profile_name_repository.dart';
import 'package:entrenaop/features/program_assessment/data/program_assessment_repository.dart';
import 'package:entrenaop/features/physical_assessment/domain/repositories/physical_assessment_repository.dart';
import 'package:entrenaop/features/physical_assessment/domain/usecases/evaluate_initial_assessment_usecase.dart';
import 'package:entrenaop/features/physical_assessment/domain/usecases/get_physical_assessment_history_usecase.dart';
import 'package:entrenaop/features/physical_assessment/domain/usecases/save_physical_assessment_usecase.dart';
import 'package:entrenaop/features/physical_assessment/presentation/bloc/physical_assessment_cubit.dart';
import 'package:entrenaop/features/physical_assessment/presentation/bloc/physical_assessment_history_cubit.dart';
import 'package:entrenaop/features/preparation_goal/data/datasources/preparation_goal_remote_datasource.dart';
import 'package:entrenaop/features/preparation_goal/data/datasources/preparation_goal_remote_datasource_impl.dart';
import 'package:entrenaop/features/preparation_goal/data/repositories/preparation_goal_repository_impl.dart';
import 'package:entrenaop/features/preparation_goal/data/repositories/official_running_reference_repository.dart';
import 'package:entrenaop/features/preparation_goal/data/repositories/program_running_reference_repository.dart';
import 'package:entrenaop/features/preparation_goal/data/repositories/running_test_repository.dart';
import 'package:entrenaop/features/preparation_goal/data/repositories/running_intake_context_repository.dart';
import 'package:entrenaop/features/preparation_goal/data/repositories/running_reference_selection_repository.dart';
import 'package:entrenaop/features/preparation_goal/domain/repositories/preparation_goal_repository.dart';
import 'package:entrenaop/features/preparation_goal/domain/usecases/get_preparation_detail_usecase.dart';
import 'package:entrenaop/features/preparation_goal/domain/usecases/get_running_reference_candidates_usecase.dart';
import 'package:entrenaop/features/preparation_goal/domain/usecases/manage_running_reference_selection_usecase.dart';
import 'package:entrenaop/features/preparation_goal/presentation/bloc/preparation_detail_cubit.dart';
import 'package:entrenaop/features/preparation_goal/presentation/bloc/preparation_goal_cubit.dart';
import 'package:entrenaop/features/training_plan/data/datasources/training_preferences_remote_datasource.dart';
import 'package:entrenaop/features/training_plan/data/datasources/training_preferences_remote_datasource_impl.dart';
import 'package:entrenaop/features/training_plan/data/repositories/training_preferences_repository_impl.dart';
import 'package:entrenaop/features/training_plan/domain/repositories/training_preferences_repository.dart';
import 'package:entrenaop/features/training_plan/domain/repositories/training_context_repository.dart';
import 'package:entrenaop/features/training_plan/data/repositories/training_context_repository_impl.dart';
import 'package:entrenaop/features/training_plan/presentation/bloc/training_preferences_cubit.dart';
import 'package:entrenaop/features/workout_schedule/data/datasources/workout_schedule_remote_datasource.dart';
import 'package:entrenaop/features/workout_schedule/data/datasources/workout_schedule_remote_datasource_impl.dart';
import 'package:entrenaop/features/workout_schedule/data/repositories/workout_schedule_repository_impl.dart';
import 'package:entrenaop/features/workout_schedule/domain/repositories/workout_schedule_repository.dart';
import 'package:entrenaop/features/workout_schedule/domain/usecases/workout_schedule_usecases.dart';
import 'package:entrenaop/features/workout_schedule/presentation/bloc/workout_schedule_cubit.dart';
import 'package:entrenaop/features/workout_schedule/data/repositories/supabase_scheduled_workout_preview_repository.dart';
import 'package:entrenaop/features/workout_schedule/domain/usecases/scheduled_workout_preview_usecases.dart';
import 'package:entrenaop/features/workout_schedule/presentation/bloc/scheduled_workout_preview_cubit.dart';
import 'package:entrenaop/features/workouts/data/datasources/workout_remote_datasource.dart';
import 'package:entrenaop/features/workouts/data/datasources/workout_remote_datasource_impl.dart';
import 'package:entrenaop/features/workouts/data/services/active_workout_cache.dart';
import 'package:entrenaop/features/workouts/domain/services/local_workout_session.dart';
import 'package:entrenaop/features/workouts/data/repositories/workout_repository_impl.dart';
import 'package:entrenaop/features/workouts/data/services/shared_preferences_workout_timer_store.dart';
import 'package:entrenaop/features/workouts/data/services/shared_preferences_workout_cue_service.dart';
import 'package:entrenaop/features/workouts/data/services/shared_preferences_workout_mutation_queue.dart';
import 'package:entrenaop/features/workouts/data/services/shared_preferences_workout_editor_draft_store.dart';
import 'package:entrenaop/features/workouts/data/services/workout_legacy_mutation_owner.dart';
import 'package:entrenaop/features/workouts/domain/repositories/workout_repository.dart';
import 'package:entrenaop/features/workouts/data/services/method_channel_workout_lock_screen.dart';
import 'package:entrenaop/features/workouts/domain/services/workout_lock_screen.dart';
import 'package:entrenaop/features/workouts/domain/services/workout_timer_store.dart';
import 'package:entrenaop/features/workouts/domain/services/workout_cue_service.dart';
import 'package:entrenaop/features/workouts/domain/services/workout_mutation_queue.dart';
import 'package:entrenaop/features/workouts/domain/services/workout_editor_draft_store.dart';
import 'package:entrenaop/features/workouts/domain/usecases/get_starter_workout_usecase.dart';
import 'package:entrenaop/features/workouts/domain/services/workout_start_plan.dart';
import 'package:entrenaop/features/workouts/domain/usecases/workout_execution_usecases.dart';
import 'package:entrenaop/features/workouts/presentation/bloc/active_workout_cubit.dart';
import 'package:entrenaop/features/workouts/presentation/bloc/workout_history_cubit.dart';
import 'package:entrenaop/features/workouts/presentation/bloc/workout_editor_cubit.dart';
import 'package:entrenaop/features/workouts/presentation/bloc/workout_library_cubit.dart';
import 'package:entrenaop/features/workouts/presentation/bloc/workout_preview_cubit.dart';
import 'package:get_it/get_it.dart';
import 'package:entrenaop/features/exercises/data/services/exercise_video_playback.dart';
import 'package:entrenaop/features/pro/domain/pro_access.dart';
import 'package:entrenaop/features/pro/data/supabase_pro_access_repository.dart';
import 'package:entrenaop/features/pro/data/revenuecat_pro_purchase_repository.dart';
import 'package:entrenaop/features/pro/domain/pro_purchases.dart';
import 'package:flutter/foundation.dart';
import 'package:entrenaop/features/preparation_goal/domain/repositories/preparation_training_repository.dart';
import 'package:entrenaop/features/preparation_goal/data/repositories/preparation_training_repository_impl.dart';
import 'package:entrenaop/features/preparation_goal/data/repositories/published_adaptive_week_repository_impl.dart';
import 'package:entrenaop/features/preparation_goal/domain/repositories/published_adaptive_week_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:entrenaop/core/config/app_config.dart';
import 'package:entrenaop/features/dashboard/domain/repositories/home_favorites_repository.dart';
import 'package:entrenaop/features/dashboard/data/repositories/shared_preferences_home_favorites_repository.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  sl.registerLazySingleton(() => Supabase.instance.client);
  sl.registerLazySingleton<ExerciseVideoPlayback>(
    () => SupabaseExerciseVideoPlayback(sl()),
  );
  sl.registerLazySingleton<ProPurchaseRepository>(() {
    final nativeKey = AppConfig.revenuecatNativeKey;
    final nativeStore = nativeKey.isEmpty || kIsWeb
        ? null
        : switch (defaultTargetPlatform) {
            TargetPlatform.iOS => ProNativeStore.apple,
            TargetPlatform.android => ProNativeStore.google,
            _ => null,
          };
    final configuration = ProPurchaseConfiguration(
      key: nativeKey.isEmpty ? AppConfig.revenuecatTestKey : nativeKey,
      development: AppConfig.environment == AppEnvironment.development,
      debug: kDebugMode,
      mobile:
          !kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS),
      nativeStore: nativeStore,
      appleSandboxDistribution: AppConfig.appleSandboxDistribution,
    );
    return RevenueCatProPurchaseRepository(
      contracts: SupabaseProContracts(sl<SupabaseClient>(), nativeStore),
      configuration: configuration,
      store: RevenueCatStoreGateway(configuration),
      promotionClient: sl<SupabaseClient>(),
      owner: () => sl<SupabaseClient>().auth.currentUser?.id,
      confirm: (userId) =>
          RevenueCatProPurchaseRepository.confirmWithSupabase(sl(), userId),
    );
  });
  sl.registerLazySingleton<ProAccessRepository>(
    () => SupabaseProAccessRepository(sl()),
  );
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerSingleton(GuestWelcomePreferences(sharedPreferences));
  sl.registerFactoryParam<PreparationSetupProgressStore, String, void>(
    (ownerId, _) => SharedPreferencesPreparationSetupProgressStore(
      sharedPreferences,
      ownerId: ownerId,
    ),
  );
  sl.registerLazySingleton<HomeFavoritesRepository>(
    () => SharedPreferencesHomeFavoritesRepository(sharedPreferences),
  );
  sl.registerLazySingleton<WorkoutTimerStore>(
    () => SharedPreferencesWorkoutTimerStore(sharedPreferences),
  );
  sl.registerLazySingleton<WorkoutCueService>(
    () => SharedPreferencesWorkoutCueService(sharedPreferences),
    dispose: (service) =>
        (service as SharedPreferencesWorkoutCueService).dispose(),
  );
  sl.registerLazySingleton<WorkoutLockScreen>(
    MethodChannelWorkoutLockScreen.new,
  );
  sl.registerLazySingleton<WorkoutMutationQueue>(
    () => SharedPreferencesWorkoutMutationQueue(
      sharedPreferences,
      currentUserId: () => sl<SupabaseClient>().auth.currentUser?.id,
      ownsLegacyMutation: WorkoutLegacyMutationOwner(sl()).owns,
    ),
  );
  sl.registerFactory<WorkoutSessionDraftStore>(
    () => SharedPreferencesWorkoutSessionDraftStore(
      sharedPreferences,
      userId: sl<SupabaseClient>().auth.currentUser?.id,
    ),
  );
  sl.registerLazySingleton<PhoneRunLocationSource>(
    MethodChannelPhoneRunLocation.new,
  );
  sl.registerFactory<PhoneRunCheckpoints>(
    () => SharedPreferencesPhoneRunCheckpoints(
      sharedPreferences,
      userId: sl<SupabaseClient>().auth.currentUser?.id,
    ),
  );
  sl.registerFactoryParam<PhoneRunCubit, String, void>(
    (executionId, _) => PhoneRunCubit(
      executionId: executionId,
      location: sl(),
      checkpoints: sl(),
      cues: sl(),
      feedback: const MethodChannelPhoneRunFeedback(),
    ),
  );
  sl.registerFactory<WorkoutAmrapDraftStore>(
    () => SharedPreferencesWorkoutAmrapDraftStore(
      sharedPreferences,
      userId: sl<SupabaseClient>().auth.currentUser?.id,
    ),
  );
  sl.registerFactory<WorkoutEditorDraftStore>(
    () => SharedPreferencesWorkoutEditorDraftStore(
      sharedPreferences,
      userId: sl<SupabaseClient>().auth.currentUser?.id,
    ),
  );

  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(
      supabaseClient: sl(),
      preferences: sharedPreferences,
      redirectUrl: AppConfig.authRedirectUrl,
    ),
  );

  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl()),
  );

  sl.registerLazySingleton(() => SignInUseCase(sl()));
  sl.registerLazySingleton(() => SignUpUseCase(sl()));
  sl.registerLazySingleton(() => SignOutUseCase(sl()));
  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl()));
  sl.registerLazySingleton(() => WatchCurrentUserUseCase(sl()));

  sl.registerFactory(
    () => AuthCubit(
      signInUseCase: sl(),
      signUpUseCase: sl(),
      signOutUseCase: sl(),
      getCurrentUserUseCase: sl(),
      watchCurrentUserUseCase: sl(),
      accountRepository: sl<AuthRepository>(),
    )..watchAuthState(),
  );

  // --- Exercises ---

  // El datasource habla con Supabase — recibe el cliente ya registrado
  sl.registerLazySingleton<ExerciseRemoteDataSource>(
    () => ExerciseRemoteDataSourceImpl(supabaseClient: sl()),
  );

  // El repositorio recibe el datasource
  sl.registerLazySingleton<ExerciseRepository>(
    () => ExerciseRepositoryImpl(remoteDataSource: sl()),
  );

  // Use cases — cada uno recibe el repositorio
  sl.registerLazySingleton(() => GetExercisesUseCase(sl()));
  sl.registerLazySingleton(() => GetExercisesByMuscleGroupUseCase(sl()));
  sl.registerLazySingleton(() => GetExerciseByIdUseCase(sl()));
  sl.registerLazySingleton(() => CreateExerciseUseCase(sl()));
  sl.registerLazySingleton(() => UpdateExerciseUseCase(sl()));
  sl.registerLazySingleton(() => DeleteExerciseUseCase(sl()));

  // El cubit se registra como Factory — nueva instancia cada vez que se necesita
  sl.registerFactory(
    () => ExercisesCubit(
      getExercisesUseCase: sl(),
      getExercisesByMuscleGroupUseCase: sl(),
    ),
  );

  // --- Physical assessment ---

  sl.registerLazySingleton(() => const AssessmentEvaluator());
  sl.registerLazySingleton(() => const AssessmentProgressCalculator());
  sl.registerLazySingleton(() => EvaluateInitialAssessmentUseCase(sl()));
  sl.registerLazySingleton<PhysicalAssessmentRemoteDataSource>(
    () => PhysicalAssessmentRemoteDataSourceImpl(supabaseClient: sl()),
  );
  sl.registerLazySingleton<PhysicalAssessmentRepository>(
    () => PhysicalAssessmentRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<FasPeriodicAssessmentRepository>(
    () => SupabaseFasPeriodicAssessmentRepository(sl()),
  );
  sl.registerLazySingleton<BuiltinAssessmentReferenceRepository>(
    () => SupabaseBuiltinAssessmentReferenceRepository(sl()),
  );
  sl.registerLazySingleton<ProfileBirthDateRepository>(
    () => SupabaseProfileBirthDateRepository(sl()),
  );
  sl.registerLazySingleton<ProfileNameRepository>(
    () => SupabaseProfileNameRepository(sl()),
  );
  sl.registerFactory<ProfilePhotoRepository>(() {
    final client = sl<SupabaseClient>();
    final owner = client.auth.currentUser?.id;
    if (owner == null) throw StateError('Inicia sesión para abrir Perfil.');
    return SupabaseProfilePhotoRepository(client, ownerId: owner);
  });
  sl.registerLazySingleton<ProgramAssessmentRepository>(
    () => SupabaseProgramAssessmentRepository(sl()),
  );
  sl.registerLazySingleton(() => SavePhysicalAssessmentUseCase(sl()));
  sl.registerLazySingleton(() => GetPhysicalAssessmentHistoryUseCase(sl()));
  sl.registerFactory(
    () => PhysicalAssessmentCubit(
      evaluateInitialAssessment: sl(),
      savePhysicalAssessment: sl(),
    ),
  );
  sl.registerFactory(
    () => PhysicalAssessmentHistoryCubit(
      getHistory: sl(),
      progressCalculator: sl(),
    )..load(),
  );

  // --- Training preferences ---

  sl.registerLazySingleton<TrainingPreferencesRemoteDataSource>(
    () => TrainingPreferencesRemoteDataSourceImpl(supabaseClient: sl()),
  );
  sl.registerLazySingleton<TrainingPreferencesRepository>(
    () => TrainingPreferencesRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerFactory(() => TrainingPreferencesCubit(repository: sl())..load());
  sl.registerLazySingleton<TrainingContextRepository>(
    () => SupabaseTrainingContextRepository(sl()),
  );

  // --- Preparation goal ---

  sl.registerLazySingleton<PreparationGoalRemoteDataSource>(
    () => PreparationGoalRemoteDataSourceImpl(supabaseClient: sl()),
  );
  sl.registerLazySingleton<PreparationGoalRepository>(
    () => PreparationGoalRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerFactory(() => PreparationGoalCubit(repository: sl())..load());
  sl.registerLazySingleton<RunningTestRepository>(
    () => SupabaseRunningTestRepository(sl()),
  );
  sl.registerLazySingleton(() => RunningIntakeContextRepository(sl()));
  sl.registerLazySingleton(() => RunningWeekPlanRepository(sl()));
  sl.registerLazySingleton<PreparationTrainingRepository>(
    () => SupabasePreparationTrainingRepository(sl()),
  );
  sl.registerLazySingleton<PublishedAdaptiveWeekRepository>(
    () => SupabasePublishedAdaptiveWeekRepository(sl()),
  );
  sl.registerLazySingleton(() => RunningReferenceSelectionRepository(sl()));
  sl.registerLazySingleton(
    () => ProgramRunningReferenceRepository(client: sl(), assessments: sl()),
  );
  sl.registerLazySingleton(
    () => OfficialRunningReferenceRepository(
      troopAssessments: sl(),
      fasAssessments: sl(),
    ),
  );
  sl.registerLazySingleton(
    () => GetRunningReferenceCandidatesUseCase(
      goals: sl(),
      loadTroopRunningTests: sl<RunningTestRepository>().history,
      hasRunningModule:
          sl<ProgramRunningReferenceRepository>().hasRunningModule,
      loadTroopOfficialCandidates:
          sl<OfficialRunningReferenceRepository>().forTroopGoal,
      loadFasCandidates: sl<OfficialRunningReferenceRepository>().forFasGoal,
      loadProgramCandidates: sl<ProgramRunningReferenceRepository>().forGoal,
    ),
  );
  sl.registerLazySingleton(
    () => ManageRunningReferenceSelectionUseCase(
      loadCandidates: sl<GetRunningReferenceCandidatesUseCase>().call,
      loadContext: sl<RunningIntakeContextRepository>().get,
      loadSelection: sl<RunningReferenceSelectionRepository>().get,
      saveSelection: sl<RunningReferenceSelectionRepository>().save,
      clearSelection: sl<RunningReferenceSelectionRepository>().clear,
      now: DateTime.now,
    ),
  );

  // --- Workout templates ---

  sl.registerLazySingleton<WorkoutRemoteDataSource>(
    () => WorkoutRemoteDataSourceImpl(supabaseClient: sl()),
  );
  sl.registerLazySingleton(
    () => ActiveWorkoutCache(
      sharedPreferences,
      () => sl<SupabaseClient>().auth.currentUser?.id,
      () => sl<WorkoutRepositoryImpl>().scheduleSync(),
    ),
    dispose: (cache) => cache.dispose(),
  );
  sl.registerLazySingleton<LocalWorkoutSession>(() => sl<ActiveWorkoutCache>());
  sl.registerLazySingleton<WorkoutRepositoryImpl>(
    () => WorkoutRepositoryImpl(
      sessionCache: sl(),
      remoteDataSource: sl(),
      mutationQueue: sl(),
      currentUserId: () => sl<SupabaseClient>().auth.currentUser?.id,
    ),
    dispose: (repo) => repo.dispose(),
  );
  sl.registerLazySingleton<WorkoutRepository>(
    () => sl<WorkoutRepositoryImpl>(),
  );
  sl.registerLazySingleton(() => GetWorkoutTemplateUseCase(sl()));
  sl.registerLazySingleton(() => GetPublicWorkoutsUseCase(sl()));
  sl.registerLazySingleton(() => GetPersonalWorkoutsUseCase(sl()));
  sl.registerLazySingleton(() => CreatePersonalWorkoutUseCase(sl()));
  sl.registerLazySingleton(() => RevisePersonalWorkoutUseCase(sl()));
  sl.registerLazySingleton(() => DuplicatePersonalWorkoutUseCase(sl()));
  sl.registerLazySingleton(() => ArchivePersonalWorkoutUseCase(sl()));
  sl.registerLazySingleton(() => StartWorkoutExecutionUseCase(sl()));
  sl.registerLazySingleton<GuidedProgramRepository>(
    () => SupabaseGuidedProgramRepository(sl()),
  );
  sl.registerLazySingleton<GuidedProgramReader>(
    () => SupabasePublishedGuidedProgramReader(sl()),
  );
  sl.registerLazySingleton(() => GetWorkoutExecutionUseCase(sl()));
  sl.registerLazySingleton(() => GetWorkoutHistoryUseCase(sl()));
  sl.registerLazySingleton(() => CompleteWorkoutSetUseCase(sl()));
  sl.registerLazySingleton(() => CompleteAmrapBlockUseCase(sl()));
  sl.registerLazySingleton(() => CorrectWorkoutSetUseCase(sl()));
  sl.registerLazySingleton(() => SkipWorkoutSetUseCase(sl()));
  sl.registerLazySingleton(() => FinishWorkoutExecutionUseCase(sl()));
  sl.registerLazySingleton(
    () => FinishWorkoutWithoutFullRecordingUseCase(sl()),
  );
  sl.registerLazySingleton(() => AbandonWorkoutExecutionUseCase(sl()));
  sl.registerLazySingleton(() => DiscardWorkoutExecutionUseCase(sl()));
  sl.registerLazySingleton(() => GetPendingWorkoutMutationCountUseCase(sl()));
  sl.registerFactoryParam<WorkoutPreviewCubit, String, void>(
    (templateId, _) => WorkoutPreviewCubit(
      templateId: templateId,
      getWorkoutTemplate: sl(),
      startExecution: sl(),
      getExercise: sl(),
    )..load(),
  );
  sl.registerFactory(
    () => WorkoutLibraryCubit(
      getPublicWorkouts: sl(),
      getPersonalWorkouts: sl(),
      duplicatePersonalWorkout: sl(),
      archivePersonalWorkout: sl(),
    )..load(),
  );
  sl.registerFactoryParam<WorkoutEditorCubit, String, void>(
    (request, _) => WorkoutEditorCubit(
      getExercises: sl(),
      createExercise: sl(),
      draftStore: sl(),
      createWorkout: sl(),
      getWorkoutTemplate: sl(),
      reviseWorkout: sl(),
      templateId:
          request.isEmpty || request == ':running' || request == ':hybrid'
          ? null
          : request.startsWith('running:')
          ? request.substring('running:'.length)
          : request,
      runningEditor: request == ':running' || request.startsWith('running:'),
      draftId: switch (request) {
        ':running' => 'new-running',
        ':hybrid' => 'new-hybrid',
        _ => null,
      },
    )..load(),
  );
  sl.registerFactoryParam<ActiveWorkoutCubit, String, WorkoutStartPlan?>((
    executionId,
    plan,
  ) {
    final repo = sl<WorkoutRepositoryImpl>().forSession(executionId);
    return ActiveWorkoutCubit(
      startPlan: plan,
      localSession: sl(),
      remoteExecution: sl(),
      executionId: executionId,
      getExecution: GetWorkoutExecutionUseCase(repo),
      completeSet: CompleteWorkoutSetUseCase(repo),
      completeAmrap: CompleteAmrapBlockUseCase(repo),
      skipSet: SkipWorkoutSetUseCase(repo),
      finishExecution: FinishWorkoutExecutionUseCase(repo),
      finishWithoutFullRecording: FinishWorkoutWithoutFullRecordingUseCase(
        repo,
      ),
      abandonExecution: AbandonWorkoutExecutionUseCase(repo),
      discardExecution: DiscardWorkoutExecutionUseCase(repo),
      getPendingMutationCount: GetPendingWorkoutMutationCountUseCase(repo),
      sessionDraftStore: sl(),
      amrapDraftStore: sl(),
      correctSet: CorrectWorkoutSetUseCase(repo),
      getExercise: sl(),
      timerStore: sl(),
      cueService: sl(),
    )..load();
  });
  sl.registerFactory(() => WorkoutHistoryCubit(getHistory: sl())..load());
  sl.registerFactoryParam<WorkoutHistoryDetailCubit, String, void>(
    (executionId, _) => WorkoutHistoryDetailCubit(
      executionId: executionId,
      getExecution: sl(),
      correctSet: sl(),
      draftStore: sl(),
      amrapDraftStore: sl(),
      completeSet: sl(),
      completeAmrap: sl(),
      getComparison: GetWorkoutComparisonPage(sl()),
      recordEffort: RecordWorkoutEffort(
        SupabaseWorkoutEffortRepository(
          sl<SupabaseClient>(),
          sl<SupabaseClient>().auth.currentUser?.id ?? '',
        ),
      ),
    )..load(),
  );

  // --- Weekly workout schedule ---

  sl.registerLazySingleton<WorkoutScheduleRemoteDataSource>(
    () => WorkoutScheduleRemoteDataSourceImpl(supabaseClient: sl()),
  );
  sl.registerLazySingleton<WorkoutScheduleRepository>(
    () => WorkoutScheduleRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton(() => GetWorkoutScheduleUseCase(sl()));
  sl.registerLazySingleton(() => ScheduleWorkoutUseCase(sl()));
  sl.registerLazySingleton(() => RescheduleWorkoutUseCase(sl()));
  sl.registerLazySingleton(() => CancelScheduledWorkoutUseCase(sl()));
  sl.registerLazySingleton(() => StartScheduledWorkoutUseCase(sl()));
  sl.registerLazySingleton(() => RepeatScheduledWorkoutUseCase(sl()));
  sl.registerLazySingleton(() => GetRepeatableScheduledWorkoutUseCase(sl()));
  sl.registerFactoryParam<GetScheduledWorkoutPreviewUseCase, String, void>(
    (ownerId, _) => GetScheduledWorkoutPreviewUseCase(
      SupabaseScheduledWorkoutPreviewRepository(sl(), ownerId),
    ),
  );
  sl.registerFactoryParam<ScheduledWorkoutPreviewCubit, String, String>((
    scheduledId,
    ownerId,
  ) {
    final repository = SupabaseScheduledWorkoutPreviewRepository(sl(), ownerId);
    return ScheduledWorkoutPreviewCubit(
      scheduledId: scheduledId,
      getPreview: GetScheduledWorkoutPreviewUseCase(repository),
      startReviewed: StartReviewedScheduledWorkoutUseCase(repository),
    )..load();
  });
  sl.registerLazySingleton(
    () => GetPreparationDetailUseCase(
      goalRepository: sl(),
      loadRunningTests: sl<RunningTestRepository>().history,
      loadTroopAssessments:
          sl<PhysicalAssessmentRepository>().getHistoryForGoal,
      loadRunningReferenceCandidates:
          sl<GetRunningReferenceCandidatesUseCase>().call,
      scheduleRepository: sl(),
    ),
  );
  sl.registerFactoryParam<WorkoutScheduleCubit, DateTime, void>(
    (initialDate, _) => WorkoutScheduleCubit(
      programs: sl<PreparationTrainingRepository>(),
      getSchedule: sl(),
      scheduleWorkout: sl(),
      rescheduleWorkout: sl(),
      cancelWorkout: sl(),
      startWorkout: sl(),
      repeatWorkout: sl(),
      getPublicWorkouts: sl(),
      getPersonalWorkouts: sl(),
      initialDate: initialDate,
    )..load(),
  );
  sl.registerFactoryParam<PreparationDetailCubit, String, DateTime?>(
    (goalId, week) => PreparationDetailCubit(
      goalId: goalId,
      getDetail: sl(),
      initialWeek: week,
    )..load(),
  );

  // --- Dashboard ---

  sl.registerLazySingleton(
    () => GetPreparationOverviewUseCase(
      loadOpenWorkouts: () => readOpenWorkoutSessions(sl()),
      refreshPrograms: sl<PreparationTrainingRepository>().refreshPrograms,
      assessmentRepository: sl(),
      preferencesRepository: sl(),
      loadTrainingContext: () async =>
          (await sl<TrainingContextRepository>().load()).context,
      goalRepository: sl(),
      scheduleRepository: sl(),
      hasFasAssessment: (goalId) async =>
          (await sl<FasPeriodicAssessmentRepository>().history(goalId: goalId))
              .isNotEmpty,
      hasProgramAssessment: (goalId) async =>
          (await sl<ProgramAssessmentRepository>().history(goalId)).isNotEmpty,
    ),
  );
  sl.registerFactory(() => DashboardCubit(getOverview: sl())..load());
}
