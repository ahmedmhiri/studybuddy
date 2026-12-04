import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../cubit/notes_cubit.dart';
import '../cubit/notes_state.dart';
import '../widgets/note_tile.dart';
import '../widgets/screen_states.dart';

class SubjectNotesPage extends StatelessWidget {
  const SubjectNotesPage({super.key, required this.subjectId});

  final String subjectId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<NotesCubit>(param1: subjectId)..start(),
      child: SubjectNotesView(subjectId: subjectId),
    );
  }
}

class SubjectNotesView extends StatelessWidget {
  const SubjectNotesView({super.key, required this.subjectId});

  final String subjectId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotesCubit, NotesState>(
      builder: (context, state) {
        void newNote() => context.push(AppRoutes.newNote(subjectId));
        return Scaffold(
          appBar: AppBar(
            title: Text(
              state.subjectName.isEmpty ? 'Notes' : state.subjectName,
            ),
          ),
          floatingActionButton: FloatingActionButton(
            tooltip: 'New note',
            onPressed: newNote,
            child: const Icon(Icons.add),
          ),
          body: switch (state.status) {
            NotesStatus.loading => const LoadingView(),
            NotesStatus.failure => ErrorView(
              message: state.errorMessage ?? 'Something went wrong.',
              onRetry: () => context.read<NotesCubit>().start(),
            ),
            NotesStatus.success when state.notes.isEmpty => EmptyView(
              icon: Icons.edit_note,
              title: 'No notes yet',
              actionLabel: 'New note',
              onAction: newNote,
            ),
            NotesStatus.success => ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
              children: [
                for (final note in state.notes)
                  NoteTile(
                    note: note,
                    onTap: () =>
                        context.push(AppRoutes.note(subjectId, note.id)),
                  ),
              ],
            ),
          },
        );
      },
    );
  }
}
