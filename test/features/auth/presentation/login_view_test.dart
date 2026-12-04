import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/core/theme/app_theme.dart';
import 'package:studybuddy/features/auth/presentation/cubit/auth_form_status.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_cubit.dart';
import 'package:studybuddy/features/auth/presentation/cubit/login_state.dart';
import 'package:studybuddy/features/auth/presentation/pages/login_page.dart';

class MockLoginCubit extends MockCubit<LoginState> implements LoginCubit {}

void main() {
  Widget host(LoginCubit cubit) => MaterialApp(
    theme: AppTheme.dark,
    home: BlocProvider<LoginCubit>.value(
      value: cubit,
      child: const LoginView(),
    ),
  );

  testWidgets(
    'shows a progress indicator and disables the button while loading (AC6)',
    (tester) async {
      final cubit = MockLoginCubit();
      whenListen(
        cubit,
        const Stream<LoginState>.empty(),
        initialState: const LoginState(status: AuthFormStatus.loading),
      );

      await tester.pumpWidget(host(cubit));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
      expect(find.text('Sign in'), findsNothing);
    },
  );

  testWidgets('idle state shows the Sign in button', (tester) async {
    final cubit = MockLoginCubit();
    whenListen(
      cubit,
      const Stream<LoginState>.empty(),
      initialState: const LoginState(),
    );

    await tester.pumpWidget(host(cubit));

    expect(find.text('Sign in'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
