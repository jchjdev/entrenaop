import 'guided_program.dart';

abstract interface class GuidedProgramCompositionRepository {
  Future<List<GuidedWarmup>> warmups();
  Future<List<GuidedProgramCategory>> categories();
  Future<String> save(GuidedProgram program, {String? id});
}
