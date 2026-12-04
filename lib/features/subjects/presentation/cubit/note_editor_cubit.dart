import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/create_note.dart';
import '../../domain/usecases/delete_note.dart';
import '../../domain/usecases/get_note.dart';
import '../../domain/usecases/update_note.dart';
import '../../domain/validators/notes_validators.dart';
import 'note_editor_state.dart';

class NoteEditorCubit extends Cubit<NoteEditorState> {
  NoteEditorCubit(
    this.subjectId,
    this.noteId,
    this._getNote,
    this._createNote,
    this._updateNote,
    this._deleteNote,
  ) : super(
        NoteEditorState(
          status: noteId == null
              ? NoteEditorStatus.ready
              : NoteEditorStatus.loading,
        ),
      );

  final String subjectId;

  /// `null` when creating a new note.
  final String? noteId;
  final GetNote _getNote;
  final CreateNote _createNote;
  final UpdateNote _updateNote;
  final DeleteNote _deleteNote;

  String _savedTitle = '';
  String _savedContent = '';

  Future<void> load() async {
    final id = noteId;
    if (id == null) return;
    emit(const NoteEditorState(status: NoteEditorStatus.loading));
    try {
      final note = await _getNote(subjectId: subjectId, noteId: id);
      if (isClosed) return;
      _savedTitle = note.title;
      _savedContent = note.content;
      emit(NoteEditorState(status: NoteEditorStatus.ready, note: note));
    } on NotFoundFailure catch (failure) {
      if (isClosed) return;
      emit(
        NoteEditorState(
          status: NoteEditorStatus.notFound,
          errorMessage: failure.message,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        NoteEditorState(
          status: NoteEditorStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }

  void changed({required String title, required String content}) {
    final dirty = title != _savedTitle || content != _savedContent;
    if (dirty == state.isDirty) return;
    emit(state.copyWith(isDirty: dirty, status: state.status));
  }

  Future<void> save({required String title, required String content}) async {
    if (state.status == NoteEditorStatus.saving) return;
    final titleError = NotesValidators.noteTitle(title);
    final contentError = NotesValidators.noteContent(content);
    if (titleError != null || contentError != null) {
      emit(
        state.copyWith(
          status: NoteEditorStatus.ready,
          titleError: titleError,
          contentError: contentError,
        ),
      );
      return;
    }
    emit(state.copyWith(status: NoteEditorStatus.saving));
    try {
      final id = noteId;
      if (id == null) {
        await _createNote(subjectId: subjectId, title: title, content: content);
      } else {
        await _updateNote(
          subjectId: subjectId,
          noteId: id,
          title: title,
          content: content,
        );
      }
      if (isClosed) return;
      _savedTitle = title;
      _savedContent = content;
      emit(state.copyWith(status: NoteEditorStatus.saved, isDirty: false));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NoteEditorStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }

  Future<void> delete() async {
    final id = noteId;
    if (id == null || state.status == NoteEditorStatus.saving) return;
    emit(state.copyWith(status: NoteEditorStatus.saving));
    try {
      await _deleteNote(subjectId: subjectId, noteId: id);
      if (isClosed) return;
      emit(state.copyWith(status: NoteEditorStatus.deleted, isDirty: false));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: NoteEditorStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
