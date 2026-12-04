import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/register.dart';
import '../../domain/validators/auth_validators.dart';
import 'auth_form_status.dart';
import 'register_state.dart';

class RegisterCubit extends Cubit<RegisterState> {
  RegisterCubit(this._register) : super(const RegisterState());

  final Register _register;

  Future<void> submit({
    required String name,
    required String email,
    required String password,
    required String confirmation,
  }) async {
    if (state.status == AuthFormStatus.loading) return;

    final nameError = AuthValidators.name(name);
    final emailError = AuthValidators.email(email);
    final passwordError = AuthValidators.password(password);
    final confirmError = AuthValidators.confirmPassword(password, confirmation);
    if (nameError != null ||
        emailError != null ||
        passwordError != null ||
        confirmError != null) {
      emit(
        RegisterState(
          nameError: nameError,
          emailError: emailError,
          passwordError: passwordError,
          confirmError: confirmError,
        ),
      );
      return;
    }

    emit(const RegisterState(status: AuthFormStatus.loading));
    try {
      await _register(displayName: name, email: email, password: password);
      if (isClosed) return;
      emit(const RegisterState(status: AuthFormStatus.success));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        RegisterState(
          status: AuthFormStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
