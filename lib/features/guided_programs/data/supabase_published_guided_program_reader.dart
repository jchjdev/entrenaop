import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:workout_core/guided_program.dart';
import 'package:workout_core/guided_program_codec.dart';

import '../domain/guided_program_repository.dart';

class SupabasePublishedGuidedProgramReader implements GuidedProgramReader {
  const SupabasePublishedGuidedProgramReader(this._client);

  final SupabaseClient _client;

  @override
  Future<List<GuidedProgramCategory>> categories() async {
    final rows = await _client.rpc('get_published_guided_program_categories');
    return (rows as List)
        .cast<Map<String, dynamic>>()
        .map(guidedCategoryFromJson)
        .toList();
  }

  @override
  Future<GuidedCatalogPage> catalog({
    String query = '',
    GuidedProgramMode? mode,
    int page = 0,
    int pageSize = 2,
    bool followed = false,
    String? categoryId,
  }) async {
    if (followed) return const GuidedCatalogPage([], hasMore: false);
    final rows = await _read({
      'p_query': query,
      'p_mode': mode?.name,
      'p_offset': page * pageSize,
      'p_limit': pageSize + 1,
      'p_category_id': categoryId,
    });
    return GuidedCatalogPage(
      rows.take(pageSize).map(_fromRow).toList(),
      hasMore: rows.length > pageSize,
    );
  }

  @override
  Future<GuidedProgramDetail> detail(String id) async {
    final rows = await _read({'p_id': id});
    if (rows.isEmpty) throw StateError('Programa no disponible.');
    return GuidedProgramDetail(_fromRow(rows.single));
  }

  Future<List<Map<String, dynamic>>> _read(Map<String, dynamic> params) async {
    final rows = await _client.rpc(
      'get_published_guided_programs',
      params: params,
    );
    return (rows as List).cast<Map<String, dynamic>>();
  }

  GuidedProgram _fromRow(Map<String, dynamic> row) => guidedProgramFromJson(
    row,
    resolveCoverUrl: _client.storage.from('program-covers-public').getPublicUrl,
  );
}
