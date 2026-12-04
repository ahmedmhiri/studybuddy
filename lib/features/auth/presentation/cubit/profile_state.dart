import 'package:equatable/equatable.dart';

import '../../domain/entities/app_user.dart';

enum ProfileStatus { loading, ready, saving, saved, failure }

class ProfileState extends Equatable {
  const ProfileState({
    this.status = ProfileStatus.loading,
    this.user,
    this.nameError,
    this.errorMessage,
  });

  final ProfileStatus status;
  final AppUser? user;
  final String? nameError;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, user, nameError, errorMessage];
}
