import '../../../../core/error/failure.dart';
import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';
import '../validators/auth_validators.dart';

class UpdateDisplayName {
  const UpdateDisplayName(this._repository);

  final AuthRepository _repository;

  Future<AppUser> call(String displayName) {
    final error = AuthValidators.name(displayName);
    if (error != null) throw ValidationFailure(error);
    return _repository.updateDisplayName(displayName.trim());
  }
}
