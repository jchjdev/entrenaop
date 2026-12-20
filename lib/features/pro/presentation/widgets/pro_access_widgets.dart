import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../domain/pro_access.dart';
import '../../domain/pro_offer.dart';
import '../../domain/pro_purchases.dart';
import '../pages/pro_pages.dart';

typedef LoadProAccess = Future<ProAccess> Function();

/// No conserva concesiones locales ni convierte un fallo de consulta en Free.
class ProAccessBuilder extends StatefulWidget {
  const ProAccessBuilder({
    required this.load,
    required this.builder,
    this.showRefresh = false,
    this.refreshAtExpiry = false,
    this.retryWhileFree = false,
    this.keepFreeContentWhileRefreshing = false,
    super.key,
  });
  final LoadProAccess load;
  final Widget Function(BuildContext, ProAccess) builder;
  final bool showRefresh;
  final bool refreshAtExpiry;
  final bool retryWhileFree;
  final bool keepFreeContentWhileRefreshing;
  @override
  State<ProAccessBuilder> createState() => _ProAccessBuilderState();
}

class _ProAccessBuilderState extends State<ProAccessBuilder>
    with WidgetsBindingObserver {
  late Future<ProAccess> _access;
  Timer? _expiryTimer;
  Timer? _freeRetryTimer;
  int _remainingFreeRetries = 0;
  bool _checkingRenewal = false;
  ProAccess? _lastResolvedAccess;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _reload();
  }

  void _reload({bool retry = false}) {
    _expiryTimer?.cancel();
    _freeRetryTimer?.cancel();
    if (!retry) {
      _remainingFreeRetries = 5;
      _checkingRenewal = false;
    }
    final request = Future<ProAccess>.sync(widget.load);
    _access = request;
    if (widget.refreshAtExpiry || widget.retryWhileFree) {
      unawaited(
        request.then<void>((access) {
          if (!mounted || !identical(_access, request)) return;
          if (widget.refreshAtExpiry &&
              access.followsExpiredSubscription(_lastResolvedAccess)) {
            // Una renovación puede llegar al servidor después del vencimiento.
            // Cada respuesta sigue siendo la vigencia real confirmada.
            _checkingRenewal = true;
            _remainingFreeRetries = 15;
          }
          _lastResolvedAccess = access;
          if (!access.isPro &&
              (widget.retryWhileFree || _checkingRenewal) &&
              _remainingFreeRetries > 0) {
            // Una notificación de compra puede llegar después de regresar de la tienda.
            _remainingFreeRetries--;
            _freeRetryTimer = Timer(const Duration(seconds: 4), () {
              if (!mounted || ModalRoute.of(context)?.isCurrent == false) {
                return;
              }
              final lifecycle = WidgetsBinding.instance.lifecycleState;
              if (lifecycle == null || lifecycle == AppLifecycleState.resumed) {
                setState(() => _reload(retry: true));
              }
            });
          }
          if (!access.isPro || !widget.refreshAtExpiry) return;
          final expiry = access.validUntil;
          if (expiry == null) return;
          final remaining = expiry.difference(access.checkedAt);
          if (remaining <= Duration.zero) return;
          _expiryTimer = Timer(remaining + const Duration(seconds: 1), () {
            if (mounted) setState(_reload);
          });
        }, onError: (Object _, StackTrace _) {}),
      );
    }
  }

  @override
  void didUpdateWidget(covariant ProAccessBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.load != widget.load ||
        oldWidget.refreshAtExpiry != widget.refreshAtExpiry ||
        oldWidget.retryWhileFree != widget.retryWhileFree) {
      _reload();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) setState(_reload);
  }

  @override
  void dispose() {
    _expiryTimer?.cancel();
    _freeRetryTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<ProAccess>(
    future: _access,
    builder: (context, snapshot) {
      // El diálogo de la tienda reanuda la app mientras la compra aún está
      // pendiente. Mantener el panel Free evita destruir el cubit que la confirma.
      final keepFree =
          widget.keepFreeContentWhileRefreshing &&
          snapshot.hasData &&
          !snapshot.requireData.isPro;
      if (snapshot.connectionState != ConnectionState.done && !keepFree) {
        return const Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        );
      }
      if (snapshot.hasError || !snapshot.hasData) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'No se ha podido comprobar tu acceso. Vuelve a intentarlo.',
            ),
            TextButton(
              onPressed: () => setState(_reload),
              child: const Text('Reintentar'),
            ),
          ],
        );
      }
      final content = widget.builder(context, snapshot.requireData);
      if (!widget.showRefresh) return content;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          content,
          TextButton(
            onPressed: () => setState(_reload),
            child: const Text('Actualizar acceso'),
          ),
        ],
      );
    },
  );
}

class ProAccessGate extends StatelessWidget {
  const ProAccessGate({
    required this.load,
    required this.child,
    this.offerContext = const ProOfferContext(),
    this.purchases,
    super.key,
  });
  final LoadProAccess load;
  final Widget child;
  final ProOfferContext offerContext;
  final ProPurchaseRepository? purchases;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ProAccessBuilder(
        load: load,
        keepFreeContentWhileRefreshing: true,
        builder: (_, access) => access.isPro
            ? child
            : ProOfferPage(
                offerContext: offerContext,
                purchases: purchases,
                loadAccess: load,
              ),
      ),
    ),
  );
}

class PersonalQuotaBanner extends StatelessWidget {
  const PersonalQuotaBanner({
    required this.load,
    required this.sessions,
    super.key,
  });
  final LoadProAccess load;
  final bool sessions;
  @override
  Widget build(BuildContext context) => ProAccessBuilder(
    load: load,
    builder: (_, access) {
      final count = sessions
          ? access.personalSessions
          : access.personalExercises;
      final limit = sessions ? access.sessionLimit : access.exerciseLimit;
      final label = sessions ? 'Sesiones propias' : 'Ejercicios propios';
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(
          limit == null
              ? '$label: $count · Pro'
              : '$label: $count/$limit · Free',
          style: Theme.of(context).textTheme.labelLarge,
        ),
      );
    },
  );
}

Future<void> showProRestriction(
  BuildContext context,
  ProAccessDenied denied,
) async {
  final open = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Amplía tu acceso con Pro'),
      content: Text(
        '${denied.message}\n\n${denied.restriction == ProRestriction.guidedPrograms ? 'Tu progreso y tus entrenamientos se conservan.' : 'Tu borrador y lo que ya has guardado se conservan.'}',
      ),
      actions: [
        TextButton(
          onPressed: () => context.pop(false),
          child: const Text('Volver'),
        ),
        FilledButton(
          onPressed: () => context.pop(true),
          child: const Text('Ver Pro'),
        ),
      ],
    ),
  );
  if (open == true && context.mounted) await context.push('/pro');
}
