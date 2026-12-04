import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/usecases/register.dart';
import 'package:studybuddy/features/auth/domain/usecases/send_password_reset.dart';
import 'package:studybuddy/features/auth/domain/usecases/sign_in.dart';
import 'package:studybuddy/features/auth/domain/usecases/sign_out.dart';
import 'package:studybuddy/features/auth/domain/usecases/update_display_name.dart';
import 'package:studybuddy/features/auth/domain/usecases/watch_auth_state.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repo;
  const user = AppUser(id: 'u1', email: 'a@b.com', displayName: 'Ahmed');

  setUp(() => repo = MockAuthRepository());

  group('SignIn', () {
    test('normalizes the email and returns the user', () async {
      when(() => repo.signIn(email: 'a@b.com', password: 'secret123'))
          .thenAnswer((_) async => user);
      final result = await SignIn(repo)(
        email: ' A@B.com ',
        password: 'secret123',
      );
      expect(result, user);
    });

    test(
      'throws ValidationFailure on a bad email without calling the repo',
      () {
        expect(
          () => SignIn(repo)(email: 'nope', password: 'secret123'),
          throwsA(isA<ValidationFailure>()),
        );
        verifyNever(
          () => repo.signIn(
            email: any(named: 'email'),
            password: any(named: 'password'),
          ),
        );
      },
    );

    test('propagates repository failures', () {
      when(() => repo.signIn(email: 'a@b.com', password: 'bad'))
          .thenThrow(const AuthFailure('Wrong email or password'));
      expect(
        () => SignIn(repo)(email: 'a@b.com', password: 'bad'),
        throwsA(isA<AuthFailure>()),
      );
    });
  });

  group('Register', () {
    test('trims the name, normalizes the email and registers', () async {
      when(
        () => repo.register(
          displayName: 'Ahmed',
          email: 'a@b.com',
          password: 'secret123',
        ),
      ).thenAnswer((_) async => user);
      final result = await Register(repo)(
        displayName: ' Ahmed ',
        email: 'A@b.com',
        password: 'secret123',
      );
      expect(result, user);
    });

    test('rejects invalid fields without a network call', () {
      expect(
        () => Register(repo)(
          displayName: 'A',
          email: 'a@b.com',
          password: 'secret123',
        ),
        throwsA(isA<ValidationFailure>()),
      );
      expect(
        () => Register(repo)(
          displayName: 'Ahmed',
          email: 'a@b.com',
          password: 'short',
        ),
        throwsA(isA<ValidationFailure>()),
      );
      verifyZeroInteractions(repo);
    });

    test('propagates email-already-used', () {
      when(
        () => repo.register(
          displayName: 'Ahmed',
          email: 'a@b.com',
          password: 'secret123',
        ),
      ).thenThrow(const AuthFailure('This email is already used'));
      expect(
        () => Register(repo)(
          displayName: 'Ahmed',
          email: 'a@b.com',
          password: 'secret123',
        ),
        throwsA(isA<AuthFailure>()),
      );
    });
  });

  group('SignOut', () {
    test('calls the repository', () async {
      when(() => repo.signOut()).thenAnswer((_) async {});
      await SignOut(repo)();
      verify(() => repo.signOut()).called(1);
    });
  });

  group('SendPasswordReset', () {
    test('sends the normalized email', () async {
      when(() => repo.sendPasswordReset('a@b.com')).thenAnswer((_) async {});
      await SendPasswordReset(repo)(' A@b.com');
      verify(() => repo.sendPasswordReset('a@b.com')).called(1);
    });

    test('rejects an invalid email', () {
      expect(
        () => SendPasswordReset(repo)('x'),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });

  group('UpdateDisplayName', () {
    test('trims and updates', () async {
      when(() => repo.updateDisplayName('Sara')).thenAnswer(
        (_) async =>
            const AppUser(id: 'u1', email: 'a@b.com', displayName: 'Sara'),
      );
      final result = await UpdateDisplayName(repo)(' Sara ');
      expect(result.displayName, 'Sara');
    });

    test('rejects a too-short name', () {
      expect(
        () => UpdateDisplayName(repo)('S'),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });

  group('WatchAuthState', () {
    test('forwards the repository stream', () {
      when(() => repo.authStateChanges()).thenAnswer((_) => Stream.value(user));
      expect(WatchAuthState(repo)(), emits(user));
    });
  });
}
