import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/theme/app_theme.dart';
import 'package:studybuddy/features/auth/presentation/cubit/auth_form_status.dart';
import 'package:studybuddy/features/auth/presentation/cubit/forgot_password_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/forgot_password_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/profile_state.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/register_state.dart';
import 'package:studybuddy/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:studybuddy/features/auth/presentation/pages/login_page.dart';
import 'package:studybuddy/features/auth/presentation/pages/profile_page.dart';
import 'package:studybuddy/features/auth/presentation/pages/register_page.dart';

class MockLoginCubit extends MockCubit<LoginState> implements LoginCubit {}

class MockRegisterCubit extends MockCubit<RegisterState>
    implements RegisterCubit {}

class MockForgotCubit extends MockCubit<ForgotPasswordState>
    implements ForgotPasswordCubit {}

class MockProfileCubit extends MockCubit<ProfileState>
    implements ProfileCubit {}

void main() {
  Future<void> pump<C extends StateStreamableSource<Object?>>(
    WidgetTester tester,
    C cubit,
    Widget child,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: BlocProvider<C>.value(value: cubit, child: child),
      ),
    );
  }

  final loading = find.byType(CircularProgressIndicator);

  testWidgets('login page shows the error message', (tester) async {
    final cubit = MockLoginCubit();
    whenListen(
      cubit,
      Stream.value(
        const LoginState(status: AuthFormStatus.failure, errorMessage: 'boom'),
      ),
      initialState: const LoginState(),
    );
    await pump<LoginCubit>(tester, cubit, const LoginView());
    await tester.pump();
    expect(find.text('boom'), findsOneWidget);
  });

  testWidgets('register page shows loading', (tester) async {
    final cubit = MockRegisterCubit();
    when(() => cubit.state)
        .thenReturn(const RegisterState(status: AuthFormStatus.loading));
    await pump<RegisterCubit>(tester, cubit, const RegisterView());
    expect(loading, findsOneWidget);
  });

  testWidgets('register page shows the error message', (tester) async {
    final cubit = MockRegisterCubit();
    whenListen(
      cubit,
      Stream.value(
        const RegisterState(
          status: AuthFormStatus.failure,
          errorMessage: 'boom',
        ),
      ),
      initialState: const RegisterState(),
    );
    await pump<RegisterCubit>(tester, cubit, const RegisterView());
    await tester.pump();
    expect(find.text('boom'), findsOneWidget);
  });

  testWidgets('forgot password page shows loading', (tester) async {
    final cubit = MockForgotCubit();
    when(() => cubit.state)
        .thenReturn(const ForgotPasswordState(status: AuthFormStatus.loading));
    await pump<ForgotPasswordCubit>(tester, cubit, const ForgotPasswordView());
    expect(loading, findsOneWidget);
  });

  testWidgets('forgot password page shows the error message', (tester) async {
    final cubit = MockForgotCubit();
    whenListen(
      cubit,
      Stream.value(
        const ForgotPasswordState(
          status: AuthFormStatus.failure,
          errorMessage: 'boom',
        ),
      ),
      initialState: const ForgotPasswordState(),
    );
    await pump<ForgotPasswordCubit>(tester, cubit, const ForgotPasswordView());
    await tester.pump();
    expect(find.text('boom'), findsOneWidget);
  });

  testWidgets('profile page shows loading', (tester) async {
    final cubit = MockProfileCubit();
    when(() => cubit.state).thenReturn(const ProfileState());
    await pump<ProfileCubit>(tester, cubit, const ProfileView());
    expect(loading, findsOneWidget);
  });

  testWidgets('profile page shows the error with retry', (tester) async {
    final cubit = MockProfileCubit();
    when(() => cubit.state).thenReturn(
      const ProfileState(status: ProfileStatus.failure, errorMessage: 'boom'),
    );
    await pump<ProfileCubit>(tester, cubit, const ProfileView());
    expect(find.text('boom'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
