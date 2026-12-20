abstract class AdminOperationsRepository {
  Future<List<Map<String, dynamic>>> history({String? kind, int? beforeId});
  Future<Map<String, dynamic>?> event(int id);
  Future<String> restore(int id, String requestId, {required bool useBefore});
  Future<List<Map<String, dynamic>>> quality();
  Future<Map<String, dynamic>> status();
  Future<Map<String, dynamic>> diagnostics();
  Future<Map<String, dynamic>> support(String userId);
  Future<Map<String, dynamic>?> deployment();
}
