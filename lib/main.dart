import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import 'features/trainers/presentation/trainer_invitation_entry.dart';
import 'features/workouts/presentation/workout_session_entry.dart';

import 'dart:async';

import 'package:entrena_ui/entrena_ui.dart' show EntrenaInputPolicy;

import 'package:entrenaop/core/config/app_config.dart';
import 'package:entrenaop/core/di/injection_container.dart';
import 'package:entrenaop/features/exercises/application/exercise_video_playback.dart';
import 'package:entrenaop/features/workouts/domain/services/workout_cue_service.dart';
import 'package:entrenaop/core/navigation/app_back_gesture.dart';
import 'package:entrenaop/core/router/app_router.dart';
import 'package:entrenaop/core/theme/entrena_theme.dart';
import 'package:entrenaop/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import 'package:uuid/uuid.dart';

import 'features/auth/presentation/bloc/auth_state.dart';
import 'features/notifications/push_notifications.dart';
import 'features/notifications/push_data.dart';
import 'features/notifications/firebase_push_transport.dart';
import 'features/notifications/push_notifications_scope.dart';
import 'features/apple_watch/data/apple_training_adapters.dart';
import 'features/apple_watch/data/native_apple_results_wakeup.dart';
import 'features/apple_watch/presentation/apple_results_coordinator.dart';
import 'features/apple_watch/presentation/apple_training_coordinator.dart';
import 'features/apple_watch/domain/apple_training.dart';
import 'features/apple_watch/data/apple_training_sync_preference.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppConfig.validate();

  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    publishableKey: AppConfig.supabasePublishableKey,
  );

  // Supabase se suscribe primero: su retorno de Auth no se consume aquí.
  final invitationEntry = TrainerInvitationEntry();
  final workoutSessionEntry = WorkoutSessionEntry();
  Stream<Uri>? pushLinks;
  Uri? initialPushLink;
  if (!kIsWeb) {
    final links = AppLinks();
    final linkStream = links.uriLinkStream;
    invitationEntry.attach(linkStream);
    workoutSessionEntry.attach(linkStream);
    pushLinks = linkStream;
    try {
      final initial = await links.getInitialLink().timeout(
        const Duration(seconds: 3),
      );
      if (initial != null) {
        initialPushLink = initial;
        invitationEntry.receive(initial);
        workoutSessionEntry.receive(initial);
      }
    } catch (_) {
      /* La escucha sigue disponible; no bloquea el acceso normal. */
    }
  }
  await initDependencies();

  final authCubit = sl<AuthCubit>();
  // El SDK emite initialSession y passwordRecovery. Otra consulta al arrancar
  // podría tratar el enlace de recuperación como un acceso normal.

  runApp(
    EntrenaOpApp(
      authCubit: authCubit,
      invitations: invitationEntry,
      workoutSessions: workoutSessionEntry,
      appleTraining: AppleTrainingCoordinator(
        (owner) => AppleTrainingService(
          SupabaseAppleTrainingRepository(Supabase.instance.client, owner),
          const NativeAppleWorkoutScheduler(),
        ),
        LocalAppleTrainingSyncPreference(),
        supported: const NativeAppleWorkoutScheduler().supported,
      ),
      appleResults: AppleResultsCoordinator(
        (owner) =>
            SupabaseAppleResultsRepository(Supabase.instance.client, owner),
        const NativeAppleResultsReader(),
        wakeup: NativeAppleResultsWakeup(),
      ),
      push: PushNotificationCoordinator(
        transport: FirebasePushTransport(
          links: pushLinks,
          initialLink: initialPushLink,
        ),
        backend: SupabasePushBackend(Supabase.instance.client),
        store: LocalPushStore(),
        newId: const Uuid().v4,
      ),
    ),
  );
}

class EntrenaOpApp extends StatefulWidget {
  final AuthCubit authCubit;
  final PushNotificationCoordinator? push;
  final TrainerInvitationEntry? invitations;
  final WorkoutSessionEntry? workoutSessions;
  final AppleResultsCoordinator? appleResults;
  final AppleTrainingCoordinator? appleTraining;

  const EntrenaOpApp({
    super.key,
    required this.authCubit,
    this.push,
    this.invitations,
    this.workoutSessions,
    this.appleResults,
    this.appleTraining,
  });

  @override
  State<EntrenaOpApp> createState() => _EntrenaOpAppState();
}

class _EntrenaOpAppState extends State<EntrenaOpApp>
    with WidgetsBindingObserver {
  late final AppRouter _appRouter;
  StreamSubscription<AuthState>? _pushAuth;
  StreamSubscription<void>? _pushOpens;

  @override
  void initState() {
    super.initState();
    _appRouter = AppRouter(
      widget.authCubit,
      invitationEntry: widget.invitations,
      appleResults: widget.appleResults,
      appleTraining: widget.appleTraining,
    );
    widget.invitations?.addListener(_openInvitation);
    widget.workoutSessions?.addListener(_openWorkoutSession);
    WidgetsBinding.instance.addObserver(this);
    _pushOpens = widget.push?.opens.listen((_) => unawaited(_openPush()));
    _pushAuth = widget.authCubit.stream.listen(_syncPush);
    widget.appleTraining?.foreground(
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed,
    );
    _syncPush(widget.authCubit.state);
  }

  void _openInvitation() {
    if (!mounted ||
        widget.invitations?.pending != true ||
        widget.authCubit.state is! AuthAuthenticated) {
      return;
    }
    _appRouter.config.go('/trainer-invitation');
  }

  void _openWorkoutSession() {
    if (!mounted || widget.authCubit.state is! AuthAuthenticated) return;
    final executionId = widget.workoutSessions?.take();
    if (executionId == null) return;
    final segments =
        _appRouter.config.routeInformationProvider.value.uri.pathSegments;
    if (segments.length >= 2 &&
        segments[segments.length - 2] == 'active' &&
        segments.last == executionId) {
      return;
    }
    _appRouter.config.go('/plan/week/active/$executionId');
  }

  int _pushOpenRequest = 0;
  Future<void> _openPush() async {
    final request = ++_pushOpenRequest;
    final route = await widget.push?.routeForOpen();
    if (mounted &&
        request == _pushOpenRequest &&
        route != null &&
        widget.authCubit.state is AuthAuthenticated) {
      _appRouter.config.go(route);
    }
  }

  void _syncPush(AuthState state) {
    // Un arranque por Salud no revoca la recogida durante la hidratación de
    // Auth. Solo una identidad resuelta o una salida real cambia la cuenta.
    if (state is AuthAuthenticated) {
      widget.appleResults?.setAccount(state.user.id);
      widget.appleTraining?.setAccount(state.user.id);
    } else if (state is AuthUnauthenticated || state is AuthPasswordRecovery) {
      widget.appleResults?.setAccount(null);
      widget.appleTraining?.setAccount(null);
    }
    if (state is AuthAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _openInvitation();
        _openWorkoutSession();
      });
    }
    final push = widget.push;
    if (push == null) return;
    if (state is AuthAuthenticated) {
      final session = Supabase.instance.client.auth.currentSession;
      if (session?.user.id == state.user.id) {
        unawaited(
          push.setAccount(PushAccount(state.user.id, session!.accessToken)),
        );
      }
    } else if (state is AuthUnauthenticated || state is AuthPasswordRecovery) {
      unawaited(push.setAccount(null));
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    widget.appleResults?.foreground(state == AppLifecycleState.resumed);
    widget.appleTraining?.foreground(state == AppLifecycleState.resumed);
    if (state == AppLifecycleState.resumed && widget.push != null) {
      unawaited(widget.push!.refresh());
    }
  }

  @override
  void dispose() {
    widget.invitations?.removeListener(_openInvitation);
    widget.invitations?.dispose();
    widget.workoutSessions?.removeListener(_openWorkoutSession);
    widget.workoutSessions?.dispose();
    _appRouter.dispose();
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_pushAuth?.cancel());
    unawaited(_pushOpens?.cancel());
    widget.push?.dispose();
    widget.appleResults?.dispose();
    widget.appleTraining?.dispose();
    unawaited(widget.authCubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: widget.authCubit,
      child: PushNotificationsScope(
        coordinator: widget.push,
        child: MaterialApp.router(
          title: 'EntrenaOP',
          debugShowCheckedModeBanner: false,
          locale: const Locale('es', 'ES'),
          supportedLocales: const [Locale('es', 'ES')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: withAppBackGesture(EntrenaTheme.dark),
          builder: (context, child) {
            final content = RepositoryProvider<WorkoutCueService?>.value(
              value: sl.isRegistered<WorkoutCueService>()
                  ? sl<WorkoutCueService>()
                  : null,
              child: EntrenaInputPolicy(child: child!),
            );
            return sl.isRegistered<ExerciseVideoPlayback>()
                ? RepositoryProvider.value(
                    value: sl<ExerciseVideoPlayback>(),
                    child: content,
                  )
                : content;
          },
          routerConfig: _appRouter.config,
        ),
      ),
    );
  }
}
