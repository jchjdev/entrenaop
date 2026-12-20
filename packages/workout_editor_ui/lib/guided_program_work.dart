import 'editor_work_checkpoint.dart';

import 'package:workout_core/guided_program_work.dart';
export 'package:workout_core/guided_program_work.dart';

/// Conserva el contrato de programas sobre el checkpoint canónico compartido.
class GuidedWorkController extends EditorWorkCheckpoint<GuidedWork> {
  GuidedWorkController(
    this.repository,
    GuidedWork work,
    Map<String, dynamic> state,
  ) : super(
        work: work,
        state: state,
        save: repository.save,
        isNew: (work) => work.revision == 0,
        isConflict: (error) => error is GuidedWorkConflict,
        conflictError: GuidedWorkConflict.new,
      );
  final GuidedWorkRepository repository;
}
