import 'package:flutter/material.dart';

enum WorkoutSessionAction { screen, lockPermission, finish, discard }

Future<WorkoutSessionAction?> showWorkoutSessionOptions(
  BuildContext context, {
  required bool showScreenControl,
  required bool keepScreenOn,
  required bool offerLockPermission,
}) => showModalBottomSheet<WorkoutSessionAction>(
  context: context,
  showDragHandle: true,
  useSafeArea: true,
  isScrollControlled: true,
  constraints: const BoxConstraints(maxWidth: 520),
  builder: (context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    void select(WorkoutSessionAction action) => Navigator.pop(context, action);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Opciones de sesión',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                IconButton(
                  tooltip: 'Cerrar opciones',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (showScreenControl || offerLockPermission) ...[
              if (showScreenControl)
                Material(
                  color: keepScreenOn
                      ? colors.primaryContainer
                      : colors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(16),
                  clipBehavior: Clip.antiAlias,
                  child: SwitchListTile.adaptive(
                    secondary: Icon(
                      Icons.light_mode_outlined,
                      color: colors.primary,
                    ),
                    value: keepScreenOn,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    title: const Text('Mantener pantalla encendida'),
                    onChanged: (_) => select(WorkoutSessionAction.screen),
                  ),
                ),
              if (offerLockPermission)
                ListTile(
                  leading: Icon(
                    Icons.screen_lock_portrait_rounded,
                    color: colors.primary,
                  ),
                  title: const Text('Permitir vista en pantalla bloqueada'),
                  onTap: () => select(WorkoutSessionAction.lockPermission),
                ),
              const Divider(height: 28),
            ],
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 4,
              ),
              leading: Icon(Icons.flag_outlined, color: colors.primary),
              title: const Text('Finalizar y conservar lo realizado'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => select(WorkoutSessionAction.finish),
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 4,
              ),
              leading: const Icon(Icons.delete_outline_rounded),
              iconColor: colors.error,
              textColor: colors.error,
              title: const Text('Descartar sesión'),
              onTap: () => select(WorkoutSessionAction.discard),
            ),
          ],
        ),
      ),
    );
  },
);
