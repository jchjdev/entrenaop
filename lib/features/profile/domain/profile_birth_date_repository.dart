abstract class ProfileBirthDateRepository {
  Future<DateTime?> get();
  Future<void> save(DateTime birthDate);
}
