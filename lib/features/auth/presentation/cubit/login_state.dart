import 'package:equatable/equatable.dart';

import 'auth_form_status.dart';

class LoginState extends Equatable {
  const LoginState({
    this.status = AuthFormStatus.initial,
    this.emailError,
    this.passwordError,
    this.errorMessage,
  });

  final AuthFormStatus status;
  final String? emailError;
  final String? passwordError;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, emailError, passwordError, errorMessage];
}
