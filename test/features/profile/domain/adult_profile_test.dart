import 'package:entrenaop/features/profile/domain/age_on_date.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'el perfil admite los 18 años cumplidos, sin anticipar el cumpleaños',
    () {
      final today = DateTime(2026, 12, 30);
      expect(validProfileBirthDate(DateTime(2008, 12, 31), today), isFalse);
      expect(validProfileBirthDate(DateTime(2008, 12, 30), today), isTrue);
      expect(validProfileBirthDate(DateTime(1905, 12, 30), today), isFalse);
      expect(latestAdultBirthDate(today), DateTime(2008, 12, 30));
    },
  );
  test('el selector respeta el límite en años bisiestos', () {
    expect(latestAdultBirthDate(DateTime(2028, 2, 29)), DateTime(2010, 2, 28));
    expect(
      validProfileBirthDate(DateTime(2008, 2, 29), DateTime(2026, 2, 28)),
      isFalse,
    );
    expect(
      validProfileBirthDate(DateTime(2008, 2, 29), DateTime(2026, 3, 1)),
      isTrue,
    );
  });
}
