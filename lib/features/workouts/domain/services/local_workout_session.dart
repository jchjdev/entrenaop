typedef WorkoutSessionOptions = ({
  Set<int> manualBlocks,
  Map<String, int> rests,
});

/// Punto de entrada local y preferencias por sesión y cuenta.
abstract interface class LocalWorkoutSession {
  String? latest(String owner);
  WorkoutSessionOptions? options(String executionId);
  Future<void> prepare(String executionId, WorkoutSessionOptions options);
  void retrySync();
  Stream<void> get onSynced;
}
