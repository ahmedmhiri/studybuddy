import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';
import '../widgets/auth_card.dart';
import '../widgets/auth_submit_button.dart';
import '../widgets/auth_text_field.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ProfileCubit>()..load(),
      child: const ProfileView(),
    );
  }
}

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  final _name = TextEditingController();
  final _email = TextEditingController();

  @override
  void initState() {
    super.initState();
    // load() already ran in BlocProvider.create, before the listener
    // subscribed, so seed the controllers from the current state here.
    final user = context.read<ProfileCubit>().state.user;
    if (user != null) {
      _name.text = user.displayName;
      _email.text = user.email;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileCubit, ProfileState>(
      listener: (context, state) {
        final message = switch (state.status) {
          ProfileStatus.saved => 'Profile saved',
          ProfileStatus.failure => state.errorMessage,
          _ => null,
        };
        if (message != null) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(message)));
        }
      },
      builder: (context, state) {
        final user = state.user;
        final saving = state.status == ProfileStatus.saving;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Profile'),
            leading: IconButton(
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.canPop()
                  ? context.pop()
                  : context.go(AppRoutes.subjects),
            ),
          ),
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: user == null && state.status == ProfileStatus.loading
                      ? const CircularProgressIndicator()
                      : user == null
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(state.errorMessage ?? 'Something went wrong.'),
                            const SizedBox(height: 16),
                            OutlinedButton(
                              onPressed: () =>
                                  context.read<ProfileCubit>().load(),
                              child: const Text('Retry'),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            CircleAvatar(
                              radius: 36,
                              backgroundColor: AppColors.surfaceHigh,
                              child: Text(
                                user.displayName.isEmpty
                                    ? '?'
                                    : user.displayName[0].toUpperCase(),
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium,
                              ),
                            ),
                            const SizedBox(height: 24),
                            AuthCard(
                              children: [
                                AuthTextField(
                                  label: 'Display name',
                                  controller: _name,
                                  icon: Icons.person_outline,
                                  enabled: !saving,
                                  errorText: state.nameError,
                                  textInputAction: TextInputAction.done,
                                  onSubmitted: (_) => context
                                      .read<ProfileCubit>()
                                      .save(_name.text),
                                ),
                                const SizedBox(height: 20),
                                AuthTextField(
                                  label: 'Email',
                                  controller: _email,
                                  icon: Icons.mail_outline,
                                  enabled: false,
                                ),
                                const SizedBox(height: 24),
                                AuthSubmitButton(
                                  label: 'Save',
                                  isLoading: saving,
                                  onPressed: () => context
                                      .read<ProfileCubit>()
                                      .save(_name.text),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            TextButton.icon(
                              onPressed: saving
                                  ? null
                                  : () async {
                                      final cubit = context
                                          .read<ProfileCubit>();
                                      final router = GoRouter.of(context);
                                      await cubit.signOut();
                                      router.go(AppRoutes.login);
                                    },
                              icon: const Icon(Icons.logout),
                              label: const Text('Sign out'),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
