enum StudentNoticeKind {
  message,
  form,
  assessment,
  techniqueFeedback,
  assignment,
  appointment,
}

enum StudentNoticeTargetKind {
  conversation,
  form,
  assessment,
  technique,
  workout,
  planning,
  appointment,
}

class StudentNotice {
  const StudentNotice({
    required this.id,
    required this.kind,
    required this.title,
    required this.createdAt,
    this.readAt,
    this.groupGeneration,
    this.eventCount = 1,
    this.newCount = 1,
    this.trainerName,
  });
  final String id, title;
  final StudentNoticeKind kind;
  final DateTime createdAt;
  final DateTime? readAt;
  final int? groupGeneration;
  final int eventCount, newCount;
  final String? trainerName;
}

class StudentNoticeTarget {
  const StudentNoticeTarget({
    required this.kind,
    required this.targetId,
    this.scheduledDate,
    this.programDeliveryId,
  });
  final StudentNoticeTargetKind kind;
  final String targetId;
  final DateTime? scheduledDate;
  final String? programDeliveryId;
}

class StudentConversationLink {
  const StudentConversationLink(this.relationId, this.trainerName);
  final String relationId, trainerName;
}

class StudentNoticeResources {
  const StudentNoticeResources({
    this.hasForms = false,
    this.hasAssessments = false,
    this.hasConversations = false,
    this.hasTechnique = false,
    this.hasAssignedWorkouts = false,
    this.hasAssignedPrograms = false,
    this.hasAppointments = false,
    this.conversationRelationId,
    this.conversations = const [],
    this.unreadMessagesByConversation = const {},
  });
  final bool hasForms, hasAssessments, hasConversations, hasTechnique;
  final bool hasAssignedWorkouts;
  final bool hasAssignedPrograms;
  final bool hasAppointments;
  final String? conversationRelationId;
  final List<StudentConversationLink> conversations;
  final Map<String, int> unreadMessagesByConversation;

  bool get hasContent =>
      hasForms ||
      hasAssessments ||
      hasConversations ||
      hasTechnique ||
      hasAssignedWorkouts ||
      hasAssignedPrograms ||
      hasAppointments;
}

class StudentNoticeSnapshot {
  const StudentNoticeSnapshot({
    required this.items,
    required this.hasMore,
    required this.unreadCount,
    required this.resources,
    this.unreadByKind = const {},
  });
  final List<StudentNotice> items;
  final bool hasMore;
  // El total procede del servidor; nunca se infiere de una página del feed.
  final int unreadCount;
  final Map<StudentNoticeKind, int> unreadByKind;
  final StudentNoticeResources resources;
}

class TechniqueTarget {
  const TechniqueTarget({
    required this.executionId,
    required this.sessionName,
    required this.startedAt,
  });
  final String executionId, sessionName;
  final DateTime startedAt;
}

class TechniqueTargetPage {
  const TechniqueTargetPage({required this.items, required this.hasMore});
  final List<TechniqueTarget> items;
  final bool hasMore;
}

/// Lecturas propias del alumno y confirmación explícita de avisos.
/// Resolver comprueba de nuevo el destino; consultar o abrir no lo marca leído.
abstract class StudentNoticeRepository {
  Future<StudentNoticeSnapshot> snapshot({
    StudentNotice? before,
    StudentNoticeKind? kind,
    bool unreadOnly = false,
  });
  Future<void> ack(String noticeId, {int? generation});
  Future<StudentNoticeTarget?> resolve(String noticeId, {int? generation});
  Future<TechniqueTargetPage> listTechnique({TechniqueTarget? before});
}
