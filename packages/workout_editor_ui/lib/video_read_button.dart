import 'package:flutter/material.dart';

/// Acuse explícito, independiente de añadir una corrección al alumno.
class VideoReadButton extends StatefulWidget {
  const VideoReadButton({super.key, this.markRead, this.seen = false});
  final Future<void> Function()? markRead;
  final bool seen;
  @override
  State<VideoReadButton> createState() => _VideoReadButtonState();
}

class _VideoReadButtonState extends State<VideoReadButton> {
  bool _busy = false, _done = false;
  String? _error;
  Future<void> _read() async {
    final markRead = widget.markRead;
    if (markRead == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await markRead();
      if (mounted) setState(() => _done = true);
    } catch (_) {
      if (mounted) setState(() => _error = 'No se pudo confirmar. Reintenta.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (_done || widget.seen)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            spacing: 8,
            children: [
              Icon(
                Icons.check_circle_outline,
                size: 18,
                color: Theme.of(context).colorScheme.primary,
              ),
              Flexible(
                child: Text(
                  'Visto',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
            ],
          ),
        )
      else if (widget.markRead != null)
        TextButton.icon(
          onPressed: _busy ? null : _read,
          icon: const Icon(Icons.mark_email_read_outlined),
          label: const Text('Marcar vídeo como visto'),
        ),
      if (_error != null) Text(_error!),
    ],
  );
}
