import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/sign_in.dart';
import '../../domain/validators/auth_validators.dart';
import 'auth_form_status.dart';
import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._signIn) : super(const LoginState());

  final SignIn _signIn;

  Future<void> submit({required String email, required String password}) async {
    if (state.status == AuthFormStatus.loading) return;

    final emailError = AuthValidators.email(email);
    final passwordError = password.isEmpty ? 'Enter your password' : null;
    if (emailError != null || passwordError != null) {
      emit(LoginState(emailError: emailError, passwordError: passwordError));
      return;
    }

    emit(const LoginState(status: AuthFormStatus.loading));
    try {
      await _signIn(email: email, password: password);
      if (isClosed) return;
      emit(const LoginState(status: AuthFormStatus.success));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        LoginState(
          status: AuthFormStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
