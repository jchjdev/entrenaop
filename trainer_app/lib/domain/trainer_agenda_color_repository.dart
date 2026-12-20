abstract class TrainerAgendaColorRepository {
  Future<Map<String, String>> load();
  Future<void> save(String clientId, String? color);
}
