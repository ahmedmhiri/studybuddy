import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../domain/usecases/count_subject_notes.dart';
import '../../domain/usecases/create_subject.dart';
import '../../domain/usecases/delete_subject.dart';
import '../../domain/usecases/rename_subject.dart';
import '../../domain/usecases/watch_subjects.dart';
import 'subjects_state.dart';

class SubjectsCubit extends Cubit<SubjectsState> {
  SubjectsCubit(
    this._watchSubjects,
    this._createSubject,
    this._renameSubject,
    this._deleteSubject,
    this._countNotes,
  ) : super(const SubjectsState());

  final WatchSubjects _watchSubjects;
  final CreateSubject _createSubject;
  final RenameSubject _renameSubject;
  final DeleteSubject _deleteSubject;
  final CountSubjectNotes _countNotes;

  StreamSubscription<Object?>? _subscription;

  void start() {
    _subscription?.cancel();
    emit(const SubjectsState());
    _subscription = _watchSubjects().listen(
      (subjects) => emit(
        SubjectsState(status: SubjectsStatus.success, subjects: subjects),
      ),
      onError: (Object error) => emit(
        SubjectsState(
          status: SubjectsStatus.failure,
          errorMessage: error is Failure
              ? error.message
              : 'Something went wrong. Try again.',
        ),
      ),
    );
  }

  Future<void> create({required String name, required int colorValue}) =>
      _run(() => _createSubject(name: name, colorValue: colorValue));

  Future<void> rename({required String id, required String name}) =>
      _run(() => _renameSubject(id: id, name: name));

  Future<void> delete(String id) => _run(() => _deleteSubject(id));

  /// Number of notes that deleting the subject would remove, or `null` when
  /// they cannot be counted (offline, for example).
  Future<int?> noteCount(String id) async {
    try {
      return await _countNotes(id);
    } on Failure {
      return null;
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(state.copyWith(actionError: failure.message));
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
