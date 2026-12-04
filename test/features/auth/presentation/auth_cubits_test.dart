import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/usecases/register.dart';
import 'package:studybuddy/features/auth/domain/usecases/send_password_reset.dart';
import 'package:studybuddy/features/auth/domain/usecases/sign_in.dart';
import 'package:studybuddy/features/auth/presentation/cubit/auth_form_status.dart';
import 'package:studybuddy/features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/forgot_password_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_state.dart';

class MockSignIn extends Mock implements SignIn {}

class MockRegister extends Mock implements Register {}

class MockSendPasswordReset extends Mock implements SendPasswordReset {}

void main() {
  const user = AppUser(id: 'u1', email: 'a@b.com', displayName: 'Ahmed');

  group('LoginCubit', () {
    late MockSignIn signIn;
    setUp(() => signIn = MockSignIn());

    blocTest<LoginCubit, LoginState>(
      'emits [loading, success] on valid credentials',
      build: () {
        when(() => signIn(email: 'a@b.com', password: 'secret123'))
            .thenAnswer((_) async => user);
        return LoginCubit(signIn);
      },
      act: (c) => c.submit(email: 'a@b.com', password: 'secret123'),
      expect: () => const [
        LoginState(status: AuthFormStatus.loading),
        LoginState(status: AuthFormStatus.success),
      ],
    );

    blocTest<LoginCubit, LoginState>(
      'emits [loading, failure] with the message on wrong credentials',
      build: () {
        when(() => signIn(email: 'a@b.com', password: 'wrongpass'))
            .thenThrow(const AuthFailure('Wrong email or password'));
        return LoginCubit(signIn);
      },
      act: (c) => c.submit(email: 'a@b.com', password: 'wrongpass'),
      expect: () => const [
        LoginState(status: AuthFormStatus.loading),
        LoginState(
          status: AuthFormStatus.failure,
          errorMessage: 'Wrong email or password',
        ),
      ],
    );

    blocTest<LoginCubit, LoginState>(
      'shows field errors and makes no call when fields are invalid',
      build: () => LoginCubit(signIn),
      act: (c) => c.submit(email: 'nope', password: ''),
      expect: () => const [
        LoginState(
          emailError: 'Enter a valid email',
          passwordError: 'Enter your password',
        ),
      ],
      verify: (_) => verifyZeroInteractions(signIn),
    );
  });

  group('RegisterCubit', () {
    late MockRegister register;
    setUp(() => register = MockRegister());

    blocTest<RegisterCubit, RegisterState>(
      'emits [loading, success] on valid input',
      build: () {
        when(
          () => register(
            displayName: 'Ahmed',
            email: 'a@b.com',
            password: 'secret123',
          ),
        ).thenAnswer((_) async => user);
        return RegisterCubit(register);
      },
      act: (c) => c.submit(
        name: 'Ahmed',
        email: 'a@b.com',
        password: 'secret123',
        confirmation: 'secret123',
      ),
      expect: () => const [
        RegisterState(status: AuthFormStatus.loading),
        RegisterState(status: AuthFormStatus.success),
      ],
    );

    blocTest<RegisterCubit, RegisterState>(
      'emits [loading, failure] when the email is already used',
      build: () {
        when(
          () => register(
            displayName: 'Ahmed',
            email: 'a@b.com',
            password: 'secret123',
          ),
        ).thenThrow(const AuthFailure('This email is already used'));
        return RegisterCubit(register);
      },
      act: (c) => c.submit(
        name: 'Ahmed',
        email: 'a@b.com',
        password: 'secret123',
        confirmation: 'secret123',
      ),
      expect: () => const [
        RegisterState(status: AuthFormStatus.loading),
        RegisterState(
          status: AuthFormStatus.failure,
          errorMessage: 'This email is already used',
        ),
      ],
    );

    blocTest<RegisterCubit, RegisterState>(
      'shows every field error and makes no call (AC3)',
      build: () => RegisterCubit(register),
      act: (c) => c.submit(
        name: 'A',
        email: 'bad',
        password: 'short',
        confirmation: 'different',
      ),
      expect: () => const [
        RegisterState(
          nameError: 'Name must be 2 to 40 characters',
          emailError: 'Enter a valid email',
          passwordError: 'Password must be at least 8 characters',
          confirmError: 'Passwords do not match',
        ),
      ],
      verify: (_) => verifyZeroInteractions(register),
    );
  });

  group('ForgotPasswordCubit', () {
    late MockSendPasswordReset send;
    setUp(() => send = MockSendPasswordReset());

    blocTest<ForgotPasswordCubit, ForgotPasswordState>(
      'emits [loading, success] (AC9)',
      build: () {
        when(() => send('a@b.com')).thenAnswer((_) async {});
        return ForgotPasswordCubit(send);
      },
      act: (c) => c.submit('a@b.com'),
      expect: () => const [
        ForgotPasswordState(status: AuthFormStatus.loading),
        ForgotPasswordState(status: AuthFormStatus.success),
      ],
    );

    blocTest<ForgotPasswordCubit, ForgotPasswordState>(
      'shows an error and makes no call for an invalid email',
      build: () => ForgotPasswordCubit(send),
      act: (c) => c.submit('x'),
      expect: () => const [
        ForgotPasswordState(emailError: 'Enter a valid email'),
      ],
      verify: (_) => verifyZeroInteractions(send),
    );
  });
}
