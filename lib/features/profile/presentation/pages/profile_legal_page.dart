import 'package:trainer_access/legal/domain.dart';
import 'package:trainer_access/legal/presentation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Información de la versión de pruebas; no sustituye condiciones de venta.
class ProfileLegalPage extends StatelessWidget {
  const ProfileLegalPage({
    required this.privacy,
    this.repository,
    required this.contactEmail,
    super.key,
  });
  final bool privacy;
  final TermsRepository? repository;
  final String contactEmail;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(privacy ? 'Privacidad' : 'Condiciones de uso'),
        leading: BackButton(
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
      ),
      body: SafeArea(
        child: TrialDocument(
          privacy: privacy,
          repository: repository,
          contactEmail: contactEmail,
        ),
      ),
    );
  }
}
