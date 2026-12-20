abstract interface class TrainerMediaCleanupRepository {
  Object get ownerKey;
  Future<Map<String, dynamic>> inspect();
  Future<Map<String, dynamic>> sweep(String operationId);
  Future<Map<String, dynamic>> deleteVideo(String operationId, String assetId);
  Future<Map<String, dynamic>> run();
}
