import 'package:entrenaop/core/di/injection_container.dart';
import 'package:entrenaop/features/dashboard/presentation/pages/tool_clock_page.dart';
import 'package:entrenaop/features/guest/presentation/guest_account_prompt.dart';
import 'package:entrenaop/features/guest/presentation/guest_preview_page.dart';
import 'package:entrenaop/features/physical_assessment/presentation/pages/fas_periodic_calculator_page.dart';
import 'package:entrenaop/features/running_tools/presentation/pages/running_pace_calculator_page.dart';
import 'package:entrenaop/features/workouts/domain/services/workout_cue_service.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:trainer_access/directory/data.dart';
import 'package:trainer_access/directory/links.dart';
import 'package:trainer_access/directory/presentation.dart';
import 'package:url_launcher/url_launcher.dart';

import 'material_app_route.dart';

const guestRoot = '/explorar';

GoRoute guestRoute(GuestAccountPrompt account) => materialAppRoute(
  path: guestRoot,
  builder: (context, _) => GuestPreviewPage(onSignIn: () => context.go('/')),
  routes: [
    materialAppRoute(
      path: 'ejercicios',
      builder: (context, _) => GuestExercisePreviewPage(
        onCreate: (context) => account.show(
          context,
          message: 'Entra con tu cuenta para crear y guardar tus ejercicios.',
          returnLocation: '/library/exercises/new',
        ),
      ),
    ),
    materialAppRoute(
      path: 'sesiones',
      builder: (context, _) => GuestPage(
        title: 'Sesiones de ejemplo',
        children: [
          ListTile(
            title: const Text('Primera sesión · Fuerza base'),
            subtitle: const Text('Fuerza · 20 min'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push('$guestRoot/sesiones/fuerza'),
          ),
          ListTile(
            title: const Text('Ejemplo de carrera'),
            subtitle: const Text('Rodaje suave · 20 min'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push('$guestRoot/sesiones/carrera'),
          ),
          Builder(
            builder: (context) => OutlinedButton(
              onPressed: () => account.show(
                context,
                message:
                    'Entra con tu cuenta para crear y guardar tus sesiones.',
                returnLocation: '/plan/library?tab=personal',
              ),
              child: const Text('Crear entrenamiento'),
            ),
          ),
        ],
      ),
      routes: [
        for (final running in [false, true])
          materialAppRoute(
            path: running ? 'carrera' : 'fuerza',
            builder: (context, _) => GuestSessionPreviewPage(
              running: running,
              onContinue: (context) => account.show(
                context,
                message: running
                    ? 'Entra con tu cuenta para crear y guardar una sesión de carrera.'
                    : 'Entra con tu cuenta para entrenar y guardar tu progreso.',
                returnLocation: running
                    ? '/plan/library/new-running'
                    : '/plan/starter-session',
              ),
            ),
          ),
      ],
    ),
    materialAppRoute(
      path: 'reloj',
      builder: (_, _) => ToolClockPage(cueService: sl<WorkoutCueService>()),
    ),
    materialAppRoute(
      path: 'ritmos',
      builder: (_, _) => const RunningPaceCalculatorPage(),
    ),
    materialAppRoute(
      path: 'tgcf',
      builder: (context, _) => FasPeriodicCalculatorPage.guest(
        onGuestAction: (context, action) => account.show(
          context,
          message: switch (action) {
            FasGuestAccountAction.history =>
              'Entra con tu cuenta para consultar tu historial de pruebas.',
            FasGuestAccountAction.save => 'Entra con tu cuenta para guardar tus pruebas. Las marcas de esta consulta no se guardan automáticamente.',
          },
          returnLocation: switch (action) {
            FasGuestAccountAction.history => '/assessment/fas-history',
            FasGuestAccountAction.save => '/assessment/fas-calculator',
          },
        ),
      ),
    ),
    materialAppRoute(
      path: 'preparadores',
      builder: (context, _) => _GuestDirectory(account: account),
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
);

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
    webOnly: true,
  );

  @override
  Widget build(BuildContext context) => TrainerDirectoryPage(
    repository: _repository,
    loadPhoto: _repository.photo,
    profileId: widget.profileId,
    onOpen: (id) =>
        context.push('$guestRoot/preparadores/${Uri.encodeComponent(id)}'),
    onContact: (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
    onContactInApp: (id) => widget.account.show(
      context,
      message: 'Entra con tu cuenta para contactar con este preparador desde EntrenaOP.',
      returnLocation: '/directory/${Uri.encodeComponent(id)}',
    ),
    onSignIn: () => widget.account.show(
      context,
      message: widget.profileId == null
          ? 'Entra con tu cuenta y confirma tu correo para ver los preparadores disponibles dentro de la app.'
          : 'Entra con tu cuenta para guardar esta ficha en tus favoritos.',
      returnLocation: switch (widget.profileId) {
        final id? => '/directory/${Uri.encodeComponent(id)}',
        null => '/directory',
      },
    ),
    publicBase: trainerDirectoryPublicBase,
  );
}
