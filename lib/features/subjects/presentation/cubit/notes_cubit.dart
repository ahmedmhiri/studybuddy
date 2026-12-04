import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/watch_notes.dart';
import '../../domain/usecases/watch_subjects.dart';
import 'notes_state.dart';

class NotesCubit extends Cubit<NotesState> {
  NotesCubit(this.subjectId, this._watchNotes, this._watchSubjects)
    : super(const NotesState());

  final String subjectId;
  final WatchNotes _watchNotes;
  final WatchSubjects _watchSubjects;

  StreamSubscription<Object?>? _notesSub;
  StreamSubscription<Object?>? _subjectSub;

  void start() {
    _notesSub?.cancel();
    _subjectSub?.cancel();
    emit(const NotesState());
    _notesSub = _watchNotes(subjectId).listen(
      (notes) =>
          emit(state.copyWith(status: NotesStatus.success, notes: notes)),
      onError: (Object error) => emit(
        state.copyWith(
          status: NotesStatus.failure,
          errorMessage: error is Failure
              ? error.message
              : 'Something went wrong. Try again.',
        ),
      ),
    );
    // Only used for the app-bar title; failures there are not fatal.
    _subjectSub = _watchSubjects().listen((subjects) {
      for (final subject in subjects) {
        if (subject.id == subjectId) {
          emit(
            state.copyWith(
              subjectName: subject.name,
              status: state.status,
              errorMessage: state.errorMessage,
            ),
          );
        }
      }
    }, onError: (Object _) {});
  }

  @override
  Future<void> close() {
    _notesSub?.cancel();
    _subjectSub?.cancel();
    return super.close();
  }
}
