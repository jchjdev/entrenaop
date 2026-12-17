import 'package:entrena_ui/entrena_ui.dart';
import 'package:flutter/material.dart';

import 'domain.dart';
import 'presentation.dart';

class DirectoryModerationPage extends StatefulWidget {
  const DirectoryModerationPage({
    super.key,
    required this.repository,
    required this.loadPhoto,
  });
  final DirectoryRepository repository;
  final DirectoryPhotoLoader loadPhoto;
  @override
  State<DirectoryModerationPage> createState() =>
      _DirectoryModerationPageState();
}

class _DirectoryModerationPageState extends State<DirectoryModerationPage> {
  List<DirectoryReport> _items = [];
  bool _busy = false;
  String? _error, _after;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool more = false}) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final items = await widget.repository.reports(
        after: more ? _after : null,
      );
      if (mounted) {
        setState(() {
          _items = [if (more) ..._items, ...items];
          _after = items.length == 50 ? items.last.id : null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = directoryError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resolve(DirectoryReport r, bool suspend) async {
    final reason = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          suspend
              ? 'Suspender ficha'
              : r.suspended
              ? 'Restablecer ficha'
              : 'Descartar denuncia',
        ),
        content: TextField(
          controller: reason,
          maxLength: 1000,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Motivo de la decisión (mínimo 5 caracteres)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );
    final text = reason.text.trim();
    reason.dispose();
    if (confirmed != true || !mounted) return;
    if (text.length < 5) {
      setState(
        () => _error = 'Explica el motivo con al menos cinco caracteres.',
      );
      return;
    }
    setState(() => _busy = true);
    try {
      await widget.repository.moderate(r.id, suspend: suspend, reason: text);
      if (mounted) await _load();
    } catch (e) {
      if (mounted) setState(() => _error = directoryError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1160),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            ProfessionalSectionHeader(
              title: 'Denuncias del directorio',
              subtitle: 'Las denuncias no ocultan perfiles automáticamente. Restablecer una ficha no concede derechos de publicación ni cambia su plan.',
              alignActionsEnd: true,
              actions: [
                OutlinedButton.icon(
                  onPressed: _busy ? null : _load,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Actualizar'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (_busy) const LinearProgressIndicator(),
            if (_error != null) Text(_error!),
            if (!_busy && _error == null && _items.isEmpty)
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    spacing: 12,
                    children: [
                      Icon(
                        Icons.flag_outlined,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      Expanded(
                        child: Text(
                          'No hay denuncias.',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            for (final r in _items)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 10,
                    children: [
                      Row(
                        spacing: 12,
                        children: [
                          DirectoryPhoto(
                            path: r.profile.photoPath,
                            load: widget.loadPhoto,
                            size: 48,
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.profile.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium,
                                ),
                                Text(
                                  r.suspended
                                      ? 'Ficha suspendida'
                                      : 'Sin suspensión de moderación',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Text(r.profile.description),
                      Text('Motivo: ${r.reason} · Estado: ${r.status}'),
                      Text(r.details),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton(
                            onPressed: _busy ? null : () => _resolve(r, true),
                            child: Text(
                              r.suspended
                                  ? 'Mantener suspensión'
                                  : 'Suspender ficha',
                            ),
                          ),
                          OutlinedButton(
                            onPressed: _busy ? null : () => _resolve(r, false),
                            child: Text(
                              r.suspended
                                  ? 'Restablecer ficha'
                                  : 'Descartar denuncia',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            if (_after != null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: _busy ? null : () => _load(more: true),
                  child: const Text('Ver más denuncias'),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
