import '../../../../core/error/failure.dart';
import '../repositories/auth_repository.dart';
import '../validators/auth_validators.dart';

class SendPasswordReset {
  const SendPasswordReset(this._repository);

  final AuthRepository _repository;

  Future<void> call(String email) {
    if (AuthValidators.email(email) != null) {
      throw const ValidationFailure('Enter a valid email');
    }
    return _repository.sendPasswordReset(AuthValidators.normalizeEmail(email));
  }
}
