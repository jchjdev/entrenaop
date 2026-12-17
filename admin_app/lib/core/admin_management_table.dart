import 'package:flutter/material.dart';

/// Listados de gestión de escritorio con columnas y una sola acción por fila.
class AdminManagementTable extends StatelessWidget {
  const AdminManagementTable({
    super.key,
    required this.columns,
    required this.rows,
  });

  final List<(String, int)> columns;
  final List<({List<Widget> cells, VoidCallback? onTap})> rows;

  Widget _line(List<Widget> cells, {required bool header}) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: Row(
      spacing: 16,
      children: [
        for (final (index, cell) in cells.indexed)
          Expanded(flex: columns[index].$2, child: cell),
        SizedBox(
          width: 20,
          child: header ? null : const Icon(Icons.chevron_right, size: 20),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ColoredBox(
            color: theme.colorScheme.surfaceContainerHigh,
            child: _line([
              for (final (title, _) in columns)
                Semantics(
                  header: true,
                  child: Text(title, style: theme.textTheme.labelLarge),
                ),
            ], header: true),
          ),
          for (final row in rows) ...[
            const Divider(height: 1),
            InkWell(
              onTap: row.onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: _line(row.cells, header: false),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
