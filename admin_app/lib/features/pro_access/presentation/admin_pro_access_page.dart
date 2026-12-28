import 'package:entrena_ui/entrena_ui.dart';

import '../../operations/application/admin_operations_repository.dart';
import '../../operations/presentation/admin_operations_pages.dart';

import 'package:flutter/material.dart';

import '../../../core/admin_shell.dart';
import '../../../core/admin_management_table.dart';

import 'package:trainer_access/repository_failure.dart';

import '../application/admin_pro_access_repository.dart';
import 'admin_military_promotion_card.dart';
import 'admin_military_request_queue.dart';
import 'admin_pro_campaigns_card.dart';
import 'admin_account_deletion_queue.dart';
import 'admin_trainer_withdrawals.dart';
import '../../../core/app_config.dart';

import 'package:trainer_access/application/trainer_access.dart';

import '../../trainer_access/presentation/admin_trainer_access_card.dart';

import 'package:go_router/go_router.dart';

class AdminProAccessPage extends StatefulWidget {
  const AdminProAccessPage({
    required this.repository,
    this.operations,
    this.trainers,
    super.key,
  });
  final AdminProAccessRepository repository;
  final AdminOperationsRepository? operations;
  final TrainerRepository? trainers;
  @override
  State<AdminProAccessPage> createState() => _AdminProAccessPageState();
}

class _AccountIdentity extends StatelessWidget {
  const _AccountIdentity({required this.account});

  final AdminAccountSummary account;

  @override
  Widget build(BuildContext context) {
    final trainer = switch (account.trainerStatus) {
      AdminTrainerStatus.active => 'Preparador',
      AdminTrainerStatus.suspended => 'Preparador suspendido',
      AdminTrainerStatus.inactive => 'Preparador inactivo',
      AdminTrainerStatus.none => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(account.email),
        if (trainer != null || account.militaryEligible)
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              if (trainer != null)
                Chip(
                  label: Text(trainer),
                  visualDensity: VisualDensity.compact,
                ),
              if (account.militaryEligible)
                const Chip(
                  label: Text('Militar'),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
      ],
    );
  }
}

class _AdminProAccessPageState extends State<AdminProAccessPage> {
  final _email = TextEditingController();
  final _reason = TextEditingController(text: 'Acceso Pro gratuito');
  final _scroll = ScrollController();
  AdminAccountDirectory? _directory;
  String _appliedSearch = '';
  String? _cursor;
  List<String?> _previousCursors = [];
  AdminAccountAccess? _account;
  String? _resolvedEmail, _error;
  bool _busy = false;
  int _days = 30;
  DateTime? _customDate;

  @override
  void initState() {
    super.initState();
    _loadDirectory();
  }

  void _scrollToTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scroll.hasClients) _scroll.jumpTo(0);
    });
  }

  Future<void> _loadDirectory({
    String? search,
    String? cursor,
    List<String?>? previous,
  }) async {
    if (_busy) return;
    final query = search ?? _appliedSearch;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final directory = await widget.repository.list(
        search: query,
        afterId: cursor,
      );
      if (!mounted) return;
      setState(() {
        _directory = directory;
        _cursor = cursor;
        _appliedSearch = query;
        _previousCursors = previous ?? _previousCursors;
      });
      _scrollToTop();
    } on RepositoryFailure catch (error) {
      if (mounted) {
        setState(() {
          if (error.kind == RepositoryFailureKind.forbidden) _directory = null;
          _error =
              [
                RepositoryFailureKind.forbidden,
                RepositoryFailureKind.invalidInput,
              ].contains(error.kind)
              ? error.message
              : 'No se han podido cargar las cuentas. Vuelve a intentarlo.';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              'No se han podido cargar las cuentas. Vuelve a intentarlo.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _openAccount(AdminAccountSummary summary) async {
    if (_busy) return;
    _resolvedEmail = summary.email;
    await _perform(() async {
      final account = await widget.repository.find(summary.email);
      // Un correo cambiado/reasignado no debe abrir otra identidad de la lista.
      if (account.userId != summary.userId) {
        throw const RepositoryFailure(
          RepositoryFailureKind.invalidInput,
          'La cuenta ha cambiado. Actualiza la lista antes de continuar.',
        );
      }
      return account;
    });
    _scrollToTop();
  }

  List<Widget> _directoryWidgets(BuildContext context) {
    final desktop = ProfessionalWorkspaceScope.isDesktop(context);
    final search = TextField(
      controller: _email,
      enabled: !_busy,
      keyboardType: TextInputType.emailAddress,
      decoration: const InputDecoration(
        labelText: 'Buscar por correo',
        hintText: 'Puedes escribir solo una parte',
      ),
      onSubmitted: (_) =>
          _loadDirectory(search: _email.text.trim(), previous: []),
    );
    final actions = Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        FilledButton.icon(
          onPressed: _busy
              ? null
              : () => _loadDirectory(search: _email.text.trim(), previous: []),
          icon: const Icon(Icons.search),
          label: const Text('Buscar'),
        ),
        OutlinedButton.icon(
          onPressed: _busy ? null : () => _loadDirectory(cursor: _cursor),
          icon: const Icon(Icons.refresh),
          label: const Text('Actualizar lista'),
        ),
      ],
    );
    return [
      if (desktop)
        Row(
          spacing: 12,
          children: [
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: search,
              ),
            ),
            actions,
          ],
        )
      else ...[
        search,
        const SizedBox(height: 12),
        actions,
      ],
      const SizedBox(height: 20),
      if (_directory case final directory?) ...[
        if (directory.accounts.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Text('No hay cuentas que coincidan con la búsqueda.'),
          ),
        if (desktop && directory.accounts.isNotEmpty)
          AdminManagementTable(
            columns: const [('Correo', 3), ('Acceso', 2)],
            rows: [
              for (final account in directory.accounts)
                (
                  cells: <Widget>[
                    _AccountIdentity(account: account),
                    Text(account.description),
                  ],
                  onTap: _busy ? null : () => _openAccount(account),
                ),
            ],
          ),
        if (!desktop)
          for (final account in directory.accounts)
            Card(
              child: ListTile(
                enabled: !_busy,
                leading: Icon(
                  account.isPro
                      ? Icons.workspace_premium_outlined
                      : Icons.person_outline,
                ),
                title: _AccountIdentity(account: account),
                subtitle: Text(account.description),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _openAccount(account),
              ),
            ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            OutlinedButton(
              onPressed: _busy || _previousCursors.isEmpty
                  ? null
                  : () => _loadDirectory(
                      cursor: _previousCursors.last,
                      previous: _previousCursors
                          .take(_previousCursors.length - 1)
                          .toList(),
                    ),
              child: const Text('Anterior'),
            ),
            Text('Página ${_previousCursors.length + 1}'),
            OutlinedButton(
              onPressed: _busy || directory.nextCursor == null
                  ? null
                  : () => _loadDirectory(
                      cursor: directory.nextCursor,
                      previous: [..._previousCursors, _cursor],
                    ),
              child: const Text('Siguiente'),
            ),
          ],
        ),
      ],
    ];
  }

  @override
  void dispose() {
    _email.dispose();
    _reason.dispose();
    _scroll.dispose();
    super.dispose();
  }

  String _date(DateTime value) {
    final local = value.toLocal();
    return '${local.day}/${local.month}/${local.year}';
  }

  Future<void> _perform(Future<AdminAccountAccess> Function() operation) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final account = await operation();
      if (mounted) setState(() => _account = account);
    } on RepositoryFailure catch (error) {
      if (mounted) {
        setState(() {
          if (error.kind == RepositoryFailureKind.forbidden) {
            _account = null;
            _directory = null;
            _resolvedEmail = null;
          }
          _error =
              const [
                RepositoryFailureKind.forbidden,
                RepositoryFailureKind.invalidInput,
              ].contains(error.kind)
              ? error.message
              : 'No se ha podido gestionar el acceso. Vuelve a intentarlo.';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              'No se ha podido gestionar el acceso. Vuelve a intentarlo.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _changeGift(bool enabled) async {
    final account = _account;
    final email = _resolvedEmail;
    if (_busy ||
        account == null ||
        email == null ||
        !account.giftManagementEnabled) {
      return;
    }
    final reason = _reason.text.trim();
    if (reason.length < 3 ||
        reason.length > 200 ||
        (enabled && _days == -1 && _customDate == null)) {
      setState(
        () => _error =
            'Indica un motivo de al menos 3 caracteres y una fecha válida.',
      );
      return;
    }
    final now = DateTime.now();
    final until = !enabled || _days == 0
        ? null
        : _days == -1
        ? _customDate
        : DateTime(now.year, now.month, now.day + _days, 23, 59, 59);
    if (enabled && until != null && !until.isAfter(now)) {
      setState(() => _error = 'La fecha de fin debe ser posterior a hoy.');
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(enabled ? 'Conceder Pro gratuito' : 'Retirar Pro gratuito'),
        content: Text(
          '$email\n\n${enabled
              ? until == null
                    ? 'Sin fecha de fin, hasta que lo retires. No se realizará ningún cobro.'
                    : 'Hasta el ${_date(until)}. No se realizará ningún cobro.'
              : account.subscriptionActive
              ? 'Se retira el acceso gratuito. La suscripción vigente seguirá dando acceso Pro.'
              : account.trainerProValidUntil != null
              ? 'Se retira el acceso gratuito. La prestación vigente de Trainer seguirá dando acceso Pro.'
              : 'La cuenta pasará a Free. Sus datos e historial se conservan.'}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Volver'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
    if (confirmed != true ||
        !mounted ||
        _account?.userId != account.userId ||
        _resolvedEmail != email) {
      return;
    }
    await _perform(
      () => widget.repository.setAccess(
        account.userId,
        enabled: enabled,
        validUntil: until,
        reason: reason,
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final first = DateTime(now.year, now.month, now.day + 1);
    final chosen = await showDatePicker(
      context: context,
      initialDate: _customDate != null && _customDate!.isAfter(first)
          ? _customDate!
          : first,
      firstDate: first,
      lastDate: DateTime(now.year + 20, 12, 31),
      helpText: 'Fecha de fin del Pro gratuito',
      cancelText: 'Volver',
      confirmText: 'Seleccionar',
      fieldLabelText: 'Fecha de fin',
      errorFormatText: 'Fecha no válida',
      errorInvalidText: 'Elige una fecha posterior a hoy',
    );
    if (chosen != null && mounted) {
      setState(
        () => _customDate = DateTime(
          chosen.year,
          chosen.month,
          chosen.day,
          23,
          59,
          59,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AdminShellScope.hidesAppBar(context)
        ? null
        : AppBar(title: const Text('Cuentas y Pro')),
    body: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: ProfessionalWorkspaceScope.isDesktop(context) ? 1280 : 680,
        ),
        child: ListView(
          controller: _scroll,
          padding: const EdgeInsets.all(24),
          children: [
            ProfessionalSectionHeader(
              title: _account == null
                  ? 'Cuentas registradas'
                  : _resolvedEmail ?? 'Acceso de la cuenta',
              subtitle: _account == null
                  ? 'Consulta las cuentas y gestiona el acceso Pro gratuito.'
                  : 'Las compras se gestionan por separado del acceso gratuito.',
              alignActionsEnd: true,
              actions: [
                if (widget.trainers != null)
                  OutlinedButton.icon(
                    onPressed: _busy ? null : () => context.go('/trainers'),
                    icon: const Icon(Icons.badge_outlined),
                    label: const Text('Gestionar entrenadores'),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            if (_account == null &&
                AppConfig.isDevelopment &&
                widget.repository is AdminWithdrawalRepository)
              AdminTrainerWithdrawals(
                repository: widget.repository as AdminWithdrawalRepository,
              ),
            if (_account == null &&
                widget.repository is AdminAccountDeletionRepository)
              AdminAccountDeletionQueue(
                repository: widget.repository as AdminAccountDeletionRepository,
              ),
            if (_account == null &&
                AppConfig.isDevelopment &&
                widget.repository is AdminMilitaryPromotionRepository)
              AdminMilitaryRequestQueue(
                repository:
                    widget.repository as AdminMilitaryPromotionRepository,
                onCountChanged: AdminShellScope.militaryRequestCountChanged(
                  context,
                ),
              ),
            if (_account == null &&
                AppConfig.isDevelopment &&
                widget.repository is AdminProCampaignRepository)
              AdminProCampaignsCard(
                repository: widget.repository as AdminProCampaignRepository,
              ),
            if (_account == null)
              ..._directoryWidgets(context)
            else
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _busy
                      ? null
                      : () {
                          setState(() {
                            _account = null;
                            _resolvedEmail = null;
                            _error = null;
                          });
                          _loadDirectory(cursor: _cursor);
                        },
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Volver a las cuentas'),
                ),
              ),
            if (_busy)
              const Padding(
                padding: EdgeInsets.all(16),
                child: LinearProgressIndicator(),
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text(_error!),
              ),
            if (_account case final account?) ...[
              if (AppConfig.isDevelopment &&
                  widget.repository is AdminMilitaryPromotionRepository)
                AdminMilitaryPromotionCard(
                  key: ValueKey('military-${account.userId}'),
                  repository:
                      widget.repository as AdminMilitaryPromotionRepository,
                  userId: account.userId,
                ),
              if (widget.trainers case final trainers?)
                AdminTrainerAccessCard(
                  key: ValueKey('trainer-${account.userId}'),
                  repository: trainers,
                  userId: account.userId,
                ),
              if (widget.operations case final operations?)
                AdminAccountSupport(
                  key: ValueKey(account.userId),
                  repository: operations,
                  userId: account.userId,
                ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        account.isPro ? 'Pro activo' : 'Cuenta Free',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Ejercicios propios: ${account.exercises} · Sesiones propias: ${account.sessions}',
                      ),
                      const Divider(height: 32),
                      const Text(
                        'Pro gratuito',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        !account.freeProActive
                            ? 'Sin acceso gratuito vigente.'
                            : account.freeProValidUntil == null
                            ? 'Activo sin fecha de fin.'
                            : 'Activo hasta el ${_date(account.freeProValidUntil!)}.',
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Suscripción',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        !account.subscriptionActive
                            ? 'Sin suscripción vigente.'
                            : '${account.subscriptionEnvironment == 'SANDBOX' ? 'Suscripción de prueba' : 'Suscripción de tienda'} · ${switch (account.subscriptionProduct) {
                                'entrenaop_pro_military_annual' || 'entrenaop_pro_military_annual_apple' => 'Anual militar',
                                'entrenaop_pro_annual' => 'Anual',
                                _ => 'Mensual',
                              }}',
                      ),
                      if (account.subscriptionActive &&
                          account.subscriptionValidUntil != null)
                        Text(
                          'Acceso hasta el ${_date(account.subscriptionValidUntil!)}.',
                        ),
                      if (account.trainerProValidUntil case final until?) ...[
                        const SizedBox(height: 16),
                        const Text(
                          'Pro incluido en Trainer',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${account.trainerProSource == 'trainer_plan' ? 'Plan profesional' : 'Servicio de preparación'} · Hasta el ${_date(until)}.',
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Administrar Pro gratuito',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              const Text(
                'Retirar un regalo no cancela una suscripción vigente. Los cambios quedan registrados con su motivo.',
              ),
              if (!account.giftManagementEnabled)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'La gestión de Pro gratuito no está habilitada en este entorno.',
                  ),
                ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                initialValue: _days,
                decoration: const InputDecoration(
                  labelText: 'Duración del Pro gratuito',
                ),
                items: const [
                  DropdownMenuItem(value: 0, child: Text('Sin fecha de fin')),
                  DropdownMenuItem(value: 1, child: Text('1 día')),
                  DropdownMenuItem(value: 7, child: Text('7 días')),
                  DropdownMenuItem(value: 30, child: Text('30 días')),
                  DropdownMenuItem(value: 90, child: Text('90 días')),
                  DropdownMenuItem(value: 365, child: Text('1 año')),
                  DropdownMenuItem(
                    value: -1,
                    child: Text('Elegir fecha de fin'),
                  ),
                ],
                onChanged: _busy || !account.giftManagementEnabled
                    ? null
                    : (value) {
                        if (value != null) setState(() => _days = value);
                      },
              ),
              if (_days == -1)
                TextButton.icon(
                  onPressed: _busy || !account.giftManagementEnabled
                      ? null
                      : _pickDate,
                  icon: const Icon(Icons.event),
                  label: Text(
                    _customDate == null
                        ? 'Seleccionar fecha'
                        : _date(_customDate!),
                  ),
                ),
              const SizedBox(height: 16),
              TextField(
                controller: _reason,
                enabled: !_busy && account.giftManagementEnabled,
                maxLength: 200,
                decoration: const InputDecoration(
                  labelText: 'Motivo del Pro gratuito',
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _busy || !account.giftManagementEnabled
                    ? null
                    : () => _changeGift(true),
                child: Text(
                  account.freeProActive
                      ? 'Cambiar Pro gratuito'
                      : 'Conceder Pro gratuito',
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed:
                    _busy ||
                        !account.giftManagementEnabled ||
                        !account.freeProActive
                    ? null
                    : () => _changeGift(false),
                child: const Text('Retirar Pro gratuito'),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
