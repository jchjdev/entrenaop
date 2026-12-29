import 'package:trainer_access/legal/adult_registration.dart';
import 'package:entrenaop/features/auth/domain/entities/sign_up_outcome.dart';
import 'package:entrenaop/features/auth/domain/repositories/auth_repository.dart';

class SignUpUseCase {
  final AuthRepository repository;

  SignUpUseCase(this.repository);

  Future<SignUpOutcome> call({
    required String email,
    required String password,
    required String fullName,
    required bool adultConfirmed,
  }) {
    requireAdultConfirmation(adultConfirmed);
    return repository.signUp(
      email: email,
      password: password,
      fullName: fullName,
      adultConfirmed: adultConfirmed,
    );
  }
}
