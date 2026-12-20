import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:trainer_access/application/trainer_security.dart';
import 'package:trainer_access/application/trainer_messages.dart';

import '../domain/coach_workspace_repository.dart';

/// Estado efímero por cuenta. Un fallo nunca se interpreta como permiso vigente.
class CoachWorkspaceController extends ChangeNotifier {
  CoachWorkspaceController({required this.repository, required this.security});
  final CoachWorkspaceRepository repository;
  final TrainerSecurity security;
  bool enabled = false, assured = false, loading = true;
  bool _disposed = false;
  int _generation = 0;
  String? error;
  TrainerMessageInbox? inbox;
  List<CoachAssignment> reviews = [];
  List<CoachTechniquePending> technique = [];
  bool followUpFailed = false;
  // Perfil sirve de puerta al espacio profesional; visitarlo no sustituye la
  // última sección de entrenamiento. Sin una visita previa se vuelve a Perfil.
  int? athleteIndex;
  int libraryRevision = 0;
  bool get canRead => enabled && assured && !loading && error == null;
  int get unread => (inbox?.totalUnread ?? 0) + (inbox?.contactUnread ?? 0);
  int get pendingContacts => inbox?.contactPending ?? 0;
  int get pendingFollowUp => reviews.length + technique.length;

  void sessionSaved() {
    libraryRevision++;
    notifyListeners();
  }

  Future<void> refresh() async {
    if (_disposed) return;
    final generation = ++_generation;
    try {
      final account = await repository.account();
      if (_disposed || generation != _generation) return;
      final verified = account.enabled && await security.assured();
      if (_disposed || generation != _generation) return;
      final nextInbox = verified ? await repository.inbox() : null;
      if (_disposed || generation != _generation) return;
      enabled = account.enabled;
      assured = verified;
      inbox = nextInbox;
      if (!verified) {
        reviews = [];
        technique = [];
        followUpFailed = false;
      }
      loading = false;
      error = null;
    } catch (_) {
      if (_disposed || generation != _generation) return;
      assured = false;
      inbox = null;
      reviews = [];
      technique = [];
      followUpFailed = false;
      loading = false;
      error = 'No se pudo verificar el acceso profesional. Reintenta.';
    }
    notifyListeners();
    if (canRead) await _refreshFollowUp(generation);
  }

  Future<void> _refreshFollowUp(int generation) async {
    try {
      final alerts = await repository.followUpAlerts();
      if (_disposed || generation != _generation || !canRead) return;
      reviews = alerts.reviews;
      technique = alerts.videos;
      followUpFailed = false;
    } catch (_) {
      if (_disposed || generation != _generation || !canRead) return;
      followUpFailed = true;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    inbox = null;
    super.dispose();
  }
}
