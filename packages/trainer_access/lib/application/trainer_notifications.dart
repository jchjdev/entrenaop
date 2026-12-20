class CoachPushPreferences {
  const CoachPushPreferences({
    this.revision = 0,
    this.enabled = false,
    this.messages = true,
    this.videos = true,
    this.available = false,
  });
  factory CoachPushPreferences.fromJson(Map row) => CoachPushPreferences(
    revision: (row['revision'] as num).toInt(),
    enabled: row['enabled'] == true,
    messages: row['messages'] == true,
    videos: row['videos'] == true,
    available: row['available'] == true,
  );
  final int revision;
  final bool enabled, messages, videos, available;
  CoachPushPreferences copyWith({
    bool? enabled,
    bool? messages,
    bool? videos,
  }) => CoachPushPreferences(
    revision: revision,
    available: available,
    enabled: enabled ?? this.enabled,
    messages: messages ?? this.messages,
    videos: videos ?? this.videos,
  );
}

abstract class CoachNotificationRepository {
  Future<CoachPushPreferences> preferences();
  Future<CoachPushPreferences> save(CoachPushPreferences value);
  Future<void> videoRead(String assetId);
}

/// Puerto compartido entre el portal y el modo profesional del móvil.
