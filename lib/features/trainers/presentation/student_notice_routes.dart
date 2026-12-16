import '../domain/student_notice_repository.dart';

String studentNoticeInboxRoute([StudentNoticeKind? kind]) =>
    '/my-trainer?view=notices${kind == null ? '' : '&kind=${kind.name}'}';

String studentNoticeAgendaRoute(DateTime? date) =>
    date == null ? '/plan/week' : '/plan/week?date=${_day(date)}';

String? studentNoticeTargetRoute(StudentNoticeTarget target) {
  final id = Uri.encodeComponent(target.targetId);
  final date = target.scheduledDate;
  return switch (target.kind) {
    StudentNoticeTargetKind.conversation =>
      '/my-trainer/conversations/$id?view=notices&kind=message',
    StudentNoticeTargetKind.appointment => '/my-trainer/appointments/$id',
    StudentNoticeTargetKind.form => '/my-trainer/forms/$id',
    StudentNoticeTargetKind.assessment => '/my-trainer/assessments/$id',
    StudentNoticeTargetKind.technique => '/my-trainer/technique/$id',
    StudentNoticeTargetKind.workout => switch (target.programDeliveryId) {
      final program? => '/my-trainer/programs/${Uri.encodeComponent(program)}',
      null => date == null ? null : '/plan/week/session/$id?date=${_day(date)}',
    },
    StudentNoticeTargetKind.planning =>
      date == null ? null : studentNoticeAgendaRoute(date),
  };
}

String _day(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
