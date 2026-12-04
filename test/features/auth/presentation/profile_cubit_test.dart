import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/get_current_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/sign_out.dart';
import 'package:studybuddy/features/auth/domain/usecases/update_display_name.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_state.dart';

class MockGetCurrentUser extends Mock implements GetCurrentUser {}

class MockUpdateDisplayName extends Mock implements UpdateDisplayName {}

class MockSignOut extends Mock implements SignOut {}

void main() {
  const user = AppUser(id: 'u1', email: 'a@b.com', displayName: 'Ahmed');
  const renamed = AppUser(id: 'u1', email: 'a@b.com', displayName: 'Ahmed M');

  late MockGetCurrentUser getUser;
  late MockUpdateDisplayName update;
  late MockSignOut signOut;

  setUp(() {
    getUser = MockGetCurrentUser();
    update = MockUpdateDisplayName();
    signOut = MockSignOut();
  });

  ProfileCubit build() => ProfileCubit(getUser, update, signOut);

  blocTest<ProfileCubit, ProfileState>(
    'load emits ready with the current user (AC10)',
    build: () {
      when(() => getUser()).thenReturn(user);
      return build();
    },
    act: (c) => c.load(),
    expect: () => const [ProfileState(status: ProfileStatus.ready, user: user)],
  );

  blocTest<ProfileCubit, ProfileState>(
    'save emits [saving, saved] with the new name (AC11)',
    build: () {
      when(() => getUser()).thenReturn(user);
      when(() => update('Ahmed M')).thenAnswer((_) async => renamed);
      return build();
    },
    act: (c) {
      c.load();
      return c.save('Ahmed M');
    },
    skip: 1,
    expect: () => const [
      ProfileState(status: ProfileStatus.saving, user: user),
      ProfileState(status: ProfileStatus.saved, user: renamed),
    ],
  );

  blocTest<ProfileCubit, ProfileState>(
    'save with an invalid name shows the error and makes no call',
    build: () {
      when(() => getUser()).thenReturn(user);
      return build();
    },
    act: (c) {
      c.load();
      return c.save('A');
    },
    skip: 1,
    verify: (_) => verifyNever(() => update(any())),
    expect: () => [
      isA<ProfileState>()
          .having((s) => s.status, 'status', ProfileStatus.ready)
          .having((s) => s.nameError, 'nameError', isNotNull),
    ],
  );

  blocTest<ProfileCubit, ProfileState>(
    'save emits failure with the message when the update fails',
    build: () {
      when(() => getUser()).thenReturn(user);
      when(() => update('Ahmed M'))
          .thenThrow(const NetworkFailure('No connection. Try again.'));
      return build();
    },
    act: (c) {
      c.load();
      return c.save('Ahmed M');
    },
    skip: 1,
    expect: () => const [
      ProfileState(status: ProfileStatus.saving, user: user),
      ProfileState(
        status: ProfileStatus.failure,
        user: user,
        errorMessage: 'No connection. Try again.',
      ),
    ],
  );

  blocTest<ProfileCubit, ProfileState>(
    'signOut calls the use case (AC12)',
    build: () {
      when(() => signOut()).thenAnswer((_) async {});
      return build();
    },
    act: (c) => c.signOut(),
    verify: (_) => verify(() => signOut()).called(1),
  );
}
