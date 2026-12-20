import 'package:entrenaop/features/physical_assessment/application/fas_history_references.dart';
import 'package:entrenaop/features/physical_assessment/domain/repositories/builtin_assessment_reference_repository.dart';
import 'package:entrenaop/features/physical_assessment/domain/repositories/fas_periodic_assessment_repository.dart';
import 'package:entrenaop/features/physical_assessment/domain/catalogs/fas_periodic_2027_reference.dart';
import 'package:entrenaop/features/physical_assessment/domain/services/fas_periodic_score_calculator.dart';
import 'package:entrenaop/features/physical_assessment/domain/entities/physical_assessment.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class FasPeriodicHistoryPage extends StatefulWidget {
  const FasPeriodicHistoryPage({
    super.key,
    required this.loadLegacyReference,
    required this.repository,
    this.reference,
    this.references,
  });

  final FasPeriodicAssessmentRepository repository;
  final FasPeriodic2027Reference? reference;
  final Future<FasPeriodic2027Reference> Function() loadLegacyReference;
  final BuiltinAssessmentReferenceRepository? references;

  @override
  State<FasPeriodicHistoryPage> createState() => _FasPeriodicHistoryPageState();
}

class _FasPeriodicHistoryPageState extends State<FasPeriodicHistoryPage> {
  late Future<_HistoryData> _data;
  _HistoryData? _cached;
  bool _deleting = false;

  @override
  void initState() {
    super.initState();
    _data = _load();
  }

  Future<_HistoryData> _load() async {
    final entries = await widget.repository.history();
    return _HistoryData(
      entries: entries,
      references: await loadFasHistoryReferences(
        loadLegacyReference: widget.loadLegacyReference,
        versions: entries
            .where((e) => !e.marks.every((m) => m.points != null))
            .map((e) => e.scoringVersion),
        repository: widget.references,
        explicitReference: widget.reference,
      ),
    );
  }

  Future<void> _refresh() async {
    final future = _load();
    setState(() {
      _data = future;
    });
    try {
      await future;
    } catch (_) {
      // La consulta anterior queda visible y el error ofrece reintento.
    }
  }

  Future<void> _delete(FasPeriodicAssessmentEntry entry) async {
    if (_deleting || entry.goalId != null) return;
    final date = DateFormat('dd-MM-yyyy').format(entry.completedAt);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('¿Eliminar el test del $date?'),
        content: const Text('Se borrará del historial de forma definitiva.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true || _deleting) return;

    setState(() => _deleting = true);
    try {
      final deleted = await widget.repository.deleteIndependent(entry.id);
      if (!mounted) return;
      if (_cached case final data? when deleted) {
        _cached = _HistoryData(
          entries: data.entries.where((item) => item.id != entry.id).toList(),
          references: data.references,
        );
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            deleted ? 'Test eliminado.' : 'Este test ya no se puede eliminar.',
          ),
        ),
      );
      await _refresh();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo confirmar el borrado.')),
      );
      await _refresh();
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      title: const Text('Historial TGCF'),
    ),
    body: FutureBuilder<_HistoryData>(
      future: _data,
      builder: (context, snapshot) {
        final loading = snapshot.connectionState != ConnectionState.done;
        final fresh = loading ? null : snapshot.data;
        if (fresh != null) _cached = fresh;
        final data = _cached;
        if (loading && data == null) {
          return const Center(child: CircularProgressIndicator());
        }
        if (data == null) {
          return Center(
            child: FilledButton.icon(
              onPressed: _refresh,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          );
        }
        if (data.entries.isEmpty && !snapshot.hasError) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Todavía no has guardado ningún test. Tus simulaciones no aparecen aquí.',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              if (loading) const LinearProgressIndicator(),
              if (snapshot.hasError)
                TextButton.icon(
                  onPressed: _refresh,
                  icon: const Icon(Icons.refresh),
                  label: const Text(
                    'No se pudieron actualizar los tests. Reintentar.',
                  ),
                ),
              for (final entry in data.entries) ...[
                FasAssessmentHistoryCard(
                  key: ValueKey(entry.id),
                  entry: entry,
                  reference: data.references[entry.scoringVersion],
                  deleteAction: entry.goalId == null
                      ? TextButton.icon(
                          onPressed: _deleting ? null : () => _delete(entry),
                          style: TextButton.styleFrom(
                            foregroundColor: Theme.of(context)
                                .colorScheme
                                .error,
                          ),
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Eliminar test'),
                        )
                      : null,
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        );
      },
    ),
  );
}

class FasAssessmentHistoryCard extends StatelessWidget {
  const FasAssessmentHistoryCard({
    required this.entry,
    required this.reference,
    this.deleteAction,
    super.key,
  });

  final FasPeriodicAssessmentEntry entry;
  final FasPeriodic2027Reference? reference;
  final Widget? deleteAction;

  @override
  Widget build(BuildContext context) {
    final storedPoints =
        entry.marks.isNotEmpty && entry.marks.every((m) => m.points != null);
    if (!storedPoints &&
        (entry.scoringPolicy != null ||
            entry.scoringVersion != reference?.scoringVersion)) {
      return Card(
        child: ExpansionTile(
          key: PageStorageKey('fas-assessment-${entry.id}'),
          leading: const Icon(Icons.update_outlined),
          title: Text(DateFormat('dd-MM-yyyy').format(entry.completedAt)),
          subtitle: const Text(
            'No se han podido consultar los puntos de esta versión. Las marcas guardadas se conservan.',
          ),
          children: [
            for (final mark in entry.marks)
              ListTile(
                title: Text(mark.testName),
                subtitle: Text(_formatStoredMark(mark)),
              ),
            ?deleteAction,
          ],
        ),
      );
    }
    final category = AssessmentCategory.values.byName(entry.category);
    final scores = <String, int>{
      for (final mark in entry.marks)
        mark.testId: storedPoints
            ? mark.points!
            : reference!
                  .scoreFor(
                    testId: mark.testId,
                    category: category,
                    age: entry.age,
                    mark: mark.value,
                    policy: FasPeriodicScoringPolicy.bestThresholdV1,
                  )!
                  .points!,
    };
    final total = scores.values.fold<int>(0, (sum, result) => sum + result);
    return Card(
      child: ExpansionTile(
        key: PageStorageKey('fas-assessment-${entry.id}'),
        title: Text(
          '$total puntos',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
        ),
        subtitle: Text(
          '${DateFormat('dd-MM-yyyy').format(entry.completedAt)} · ${entry.age} años · ${entry.category == 'men' ? 'H' : 'M'}',
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        children: [
          for (final mark in entry.marks)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(mark.testName),
              subtitle: Text(_formatStoredMark(mark)),
              trailing: Text(
                '${scores[mark.testId]} puntos',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ?deleteAction,
        ],
      ),
    );
  }
}

String _formatStoredMark(FasPeriodicAssessmentMark mark) => switch (mark.unit) {
  'repetitions' => '${mark.value} repeticiones',
  'milliseconds' when mark.testId == 'agility_speed_circuit' =>
    '${(mark.value / 1000).toStringAsFixed(2).replaceAll('.', ',')} s',
  'milliseconds' =>
    '${mark.value ~/ 60000}:${((mark.value ~/ 1000) % 60).toString().padLeft(2, '0')}',
  _ => '${mark.value}',
};

class _HistoryData {
  const _HistoryData({required this.entries, required this.references});

  final List<FasPeriodicAssessmentEntry> entries;
  final Map<String, FasPeriodic2027Reference> references;
}
