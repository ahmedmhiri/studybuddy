import 'package:equatable/equatable.dart';

import 'auth_form_status.dart';

class ForgotPasswordState extends Equatable {
  const ForgotPasswordState({
    this.status = AuthFormStatus.initial,
    this.emailError,
    this.errorMessage,
  });

  final AuthFormStatus status;
  final String? emailError;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, emailError, errorMessage];
}
