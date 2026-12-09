import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/subject.dart';
import '../cubit/subjects_cubit.dart';
import '../cubit/subjects_state.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/screen_states.dart';
import '../widgets/subject_sheet.dart';
import '../widgets/subject_tile.dart';

class SubjectsPage extends StatelessWidget {
  const SubjectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<SubjectsCubit>()..start(),
      child: const SubjectsView(),
    );
  }
}

class SubjectsView extends StatelessWidget {
  const SubjectsView({super.key});

  Future<void> _create(BuildContext context) async {
    final cubit = context.read<SubjectsCubit>();
    final result = await showSubjectSheet(context);
    if (result == null) return;
    await cubit.create(name: result.name, colorValue: result.colorValue);
  }

  Future<void> _rename(BuildContext context, Subject subject) async {
    final cubit = context.read<SubjectsCubit>();
    final result = await showSubjectSheet(context, initialName: subject.name);
    if (result == null) return;
    await cubit.rename(id: subject.id, name: result.name);
  }

  Future<void> _delete(BuildContext context, Subject subject) async {
    final cubit = context.read<SubjectsCubit>();
    final count = await cubit.noteCount(subject.id);
    if (!context.mounted) return;
    final notes = switch (count) {
      null => 'all its notes',
      1 => 'its 1 note',
      _ => 'its $count notes',
    };
    final ok = await confirm(
      context,
      message: 'Delete ${subject.name} and $notes?',
      confirmLabel: 'Delete',
    );
    if (ok) await cubit.delete(subject.id);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SubjectsCubit, SubjectsState>(
      listenWhen: (previous, current) =>
          current.actionError != null &&
          current.actionError != previous.actionError,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.actionError!)));
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.auto_stories_outlined, color: AppColors.primary),
                SizedBox(width: 12),
                Text('StudyBuddy'),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Profile',
                icon: const Icon(Icons.person_outline),
                onPressed: () => context.push(AppRoutes.profile),
              ),
            ],
          ),
          floatingActionButton: state.status == SubjectsStatus.success
              ? FloatingActionButton.extended(
                  onPressed: () => _create(context),
                  icon: const Icon(Icons.add),
                  label: const Text('New subject'),
                )
              : null,
          body: switch (state.status) {
            SubjectsStatus.loading => const LoadingView(),
            SubjectsStatus.failure => ErrorView(
              message: state.errorMessage ?? 'Something went wrong.',
              onRetry: () => context.read<SubjectsCubit>().start(),
            ),
            SubjectsStatus.success when state.subjects.isEmpty => EmptyView(
              icon: Icons.auto_stories_outlined,
              title: 'No subjects yet',
              actionLabel: 'Create your first subject',
              onAction: () => _create(context),
            ),
            SubjectsStatus.success => ListView(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 96),
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Text(
                    'Subjects',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
                for (final subject in state.subjects)
                  SubjectTile(
                    subject: subject,
                    onTap: () =>
                        context.push(AppRoutes.subjectNotes(subject.id)),
                    onMenu: (action) => switch (action) {
                      SubjectMenuAction.rename => _rename(context, subject),
                      SubjectMenuAction.delete => _delete(context, subject),
                    },
                  ),
              ],
            ),
          },
        );
      },
    );
  }
}
