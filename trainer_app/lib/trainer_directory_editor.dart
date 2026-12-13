import 'dart:typed_data';

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/material.dart';
import 'package:entrena_ui/entrena_ui.dart';
import 'package:trainer_access/directory/domain.dart';
import 'package:trainer_access/directory/locations.dart';
import 'package:trainer_access/directory/presentation.dart';
import 'package:trainer_access/directory/policy.dart';
import 'package:trainer_access/directory/policy_presentation.dart';
import 'package:trainer_access/directory/specialty_picker.dart';
import 'package:uuid/uuid.dart';
import 'package:workout_editor_ui/program_cover_image_draft.dart';

import 'trainer_specialty_suggestions.dart';

class TrainerDirectoryEditor extends StatefulWidget {
  const TrainerDirectoryEditor({
    super.key,
    required this.repository,
    required this.photo,
    required this.uploadPhoto,
    required this.discardPhoto,
    required this.cleanupPhotoDrafts,
    this.suggestions,
  });
  final DirectoryRepository repository;
  final DirectorySpecialtySuggestions? suggestions;
  final DirectoryPhotoLoader photo;
  final Future<String> Function(Uint8List, String) uploadPhoto;
  final Future<void> Function(String) discardPhoto;
  final Future<void> Function() cleanupPhotoDrafts;
  @override
  State<TrainerDirectoryEditor> createState() => _TrainerDirectoryEditorState();
}

class _TrainerDirectoryEditorState extends State<TrainerDirectoryEditor> {
  final _fields = List.generate(8, (_) => TextEditingController());
  List<DirectorySpecialty> _catalog = [];
  Set<String> _specialtyIds = {};
  bool _openingSpecialties = false;
  DirectoryOwnerProfile? _state;
  DirectoryMode _mode = DirectoryMode.online;
  DirectoryVisibility _visibility = DirectoryVisibility.app;
  String? _photo, _savedPhoto, _error;
  String _provinceCode = '', _island = '';
  bool _accepting = true,
      _appContact = false,
      _published = false,
      _consent = false,
      _busy = false,
      _dirty = false;
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in _fields) {
      c.dispose();
    }
    super.dispose();
  }

  void _accept(DirectoryOwnerProfile state) {
    _state = state;
    _error = null;
    final p = state.profile;
    final values = [
      p?.name ?? '',
      p?.description ?? '',
      p?.services.join(', ') ?? '',
      p?.city ?? '',
      p?.email ?? '',
      p?.website ?? '',
      p?.whatsapp ?? '',
      p?.price ?? '',
    ];
    for (var i = 0; i < values.length; i++) {
      _fields[i].text = values[i];
    }
    _specialtyIds = p?.specialtyIds?.toSet() ?? {};
    _mode = p?.mode ?? DirectoryMode.online;
    _provinceCode = p?.provinceCode ?? '';
    _island = p?.island ?? '';
    _visibility = p?.visibility ?? DirectoryVisibility.app;
    _photo = p?.photoPath;
    _savedPhoto = _photo;
    _accepting = p?.accepting ?? true;
    _appContact = p?.appContactEnabled ?? false;
    _published = state.published;
    _consent = state.consent && p?.visibility == _visibility;
    _dirty = false;
  }

  void _showError(String message) {
    if (!mounted) return;
    setState(() => _error = message);
    // El aviso debe verse también al guardar desde el final del formulario.
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 8)),
      );
  }

  Future<void> _load() async {
    setState(() => _busy = true);
    try {
      final (value, catalog) = await (
        widget.repository.own(),
        widget.repository.specialtyCatalog(),
      ).wait;
      if (mounted) {
        setState(() {
          _catalog = catalog;
          _accept(value);
        });
      }
    } catch (e) {
      _showError(directoryError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickSpecialties() async {
    if (_openingSpecialties) return;
    _openingSpecialties = true;
    try {
      final catalog = await widget.repository.specialtyCatalog();
      if (!mounted || _busy) return;
      final selected = await pickDirectorySpecialties(
        context,
        catalog: catalog,
        selected: _specialtyIds,
        maxSelections: maxDirectorySpecialties,
      );
      if (selected == null || !mounted) return;
      setState(() {
        _catalog = catalog;
        if (!setEquals(selected, _specialtyIds)) _dirty = true;
        _specialtyIds = selected;
      });
    } catch (e) {
      _showError(directoryError(e));
    } finally {
      _openingSpecialties = false;
    }
  }

  Future<void> _pick() async {
    setState(() => _busy = true);
    String? uploaded;
    try {
      final image = await pickProgramCoverImage();
      if (image == null) return;
      uploaded = await widget.uploadPhoto(image.card, const Uuid().v4());
      if (!mounted) {
        await widget.discardPhoto(uploaded);
        return;
      }
      final previous = _photo;
      setState(() {
        _photo = uploaded;
        _dirty = true;
        _error = null;
      });
      if (previous != null && previous != _savedPhoto) {
        try {
          await widget.discardPhoto(previous);
        } catch (_) {
          /* El cupo de servidor limita los archivos pendientes. */
        }
      }
    } catch (e) {
      _showError(directoryError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cleanup() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Limpiar fotos no guardadas'),
        content: const Text(
          'Se eliminarán las fotos subidas que no formen parte de tu ficha guardada, incluida una selección pendiente. La foto guardada se conserva.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Limpiar'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await widget.cleanupPhotoDrafts();
      if (mounted) {
        setState(() {
          _photo = _savedPhoto;
          _error = null;
        });
      }
    } catch (e) {
      _showError(directoryError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  DirectoryProfile _draft() => DirectoryProfile(
    id: _state?.profile?.id ?? '',
    name: _fields[0].text.trim(),
    description: _fields[1].text.trim(),
    specialties: [
      for (final item in _catalog)
        if (_specialtyIds.contains(item.id)) item.name,
    ],
    specialtyIds: _specialtyIds.toList(),
    services: _fields[2].text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList(),
    city: _fields[3].text.trim(),
    provinceCode: _provinceCode,
    island: _island,
    email: _fields[4].text.trim(),
    website: _fields[5].text.trim(),
    whatsapp: _fields[6].text.trim(),
    price: _fields[7].text.trim(),
    mode: _mode,
    visibility: _visibility,
    photoPath: _photo,
    accepting: _accepting,
    appContactEnabled: _appContact,
  );
  Future<void> _save() async {
    if (_busy || _state == null) return;
    if (_published &&
        _visibility == DirectoryVisibility.web &&
        !_state!.webAllowed) {
      _showError('La web pública requiere un plan de Trainer con directorio.');
      return;
    }
    if (_published &&
        _visibility == DirectoryVisibility.appGuest &&
        !_state!.appGuestAllowed) {
      _showError('Tu acceso actual solo permite mostrar la ficha con cuenta.');
      return;
    }
    final profile = _draft();
    final error = profile.validate(publishing: _published, consent: _consent);
    if (error != null) {
      _showError(error);
      return;
    }
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() {
      _busy = true;
      _error = null;
    });
    final previous = _savedPhoto;
    try {
      final value = await widget.repository.save(
        profile,
        revision: _state!.revision,
        published: _published,
        consent: _consent,
      );
      if (!mounted) return;
      setState(() => _accept(value));
      if (previous != null && previous != _photo) {
        try {
          await widget.discardPhoto(previous);
        } catch (_) {
          /* El guardado confirmado prevalece sobre la limpieza. */
        }
      }
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(const SnackBar(content: Text('Ficha guardada.')));
      }
    } catch (e) {
      _showError(directoryError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => WorkflowDraftGuard(
    hasUnsavedChanges: () => _dirty,
    isBusy: () => _busy,
    child: Scaffold(
      appBar: AppBar(title: const Text('Mi ficha del directorio')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (_busy) const LinearProgressIndicator(),
              if (_error != null && _state == null) Text(_error!),
              if (_state == null)
                TextButton(
                  onPressed: _busy ? null : _load,
                  child: const Text('Reintentar'),
                ),
              if (_state case final state?) ...[
                if (state.pilotUntil case final until?
                    when !state.appGuestAllowed && !state.webAllowed)
                  Text(
                    'Piloto Dev habilitado hasta ${until.toLocal().day}/${until.toLocal().month}/${until.toLocal().year}. '
                    'Tu ficha puede aparecer en la app para personas con cuenta.',
                  ),
                if (!state.enabled)
                  const Text(
                    'La publicación del directorio está en preparación. Puedes guardar tu ficha como borrador.',
                  ),
                if (!state.eligible)
                  const Text(
                    'Para publicar tu ficha necesitas un plan con directorio incluido, el extra de Básico o un regalo de ADMIN que incluya la ficha en la app.',
                  ),
                if (state.blocked)
                  const Text(
                    'Ficha suspendida por moderación. Editarla no levanta la suspensión.',
                  ),
                const SizedBox(height: 12),
                DirectoryPhoto(
                  key: ValueKey(_photo),
                  path: _photo,
                  load: widget.photo,
                  size: 120,
                ),
                TextButton.icon(
                  onPressed: _busy ? null : _pick,
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: const Text('Elegir foto'),
                ),
                TextButton(
                  onPressed: _busy ? null : _cleanup,
                  child: const Text('Limpiar fotos no guardadas'),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : _pickSpecialties,
                    icon: const Icon(Icons.checklist),
                    label: Text(
                      _specialtyIds.isEmpty
                          ? 'Elegir especialidades'
                          : 'Editar especialidades (${_specialtyIds.length})',
                    ),
                  ),
                ),
                if (_specialtyIds.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final item in _catalog)
                        if (_specialtyIds.contains(item.id))
                          Chip(label: Text(item.name)),
                    ],
                  ),
                if (state.profile case final profile?
                    when profile.legacySpecialties.isNotEmpty)
                  Text(
                    'Especialidades anteriores para revisar: ${profile.legacySpecialties.join(', ')}.',
                  ),
                if (widget.suggestions case final suggestions?)
                  TrainerSpecialtySuggestions(repository: suggestions),
                for (final entry in [
                  (0, 'Nombre profesional', 80, 1),
                  (1, 'Presentación', 1200, 5),
                  (2, 'Servicios (separados por comas)', 480, 2),
                  (4, 'Correo profesional de contacto', 254, 1),
                  (5, 'Web HTTPS', 500, 1),
                  (6, 'WhatsApp con prefijo, solo números', 15, 1),
                  (7, 'Precio orientativo (opcional)', 120, 1),
                ])
                  Padding(
                    padding: const EdgeInsets.only(top: 16, bottom: 8),
                    child: TextField(
                      controller: _fields[entry.$1],
                      maxLength: entry.$3,
                      maxLines: entry.$4,
                      enabled: !_busy,
                      decoration: InputDecoration(labelText: entry.$2),
                      onChanged: (_) => setState(() => _dirty = true),
                    ),
                  ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  key: ValueKey('province-$_provinceCode'),
                  isExpanded: true,
                  itemHeight: null,
                  initialValue: _provinceCode,
                  decoration: const InputDecoration(labelText: 'Provincia'),
                  items: [
                    const DropdownMenuItem(
                      value: '',
                      child: Text('Sin indicar'),
                    ),
                    for (final province in directoryProvinces)
                      DropdownMenuItem(
                        value: province.code,
                        child: Text(province.name),
                      ),
                  ],
                  onChanged: _busy
                      ? null
                      : (value) => setState(() {
                          _provinceCode = value!;
                          _island = '';
                          _dirty = true;
                        }),
                ),
                if (directoryProvince(_provinceCode) case final province?
                    when province.islands.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    key: ValueKey('island-$_provinceCode-$_island'),
                    isExpanded: true,
                    itemHeight: null,
                    initialValue: _island,
                    decoration: const InputDecoration(
                      labelText: 'Isla (opcional)',
                    ),
                    items: [
                      const DropdownMenuItem(
                        value: '',
                        child: Text('Sin indicar'),
                      ),
                      for (final island in province.islands)
                        DropdownMenuItem(value: island, child: Text(island)),
                    ],
                    onChanged: _busy
                        ? null
                        : (value) => setState(() {
                            _island = value!;
                            _dirty = true;
                          }),
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: _fields[3],
                  maxLength: 80,
                  enabled: !_busy,
                  decoration: const InputDecoration(
                    labelText: 'Localidad (opcional)',
                    helperText: 'Si la dejas vacía, aparecerá tu provincia y la isla que indiques.',
                    helperMaxLines: 6,
                  ),
                  onChanged: (_) => setState(() => _dirty = true),
                ),
                const SizedBox(height: 24),
                DropdownButtonFormField<DirectoryMode>(
                  isExpanded: true,
                  itemHeight: null,
                  initialValue: _mode,
                  decoration: const InputDecoration(labelText: 'Modalidad'),
                  items: DirectoryMode.values
                      .map(
                        (v) => DropdownMenuItem(value: v, child: Text(v.name)),
                      )
                      .toList(),
                  onChanged: _busy
                      ? null
                      : (v) => setState(() {
                          _mode = v!;
                          _dirty = true;
                        }),
                ),
                const SizedBox(height: 24),
                DropdownButtonFormField<DirectoryVisibility>(
                  isExpanded: true,
                  itemHeight: null,
                  initialValue: _visibility,
                  decoration: const InputDecoration(
                    labelText: 'Dónde quieres aparecer',
                  ),
                  items: [
                    const DropdownMenuItem(
                      value: DirectoryVisibility.app,
                      child: Text('Solo dentro de la app'),
                    ),
                    if (state.appGuestAllowed ||
                        _visibility == DirectoryVisibility.appGuest)
                      DropdownMenuItem(
                        value: DirectoryVisibility.appGuest,
                        enabled: state.appGuestAllowed,
                        child: const Text('En la app, también sin cuenta'),
                      ),
                    if (state.webAllowed ||
                        _visibility == DirectoryVisibility.web)
                      DropdownMenuItem(
                        value: DirectoryVisibility.web,
                        enabled: state.webAllowed,
                        child: const Text('App y web pública'),
                      ),
                  ],
                  onChanged: _busy
                      ? null
                      : (v) => setState(() {
                          _visibility = v!;
                          _consent = false;
                          _dirty = true;
                        }),
                ),
                if (!state.webAllowed && state.eligible)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: Text(
                      'Tu habilitación incluye la ficha en la app. Para aparecer también en la web necesitas un plan de Trainer con directorio.',
                    ),
                  ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Admito nuevos alumnos'),
                  value: _accepting,
                  onChanged: _busy
                      ? null
                      : (v) => setState(() {
                          _accepting = v;
                          _dirty = true;
                        }),
                ),
                const DirectoryPrivacyButton(),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Recibir contactos por EntrenaOP'),
                  subtitle: const Text(
                    'Recibirás un primer mensaje y decidirás si aceptas hablar. No crea un vínculo de alumno.',
                  ),
                  value: _appContact,
                  onChanged: _busy
                      ? null
                      : (v) => setState(() {
                          _appContact = v;
                          _dirty = true;
                        }),
                ),
                const Text(
                  'La publicación está sujeta a las condiciones del directorio.',
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(directoryPublicationConsent(_visibility)),
                  value: _consent,
                  onChanged: _busy
                      ? null
                      : (v) => setState(() {
                          _consent = v!;
                          _dirty = true;
                        }),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Publicar ficha'),
                  subtitle: const Text(
                    'Publicación directa con posibilidad de denuncia y revisión posterior.',
                  ),
                  value: _published,
                  onChanged:
                      _busy ||
                          (!state.eligible || !state.enabled) && !_published
                      ? null
                      : (v) => setState(() {
                          _published = v;
                          _dirty = true;
                        }),
                ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                FilledButton(
                  onPressed: _busy ? null : _save,
                  child: const Text('Guardar ficha'),
                ),
                TextButton(
                  onPressed: _busy || _dirty ? null : _load,
                  child: const Text('Actualizar estado'),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
