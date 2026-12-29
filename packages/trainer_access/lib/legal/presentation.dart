import 'package:flutter/material.dart';

import 'adult_registration.dart';
import 'domain.dart';
import 'documents.dart';

class AdultConfirmationField extends FormField<bool> {
  AdultConfirmationField({required super.enabled, super.key})
    : super(
        initialValue: false,
        validator: validateAdultConfirmation,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        builder: (field) => CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: field.value ?? false,
          onChanged: field.widget.enabled ? field.didChange : null,
          title: const Text('Tengo 18 años o más'),
          subtitle: field.hasError
              ? Text(
                  field.errorText!,
                  style: TextStyle(
                    color: Theme.of(field.context).colorScheme.error,
                  ),
                )
              : null,
        ),
      );
}

class TrialLegalLinks extends StatelessWidget {
  const TrialLegalLinks({this.repository, super.key});
  final TermsRepository? repository;
  @override
  Widget build(BuildContext context) => Wrap(
    children: [
      for (final privacy in [false, true])
        TextButton(
          onPressed: () => showDialog<void>(
            context: context,
            builder: (dialog) => Dialog.fullscreen(
              child: Scaffold(
                appBar: AppBar(
                  leading: const CloseButton(),
                  title: Text(privacy ? 'Privacidad' : 'Condiciones de uso'),
                ),
                body: SafeArea(
                  child: TrialDocument(
                    privacy: privacy,
                    repository: repository,
                  ),
                ),
              ),
            ),
          ),
          child: Text(privacy ? 'Privacidad' : 'Condiciones de uso'),
        ),
    ],
  );
}

class TrialDocument extends StatelessWidget {
  const TrialDocument({
    required this.privacy,
    this.repository,
    this.contactEmail = 'ayuda@entrenaop.es',
    super.key,
  });
  final bool privacy;
  final TermsRepository? repository;
  final String contactEmail;
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 760),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            privacy ? 'Privacidad en EntrenaOP' : 'Uso de EntrenaOP',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            privacy
                ? 'Versión de pruebas · 29 de diciembre de 2026'
                : 'Versión de pruebas · 28 de diciembre de 2026',
          ),
          for (final (title, body) in privacy ? trialPrivacy : trialTerms)
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(body),
                ],
              ),
            ),
          const SizedBox(height: 20),
          const Text('Equipo de ayuda de EntrenaOP'),
          SelectableText(contactEmail),
          if (!privacy && repository != null)
            TermsAcceptance(
              key: ObjectKey(repository),
              repository: repository!,
            ),
        ],
      ),
    ),
  );
}

class TermsAcceptance extends StatefulWidget {
  const TermsAcceptance({required this.repository, super.key});
  final TermsRepository repository;
  @override
  State<TermsAcceptance> createState() => _TermsAcceptanceState();
}

class _TermsAcceptanceState extends State<TermsAcceptance>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  bool busy = true, failed = false;
  DateTime? receipt;
  @override
  void initState() {
    super.initState();
    _run(false);
  }

  Future<void> _run(bool accept) async {
    try {
      final result = accept
          ? await widget.repository.accept()
          : await widget.repository.acceptedAt();
      if (mounted) {
        setState(() {
          receipt = result;
          busy = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          busy = false;
          failed = true;
        });
      }
    }
  }

  void _submit() {
    if (busy || receipt != null) return;
    final accept = !failed;
    setState(() {
      busy = true;
      failed = false;
    });
    // Tras un fallo se consulta primero por si solo se perdió la respuesta.
    _run(accept);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final date = receipt?.toLocal();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Divider(),
          const Text('Versión de las condiciones · $termsVersion'),
          const SizedBox(height: 12),
          if (busy)
            const LinearProgressIndicator()
          else if (date != null)
            Text(
              'Aceptadas el ${date.day}/${date.month}/${date.year} con esta cuenta.',
            )
          else ...[
            Text(
              failed
                  ? 'No hemos podido comprobar la aceptación. Vuelve a consultar su estado.'
                  : 'La aceptación es opcional durante las pruebas y se aplica a esta cuenta en ambas aplicaciones.',
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _submit,
              child: Text(
                failed
                    ? 'Consultar de nuevo'
                    : 'Acepto las condiciones de prueba',
              ),
            ),
          ],
        ],
      ),
    );
  }
}
