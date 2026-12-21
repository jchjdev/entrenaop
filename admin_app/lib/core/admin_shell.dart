import 'dart:async';

import 'package:entrena_ui/entrena_ui.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:workout_editor_ui/professional_tools_workspace.dart';

import 'admin_guide_steps.dart';
import 'app_config.dart';

/// Solo organiza la interfaz. Cada ruta y cada operación mantienen sus permisos.
class AdminShell extends StatefulWidget {
  const AdminShell({
    required this.path,
    required this.hasAccess,
    required this.onSignOut,
    required this.child,
    this.canManageAccounts,
    this.loadMilitaryRequestCount,
    this.hasGuidedPrograms = false,
    this.hasOperations = false,
    this.hasDirectory = false,
    this.guide,
    super.key,
  });

  final String path;
  final Future<bool> Function() hasAccess;
  final Future<bool> Function()? canManageAccounts;
  final Future<int> Function()? loadMilitaryRequestCount;
  final VoidCallback onSignOut;
  final bool hasGuidedPrograms;
  final bool hasOperations;
  final bool hasDirectory;
  final Widget child;
  final ProfessionalGuideController? guide;

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  final _scaffold = GlobalKey<ScaffoldState>();
  Timer? _militaryRequestsTimer;
  int _militaryRequestCount = 0;
  int _militaryRequestRevision = 0;
  bool _militaryRequestsLoading = false;
  late Future<({bool admin, bool accounts, bool accountsFailed})> _access =
      _loadAccess();

  Future<({bool admin, bool accounts, bool accountsFailed})>
  _loadAccess() async {
    if (!await widget.hasAccess()) {
      return (admin: false, accounts: false, accountsFailed: false);
    }
    try {
      final accounts = await widget.canManageAccounts?.call() ?? false;
      if (mounted && accounts && widget.loadMilitaryRequestCount != null) {
        unawaited(_refreshMilitaryRequestCount());
        _militaryRequestsTimer = Timer.periodic(
          const Duration(seconds: 30),
          (_) => unawaited(_refreshMilitaryRequestCount()),
        );
      }
      return (admin: true, accounts: accounts, accountsFailed: false);
    } catch (_) {
      // Un fallo comercial no bloquea la autoría ni muestra acceso a cuentas.
      return (admin: true, accounts: false, accountsFailed: true);
    }
  }

  void _retryAccess() {
    setState(() {
      _militaryRequestsTimer?.cancel();
      _militaryRequestRevision++;
      _militaryRequestCount = 0;
      _access = _loadAccess();
    });
  }

  Future<void> _refreshMilitaryRequestCount() async {
    if (_militaryRequestsLoading) return;
    _militaryRequestsLoading = true;
    final revision = _militaryRequestRevision;
    try {
      final count = await widget.loadMilitaryRequestCount!();
      if (mounted && revision == _militaryRequestRevision) {
        _updateMilitaryRequestCount(count);
      }
    } catch (_) {
      // Conserva el último recuento conocido si falla una actualización.
    } finally {
      _militaryRequestsLoading = false;
    }
  }

  void _updateMilitaryRequestCount(int count) {
    // Una revisión de la bandeja prevalece sobre una consulta anterior en vuelo.
    _militaryRequestRevision++;
    if (count != _militaryRequestCount) {
      setState(() => _militaryRequestCount = count);
    }
  }

  @override
  void dispose() {
    _militaryRequestsTimer?.cancel();
    super.dispose();
  }

  Widget? _militaryRequestsBadge({Widget? child}) {
    if (_militaryRequestCount == 0) return child;
    return Tooltip(
      message:
          'Solicitudes de tarifa militar pendientes: $_militaryRequestCount',
      child: Badge.count(count: _militaryRequestCount, child: child),
    );
  }

  void _navigate(String path) {
    _scaffold.currentState?.closeDrawer();
    if (path != widget.path) context.go(path);
  }

  @override
  Widget build(BuildContext context) => ProfessionalToolsWorkspace(
    child: widget.guide == null
        ? _buildShell(context)
        : FutureBuilder(
            future: _access,
            builder: (context, snapshot) => ProfessionalGuideHost(
              controller: widget.guide!,
              currentPath: widget.path,
              offerOnEntry:
                  widget.path == (widget.hasOperations ? '/home' : '/programs'),
              steps: snapshot.data?.admin == true
                  ? adminGuideSteps(
                      accounts: snapshot.data!.accounts,
                      operations: widget.hasOperations,
                      guided: widget.hasGuidedPrograms,
                      directory: widget.hasDirectory,
                    )
                  : const [],
              onNavigate: _navigate,
              child: _buildShell(context),
            ),
          ),
  );

  Widget _buildShell(BuildContext context) {
    final section = _sections.firstWhere(
      (section) => section.contains(widget.path),
      orElse: () => _sections.first,
    );
    final isSectionRoot =
        section.path == widget.path || widget.path == '/laboratory/push-ups';
    return AdminShellScope(
      isSectionRoot: isSectionRoot,
      onMilitaryRequestCountChanged: _updateMilitaryRequestCount,
      child: ProfessionalWorkspaceShell(
        scaffoldKey: _scaffold,
        navigation: _sidebar(),
        headerBuilder: (context, wide) => AppBar(
          automaticallyImplyLeading: false,
          leading: wide
              ? null
              : IconButton(
                  tooltip: 'Abrir navegación',
                  onPressed: () => _scaffold.currentState!.openDrawer(),
                  icon: _militaryRequestsBadge(
                    child: const Icon(Icons.menu_rounded),
                  )!,
                ),
          title: wide
              ? Text(
                  '${section.group} / ${section.label}',
                  style: Theme.of(context).textTheme.titleSmall,
                )
              : const EntrenaWordmark.adaptive(width: 132),
          actions: [
            const ProfessionalThemeButton(),
            const ProfessionalToolsButton(iconOnly: true),
            if (wide)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _EnvironmentLabel(),
              ),
            // Volver al catálogo activa primero el guard del editor;
            // cerrar sesión no debe eludirlo desde la cabecera.
            if (isSectionRoot)
              IconButton(
                tooltip: 'Cerrar sesión',
                onPressed: widget.onSignOut,
                icon: const Icon(Icons.logout_rounded),
              ),
            const SizedBox(width: 8),
          ],
        ),
        child: widget.child,
      ),
    );
  }

  Widget _sidebar() => ProfessionalNavigationSurface(
    child: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(18, 20, 18, 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: EntrenaWordmark.adaptive(width: 132),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
            child: Text(
              'ADMINISTRACIÓN',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: context.visuals.textMuted,
                letterSpacing: 1.5,
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: FutureBuilder(
              future: _access,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      const Text('No se pudo comprobar el acceso.'),
                      TextButton(
                        onPressed: _retryAccess,
                        child: const Text('Reintentar permisos'),
                      ),
                    ],
                  );
                }
                if (snapshot.data?.admin != true) {
                  return const SizedBox.shrink();
                }
                final sections = _sections.where(
                  (section) =>
                      (!section.guided || widget.hasGuidedPrograms) &&
                      (!section.operations || widget.hasOperations) &&
                      (section.path != '/directory-reports' ||
                          widget.hasDirectory) &&
                      (![
                            '/accounts',
                            '/directory-reports',
                          ].contains(section.path) ||
                          snapshot.data!.accounts),
                );
                String? group;
                return ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  children: [
                    for (final section in sections) ...[
                      if (group != section.group)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(10, 14, 10, 7),
                          child: Text(
                            group = section.group,
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(color: context.visuals.textMuted),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: ListTile(
                          key: ValueKey('admin-nav-${section.path}'),
                          dense: true,
                          minTileHeight: 38,
                          minVerticalPadding: 4,
                          selected: section.contains(widget.path),
                          selectedTileColor: context.visuals.accentSoft,
                          selectedColor: Theme.of(context)
                              .colorScheme
                              .secondary,
                          iconColor: context.visuals.textMuted,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                          leading: Icon(section.icon, size: 18),
                          title: Text(section.label),
                          trailing: section.path == '/accounts'
                              ? _militaryRequestsBadge()
                              : null,
                          minLeadingWidth: 22,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                          ),
                          onTap: () => _navigate(section.path),
                        ),
                      ),
                    ],
                    Builder(
                      builder: (toolContext) => ListTile(
                        key: const ValueKey('admin-tool-calculator'),
                        leading: const Icon(Icons.speed),
                        title: const Text('Calculadora de ritmos'),
                        onTap: () {
                          _scaffold.currentState?.closeDrawer();
                          ProfessionalToolsWorkspace.openCalculator(
                            toolContext,
                          );
                        },
                      ),
                    ),
                    if (snapshot.data!.accountsFailed)
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Acceso a cuentas sin comprobar.'),
                            TextButton(
                              onPressed: _retryAccess,
                              child: const Text('Reintentar permisos'),
                            ),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          const ProfessionalGuideButton(navigation: true),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(20),
            child: _EnvironmentLabel(),
          ),
        ],
      ),
    ),
  );
}

class AdminAccountPage extends StatelessWidget {
  const AdminAccountPage({super.key, this.email});

  final String? email;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      ProfessionalSectionHeader(title: 'Mi cuenta', subtitle: email),
      const SizedBox(height: 16),
      const ProfessionalGuideButton(),
    ],
  );
}

class _EnvironmentLabel extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.circle, size: 7, color: context.visuals.warning),
      const SizedBox(width: 8),
      Flexible(
        child: Text(
          AppConfig.isDevelopment ? 'Desarrollo' : 'Producción',
          style: Theme.of(context).textTheme.labelMedium,
        ),
      ),
    ],
  );
}

class AdminShellScope extends InheritedWidget {
  const AdminShellScope({
    required this.isSectionRoot,
    this.onMilitaryRequestCountChanged,
    required super.child,
    super.key,
  });
  final bool isSectionRoot;
  final ValueChanged<int>? onMilitaryRequestCountChanged;

  static ValueChanged<int>? militaryRequestCountChanged(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<AdminShellScope>()
          ?.onMilitaryRequestCountChanged;

  static bool hidesAppBar(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<AdminShellScope>()
          ?.isSectionRoot ??
      false;

  @override
  bool updateShouldNotify(AdminShellScope oldWidget) =>
      isSectionRoot != oldWidget.isSectionRoot ||
      onMilitaryRequestCountChanged != oldWidget.onMilitaryRequestCountChanged;
}

class _AdminSection {
  const _AdminSection(
    this.group,
    this.label,
    this.path,
    this.icon, {
    this.guided = false,
    this.operations = false,
  });
  final String group, label, path;
  final IconData icon;
  final bool guided, operations;

  bool contains(String location) =>
      location == path ||
      location.startsWith('$path/') ||
      (path == '/accounts' && location == '/trainers');
}

const _sections = [
  _AdminSection(
    'Inicio',
    'Pendientes',
    '/home',
    Icons.dashboard_outlined,
    operations: true,
  ),
  _AdminSection(
    'Contenido',
    'Programas guiados',
    '/guided-programs',
    Icons.auto_stories_outlined,
    guided: true,
  ),
  _AdminSection(
    'Contenido',
    'Sesiones',
    '/sessions',
    Icons.view_agenda_outlined,
  ),
  _AdminSection(
    'Contenido',
    'Calentamientos',
    '/warmups',
    Icons.self_improvement_rounded,
    guided: true,
  ),
  _AdminSection(
    'Contenido',
    'Ejercicios',
    '/exercises',
    Icons.fitness_center_rounded,
  ),
  _AdminSection(
    'Preparación deportiva',
    'Preparaciones',
    '/programs',
    Icons.account_tree_outlined,
  ),
  _AdminSection(
    'Gestión',
    'Cuentas y Pro',
    '/accounts',
    Icons.manage_accounts_outlined,
  ),
  _AdminSection(
    'Gestión',
    'Denuncias del directorio',
    '/directory-reports',
    Icons.flag_outlined,
  ),
  _AdminSection(
    'Gestión',
    'Calidad del catálogo',
    '/quality',
    Icons.fact_check_outlined,
    operations: true,
  ),
  _AdminSection(
    'Gestión',
    'Historial editorial',
    '/history',
    Icons.history,
    operations: true,
  ),
  _AdminSection(
    'Herramientas',
    'Estado del sistema',
    '/system',
    Icons.monitor_heart_outlined,
    operations: true,
  ),
  _AdminSection(
    'Herramientas',
    'Laboratorio',
    '/laboratory',
    Icons.science_outlined,
  ),
  _AdminSection('Cuenta', 'Mi cuenta', '/settings', Icons.settings_outlined),
];
