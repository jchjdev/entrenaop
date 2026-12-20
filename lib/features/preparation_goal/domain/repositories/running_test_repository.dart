import '../entities/running_test_result.dart';

abstract class RunningTestRepository {
  Future<List<RunningTestResult>> history(String goalId);
  Future<void> save(String goalId, RunningTestResult result);
}
