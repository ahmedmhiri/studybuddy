import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../cubit/auth_form_status.dart';
import '../cubit/login_cubit.dart';
import '../cubit/login_state.dart';
import '../widgets/auth_card.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_submit_button.dart';
import '../widgets/auth_tab_switch.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/password_visibility_button.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<LoginCubit>(),
      child: const LoginView(),
    );
  }
}

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscured = true; // purely visual state

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    context.read<LoginCubit>().submit(
      email: _email.text,
      password: _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LoginCubit, LoginState>(
      listener: (context, state) {
        if (state.status == AuthFormStatus.failure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(state.errorMessage ?? '')));
        } else if (state.status == AuthFormStatus.success) {
          context.go(AppRoutes.subjects);
        }
      },
      builder: (context, state) {
        final loading = state.status == AuthFormStatus.loading;
        return AuthScaffold(
          children: [
            AuthTabSwitch(
              loginSelected: true,
              onLogin: () {},
              onSignUp: () => context.go(AppRoutes.register),
            ),
            const SizedBox(height: 20),
            AuthCard(
              children: [
                AuthTextField(
                  label: 'Student email',
                  controller: _email,
                  icon: Icons.edit_outlined,
                  enabled: !loading,
                  errorText: state.emailError,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                ),
                const SizedBox(height: 20),
                AuthTextField(
                  label: 'Password',
                  controller: _password,
                  icon: Icons.key_outlined,
                  enabled: !loading,
                  errorText: state.passwordError,
                  obscureText: _obscured,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  autofillHints: const [AutofillHints.password],
                  suffix: PasswordVisibilityButton(
                    obscured: _obscured,
                    onToggle: () => setState(() => _obscured = !_obscured),
                  ),
                  trailingLabel: GestureDetector(
                    onTap: () => context.push(AppRoutes.forgotPassword),
                    child: const Text(
                      'Forgot password?',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                AuthSubmitButton(
                  label: 'Sign in',
                  isLoading: loading,
                  onPressed: _submit,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
