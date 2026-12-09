import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../cubit/auth_form_status.dart';
import '../cubit/register_cubit.dart';
import '../cubit/register_state.dart';
import '../widgets/auth_card.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/auth_submit_button.dart';
import '../widgets/auth_tab_switch.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/password_visibility_button.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<RegisterCubit>(),
      child: const RegisterView(),
    );
  }
}

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _obscured = true; // purely visual state

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    context.read<RegisterCubit>().submit(
      name: _name.text,
      email: _email.text,
      password: _password.text,
      confirmation: _confirm.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RegisterCubit, RegisterState>(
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
        final toggle = PasswordVisibilityButton(
          obscured: _obscured,
          onToggle: () => setState(() => _obscured = !_obscured),
        );
        return AuthScaffold(
          children: [
            AuthTabSwitch(
              loginSelected: false,
              onLogin: loading ? () {} : () => context.go(AppRoutes.login),
              onSignUp: () {},
            ),
            const SizedBox(height: 20),
            AuthCard(
              children: [
                AuthTextField(
                  label: 'Name',
                  controller: _name,
                  icon: Icons.person_outline,
                  enabled: !loading,
                  errorText: state.nameError,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                ),
                const SizedBox(height: 20),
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
                  textInputAction: TextInputAction.next,
                  suffix: toggle,
                  autofillHints: const [AutofillHints.newPassword],
                ),
                const SizedBox(height: 20),
                AuthTextField(
                  label: 'Confirm password',
                  controller: _confirm,
                  icon: Icons.key_outlined,
                  enabled: !loading,
                  errorText: state.confirmError,
                  obscureText: _obscured,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 24),
                AuthSubmitButton(
                  label: 'Create account',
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
