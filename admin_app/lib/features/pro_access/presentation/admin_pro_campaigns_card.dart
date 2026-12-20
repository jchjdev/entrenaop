import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../application/admin_pro_access_repository.dart';

class AdminProCampaignsCard extends StatefulWidget {
  const AdminProCampaignsCard({required this.repository, super.key});

  final AdminProCampaignRepository repository;

  @override
  State<AdminProCampaignsCard> createState() => _AdminProCampaignsCardState();
}

class _AdminProCampaignsCardState extends State<AdminProCampaignsCard> {
  List<AdminProCampaign>? _campaigns;
  bool _busy = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _run(() async {});
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await action();
      _campaigns = await widget.repository.campaigns();
    } catch (_) {
      _message = 'No se pudo completar la operación. Comprueba los datos y vuelve a intentarlo.';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _price(int cents) =>
      '${(cents / 100).toStringAsFixed(2).replaceAll('.', ',')} €';

  Future<void> _create() async {
    final draft = await showDialog<_CampaignDraft>(
      context: context,
      builder: (context) => const _CampaignForm(),
    );
    if (!mounted || draft == null) return;
    await _run(() async {
      await widget.repository.createCampaign(
        name: draft.name,
        code: draft.code,
        maxUses: draft.maxUses,
        endsAt: draft.endsAt,
        firstPriceCents: draft.firstPriceCents,
        renewalPriceCents: draft.renewalPriceCents,
        appleOffer: draft.appleOffer,
        googleOffer: draft.googleOffer,
      );
      _message = 'Campaña guardada como borrador.';
    });
  }

  Future<void> _toggle(AdminProCampaign campaign) async {
    final enable = !campaign.enabled;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(enable ? 'Activar campaña' : 'Desactivar campaña'),
        content: Text(
          enable
              ? 'Confirma que las ofertas de Apple y Google tienen el precio y la renovación configurados. Sin códigos nativos disponibles, iPhone no podrá reservar plazas.'
              : 'La promoción se ocultará en EntrenaOP y se detendrá su contratación. Las reservas se conservarán para una posible reactivación y las compras confirmadas conservarán su vigencia. Los códigos de Apple ya entregados se gestionan también en App Store Connect.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(enable ? 'Activar' : 'Detener'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await _run(() => widget.repository.setCampaignEnabled(campaign.id, enable));
  }

  Future<void> _issue(AdminProCampaign campaign) async {
    final count = await showDialog<int>(
      context: context,
      builder: (context) => _IssueCodesDialog(
        maximum: (campaign.maxUses - campaign.personalCodes).clamp(0, 500),
      ),
    );
    if (!mounted || count == null) return;
    List<String>? codes;
    await _run(() async {
      codes = await widget.repository.issueCampaignCodes(campaign.id, count);
    });
    if (!mounted || codes == null) return;
    final content = codes!.join('\n');
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${codes!.length} códigos personales'),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Cópialos ahora. Cada código admite un uso y resta una plaza del cupo general al canjearse.',
                ),
                const SizedBox(height: 12),
                SelectableText(content),
              ],
            ),
          ),
        ),
        actions: [
          OutlinedButton.icon(
            onPressed: () => Clipboard.setData(ClipboardData(text: content)),
            icon: const Icon(Icons.copy),
            label: const Text('Copiar todos'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Future<void> _import(AdminProCampaign campaign) async {
    final batch = await showDialog<_AppleBatch>(
      context: context,
      builder: (context) => _AppleCodesDialog(endsAt: campaign.endsAt),
    );
    if (!mounted || batch == null) return;
    await _run(() async {
      final added = await widget.repository.importCampaignAppleCodes(
        campaign.id,
        batch.codes,
        batch.expiresAt,
      );
      _message = '$added códigos de Apple importados.';
    });
  }

  Widget _item(AdminProCampaign campaign) {
    final expired = !campaign.endsAt.isAfter(DateTime.now());
    final remaining = campaign.maxUses - campaign.assigned;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  campaign.name,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Chip(
                  label: Text(
                    expired
                        ? 'Caducada'
                        : !campaign.enabled
                        ? 'Desactivada'
                        : remaining == 0
                        ? 'Agotada'
                        : 'Activa',
                  ),
                ),
              ],
            ),
            Text(
              '${_price(campaign.firstPriceCents)} el primer año · ${_price(campaign.renewalPriceCents)}/año después',
            ),
            Text(
              'Hasta ${MaterialLocalizations.of(context).formatCompactDate(campaign.endsAt.toLocal())}',
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: campaign.assigned / campaign.maxUses,
            ),
            const SizedBox(height: 8),
            Text(
              '$remaining de ${campaign.maxUses} plazas disponibles · ${campaign.assigned} reservadas · ${campaign.confirmed} compras confirmadas',
            ),
            if (campaign.sharedCode case final code?)
              Row(
                children: [
                  const Text('Código de campaña  '),
                  Expanded(child: SelectableText(code)),
                  IconButton(
                    tooltip: 'Copiar código de campaña',
                    onPressed: () =>
                        Clipboard.setData(ClipboardData(text: code)),
                    icon: const Icon(Icons.copy),
                  ),
                ],
              ),
            Text(
              'Códigos personales emitidos: ${campaign.personalCodes} · Stock Apple: ${campaign.appleAvailable}',
            ),
            Text(
              'Oferta Apple: ${campaign.appleOffer} · Google: ${campaign.googleOffer}',
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(
                  onPressed: _busy || expired ? null : () => _toggle(campaign),
                  child: Text(
                    campaign.enabled ? 'Detener campaña' : 'Activar campaña',
                  ),
                ),
                OutlinedButton(
                  onPressed:
                      _busy ||
                          expired ||
                          remaining == 0 ||
                          campaign.personalCodes >= campaign.maxUses
                      ? null
                      : () => _issue(campaign),
                  child: const Text('Generar códigos personales'),
                ),
                OutlinedButton(
                  onPressed: _busy || expired || remaining == 0
                      ? null
                      : () => _import(campaign),
                  child: const Text('Importar códigos Apple'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Card(
    child: ExpansionTile(
      title: const Text('Campañas promocionales de Pro'),
      subtitle: Text(
        '${_campaigns?.length ?? 0} campañas · cupo común para iPhone y Android',
      ),
      leading: const Icon(Icons.campaign_outlined),
      childrenPadding: const EdgeInsets.all(16),
      expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Promociones de primer año. Los precios se configuran también en cada tienda. Reservar un código ocupa una plaza; la compra se confirma aparte.',
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: _busy ? null : _create,
              icon: const Icon(Icons.add),
              label: const Text('Nueva campaña'),
            ),
            OutlinedButton.icon(
              onPressed: _busy ? null : () => _run(() async {}),
              icon: const Icon(Icons.refresh),
              label: const Text('Actualizar campañas'),
            ),
          ],
        ),
        if (_busy) const LinearProgressIndicator(),
        if (_message != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(_message!),
          ),
        if (_campaigns != null) ...[
          if (_campaigns!.isEmpty)
            const Padding(
              padding: EdgeInsets.all(12),
              child: Text('Todavía no hay campañas.'),
            ),
          for (final campaign in _campaigns!) _item(campaign),
        ],
      ],
    ),
  );
}

class _CampaignDraft {
  const _CampaignDraft(
    this.name,
    this.code,
    this.maxUses,
    this.firstPriceCents,
    this.renewalPriceCents,
    this.endsAt,
    this.appleOffer,
    this.googleOffer,
  );
  final String name, appleOffer, googleOffer;
  final String? code;
  final int maxUses, firstPriceCents, renewalPriceCents;
  final DateTime endsAt;
}

class _CampaignForm extends StatefulWidget {
  const _CampaignForm();
  @override
  State<_CampaignForm> createState() => _CampaignFormState();
}

class _CampaignFormState extends State<_CampaignForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _code = TextEditingController();
  final _limit = TextEditingController(text: '200');
  final _first = TextEditingController(text: '24,99');
  final _renewal = TextEditingController(text: '39,99');
  final _apple = TextEditingController();
  final _google = TextEditingController();
  DateTime _end = DateTime.now().add(const Duration(days: 30));

  @override
  void dispose() {
    for (final controller in [
      _name,
      _code,
      _limit,
      _first,
      _renewal,
      _apple,
      _google,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  int? _cents(String? value) {
    if (value == null ||
        !RegExp(r'^\d{1,5}([,.]\d{1,2})?$').hasMatch(value.trim())) {
      return null;
    }
    return (double.parse(value.trim().replaceAll(',', '.')) * 100).round();
  }

  String? _required(String? text) =>
      (text ?? '').trim().isEmpty ? 'Campo obligatorio' : null;
  Future<void> _date() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _end,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 364)),
    );
    if (mounted && picked != null) {
      setState(
        () => _end = DateTime(picked.year, picked.month, picked.day, 23, 59),
      );
    }
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(
      context,
      _CampaignDraft(
        _name.text.trim(),
        _code.text.trim().isEmpty ? null : _code.text.trim().toUpperCase(),
        int.parse(_limit.text),
        _cents(_first.text)!,
        _cents(_renewal.text)!,
        _end,
        _apple.text.trim(),
        _google.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Nueva campaña anual de Pro'),
    content: SizedBox(
      width: 480,
      child: SingleChildScrollView(
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _name,
                maxLength: 100,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: _required,
              ),
              TextFormField(
                controller: _code,
                textCapitalization: TextCapitalization.characters,
                maxLength: 64,
                decoration: const InputDecoration(
                  labelText: 'Código de campaña (opcional)',
                  helperText: 'Vacío para emitir solo códigos personales',
                ),
                validator: (value) =>
                    value!.trim().isEmpty ||
                        RegExp(r'^[A-Z0-9][A-Z0-9-]{2,63}$')
                            .hasMatch(value.trim().toUpperCase())
                    ? null
                    : 'Usa letras, números y guiones',
              ),
              TextFormField(
                controller: _limit,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Plazas totales'),
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  final n = int.tryParse(value ?? '');
                  return n != null && n >= 1 && n <= 100000
                      ? null
                      : 'Entre 1 y 100.000';
                },
              ),
              TextFormField(
                controller: _first,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Precio primer año (€)',
                ),
                validator: (value) => (_cents(value) ?? 0) > 0
                    ? null
                    : 'Introduce un precio válido',
              ),
              TextFormField(
                controller: _renewal,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Precio anual tras la oferta (€)',
                ),
                validator: (value) =>
                    (_cents(value) ?? 0) > (_cents(_first.text) ?? 0)
                    ? null
                    : 'Debe superar el precio promocional',
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _date,
                icon: const Icon(Icons.event),
                label: Text(
                  'Hasta ${MaterialLocalizations.of(context).formatCompactDate(_end)}',
                ),
              ),
              TextFormField(
                controller: _apple,
                maxLength: 100,
                decoration: const InputDecoration(
                  labelText: 'Referencia de oferta Apple',
                ),
                validator: _required,
              ),
              TextFormField(
                controller: _google,
                maxLength: 63,
                decoration: const InputDecoration(
                  labelText: 'ID de oferta Google Play',
                ),
                validator: (value) =>
                    RegExp(r'^[a-z0-9][a-z0-9-]{0,62}$').hasMatch(value!.trim())
                    ? null
                    : 'Identificador de la oferta anual',
              ),
              const Text(
                'Configura previamente una oferta de precio equivalente en cada tienda. Los códigos de Apple se importan después.',
              ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(onPressed: _save, child: const Text('Guardar borrador')),
    ],
  );
}

class _IssueCodesDialog extends StatefulWidget {
  const _IssueCodesDialog({required this.maximum});
  final int maximum;
  @override
  State<_IssueCodesDialog> createState() => _IssueCodesDialogState();
}

class _IssueCodesDialogState extends State<_IssueCodesDialog> {
  int? _count = 1;
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Generar códigos personales'),
    content: TextFormField(
      initialValue: '1',
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: 'Cantidad (máximo ${widget.maximum})',
      ),
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onChanged: (value) => setState(() => _count = int.tryParse(value)),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed: _count != null && _count! > 0 && _count! <= widget.maximum
            ? () => Navigator.pop(context, _count)
            : null,
        child: const Text('Generar'),
      ),
    ],
  );
}

class _AppleBatch {
  const _AppleBatch(this.codes, this.expiresAt);
  final List<String> codes;
  final DateTime expiresAt;
}

class _AppleCodesDialog extends StatefulWidget {
  const _AppleCodesDialog({required this.endsAt});
  final DateTime endsAt;
  @override
  State<_AppleCodesDialog> createState() => _AppleCodesDialogState();
}

class _AppleCodesDialogState extends State<_AppleCodesDialog> {
  late DateTime _expiry = widget.endsAt.toLocal();
  List<String> _codes = [];
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Importar códigos Apple de prueba'),
    content: SizedBox(
      width: 440,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Pega los códigos de un solo uso de la oferta configurada en App Store Connect. Se entregará uno por plaza de iPhone.',
          ),
          TextField(
            maxLines: 5,
            decoration: const InputDecoration(
              labelText: 'Códigos (uno por línea)',
            ),
            onChanged: (value) => setState(
              () => _codes = value
                  .split(RegExp(r'[\s,;]+'))
                  .where((item) => item.isNotEmpty)
                  .toSet()
                  .toList(),
            ),
          ),
          OutlinedButton.icon(
            icon: const Icon(Icons.event),
            label: Text(
              'Caducidad ${MaterialLocalizations.of(context).formatCompactDate(_expiry)}',
            ),
            onPressed: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: _expiry,
                firstDate: DateTime.now(),
                lastDate: widget.endsAt.toLocal(),
              );
              if (mounted && date != null) {
                setState(() {
                  final selected = DateTime(
                    date.year,
                    date.month,
                    date.day,
                    23,
                    59,
                  );
                  _expiry = selected.isAfter(widget.endsAt)
                      ? widget.endsAt.toLocal()
                      : selected;
                });
              }
            },
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancelar'),
      ),
      FilledButton(
        onPressed:
            _codes.isNotEmpty &&
                _codes.length <= 500 &&
                _codes.every(
                  (code) => RegExp(r'^[A-Za-z0-9]{6,80}$').hasMatch(code),
                ) &&
                _expiry.isAfter(DateTime.now())
            ? () => Navigator.pop(context, _AppleBatch(_codes, _expiry))
            : null,
        child: const Text('Importar'),
      ),
    ],
  );
}
