import '../../../../core/error/failure.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';
import '../validators/auth_validators.dart';

class Register {
  const Register(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call({
    required String displayName,
    required String email,
    required String password,
  }) {
    final error =
        AuthValidators.name(displayName) ??
        AuthValidators.email(email) ??
        AuthValidators.password(password);
    if (error != null) throw ValidationFailure(error);
    return _repository.register(
      displayName: displayName.trim(),
      email: AuthValidators.normalizeEmail(email),
      password: password,
    );
  }
}
