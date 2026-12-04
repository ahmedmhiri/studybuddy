import '../../../../core/error/failure.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';
import '../validators/auth_validators.dart';

class SignIn {
  const SignIn(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({required String email, required String password}) {
    if (AuthValidators.email(email) != null || password.isEmpty) {
      throw const ValidationFailure('Enter your email and password');
    }
    return _repository.signIn(
      email: AuthValidators.normalizeEmail(email),
      password: password,
    );
  }
}
