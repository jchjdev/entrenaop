class TrainerTotpSetup {
  const TrainerTotpSetup(this.id, this.qr, this.secret);
  final String id, qr, secret;
}

abstract class TrainerSecurity {
  Future<bool> assured();
  Future<List<String>> factors();
  Future<TrainerTotpSetup> enroll();
  Future<void> verify(String factor, String code);
}
