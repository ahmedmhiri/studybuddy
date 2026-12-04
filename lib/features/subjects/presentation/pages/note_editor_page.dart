import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/router/app_router.dart';
import '../../domain/validators/notes_validators.dart';
import '../cubit/note_editor_cubit.dart';
import '../cubit/note_editor_state.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/screen_states.dart';

class NoteEditorPage extends StatelessWidget {
  const NoteEditorPage({super.key, required this.subjectId, this.noteId});

  final String subjectId;
  final String? noteId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<NoteEditorCubit>(param1: subjectId, param2: noteId)..load(),
      child: const NoteEditorView(),
    );
  }
}

class NoteEditorView extends StatefulWidget {
  const NoteEditorView({super.key});

  @override
  State<NoteEditorView> createState() => _NoteEditorViewState();
}

class _NoteEditorViewState extends State<NoteEditorView> {
  final _title = TextEditingController();
  final _content = TextEditingController();
  bool _filled = false; // purely visual: controllers seeded once

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  void _changed() => context.read<NoteEditorCubit>().changed(
    title: _title.text,
    content: _content.text,
  );

  void _save() => context.read<NoteEditorCubit>().save(
    title: _title.text,
    content: _content.text,
  );

  Future<void> _delete() async {
    final cubit = context.read<NoteEditorCubit>();
    final ok = await confirm(
      context,
      message: 'Delete this note?',
      confirmLabel: 'Delete',
    );
    if (ok) await cubit.delete();
  }

  Future<void> _confirmDiscard() async {
    final router = GoRouter.of(context);
    final discard = await confirm(
      context,
      message: 'Discard changes?',
      confirmLabel: 'Discard',
    );
    if (discard) router.pop();
  }

  void _onState(BuildContext context, NoteEditorState state) {
    final note = state.note;
    if (note != null && !_filled) {
      _filled = true;
      _title.text = note.title;
      _content.text = note.content;
    }
    switch (state.status) {
      case NoteEditorStatus.saved || NoteEditorStatus.deleted:
        context.pop();
      case NoteEditorStatus.notFound:
        _snack(context, state.errorMessage);
        context.pop();
      case NoteEditorStatus.failure:
        _snack(context, state.errorMessage);
      default:
    }
  }

  void _snack(BuildContext context, String? message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message ?? '')));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NoteEditorCubit, NoteEditorState>(
      listener: _onState,
      builder: (context, state) {
        final cubit = context.read<NoteEditorCubit>();
        final saving = state.status == NoteEditorStatus.saving;
        final loading = state.status == NoteEditorStatus.loading;
        final isEdit = cubit.noteId != null;
        final loaded = isEdit && state.note != null;
        final loadFailed =
            isEdit &&
            state.note == null &&
            state.status == NoteEditorStatus.failure;
        return PopScope(
          canPop: !state.isDirty,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _confirmDiscard();
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text(isEdit ? 'Edit note' : 'New note'),
              actions: [
                if (loaded)
                  IconButton(
                    tooltip: 'Study',
                    icon: const Icon(Icons.school_outlined),
                    onPressed: saving
                        ? null
                        : () => context.push(
                            AppRoutes.study(cubit.subjectId, cubit.noteId!),
                          ),
                  ),
                if (loaded)
                  IconButton(
                    tooltip: 'Delete',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: saving ? null : _delete,
                  ),
                TextButton(
                  onPressed: saving || loading || loadFailed ? null : _save,
                  child: saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save'),
                ),
              ],
            ),
            body: loading
                ? const LoadingView()
                : loadFailed
                ? ErrorView(
                    message: state.errorMessage ?? 'Something went wrong.',
                    onRetry: cubit.load,
                  )
                : SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          TextField(
                            controller: _title,
                            enabled: !saving,
                            maxLength: 80,
                            textInputAction: TextInputAction.next,
                            onChanged: (_) => _changed(),
                            decoration: InputDecoration(
                              labelText: 'Title',
                              errorText: state.titleError,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Expanded(
                            child: TextField(
                              controller: _content,
                              enabled: !saving,
                              maxLength: NotesValidators.maxContentLength,
                              maxLines: null,
                              expands: true,
                              textAlignVertical: TextAlignVertical.top,
                              keyboardType: TextInputType.multiline,
                              onChanged: (_) => _changed(),
                              decoration: InputDecoration(
                                labelText: 'Content',
                                alignLabelWithHint: true,
                                errorText: state.contentError,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        );
      },
    );
  }
}
