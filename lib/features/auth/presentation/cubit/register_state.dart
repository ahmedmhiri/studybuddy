import 'package:equatable/equatable.dart';

import 'auth_form_status.dart';

class RegisterState extends Equatable {
  const RegisterState({
    this.status = AuthFormStatus.initial,
    this.nameError,
    this.emailError,
    this.passwordError,
    this.confirmError,
    this.errorMessage,
  });

  final AuthFormStatus status;
  final String? nameError;
  final String? emailError;
  final String? passwordError;
  final String? confirmError;
  final String? errorMessage;

  @override
  List<Object?> get props => [
    status,
    nameError,
    emailError,
    passwordError,
    confirmError,
    errorMessage,
  ];
}
