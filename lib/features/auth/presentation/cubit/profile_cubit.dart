import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/get_current_user.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/update_display_name.dart';
import '../../domain/validators/auth_validators.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._getCurrentUser, this._updateDisplayName, this._signOut)
    : super(const ProfileState());

  final GetCurrentUser _getCurrentUser;
  final UpdateDisplayName _updateDisplayName;
  final SignOut _signOut;

  void load() {
    final user = _getCurrentUser();
    if (user == null) {
      emit(
        const ProfileState(
          status: ProfileStatus.failure,
          errorMessage: 'You are signed out.',
        ),
      );
      return;
    }
    emit(ProfileState(status: ProfileStatus.ready, user: user));
  }

  Future<void> save(String displayName) async {
    if (state.status == ProfileStatus.saving) return;
    final nameError = AuthValidators.name(displayName);
    if (nameError != null) {
      emit(
        ProfileState(
          status: ProfileStatus.ready,
          user: state.user,
          nameError: nameError,
        ),
      );
      return;
    }
    emit(ProfileState(status: ProfileStatus.saving, user: state.user));
    try {
      final updated = await _updateDisplayName(displayName);
      if (isClosed) return;
      emit(ProfileState(status: ProfileStatus.saved, user: updated));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        ProfileState(
          status: ProfileStatus.failure,
          user: state.user,
          errorMessage: failure.message,
        ),
      );
    }
  }

  Future<void> signOut() async {
    try {
      await _signOut();
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        ProfileState(
          status: ProfileStatus.failure,
          user: state.user,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
