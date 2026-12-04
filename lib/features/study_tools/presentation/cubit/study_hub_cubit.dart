import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../subjects/domain/usecases/get_note.dart';
import 'study_hub_state.dart';

/// Loads the note the study tools work on.
class StudyHubCubit extends Cubit<StudyHubState> {
  StudyHubCubit(this.subjectId, this.noteId, this._getNote)
    : super(const StudyHubState());

  final String subjectId;
  final String noteId;
  final GetNote _getNote;

  Future<void> load() async {
    emit(const StudyHubState());
    try {
      final note = await _getNote(subjectId: subjectId, noteId: noteId);
      if (isClosed) return;
      emit(StudyHubState(status: StudyHubStatus.ready, note: note));
    } on NotFoundFailure catch (failure) {
      if (isClosed) return;
      emit(
        StudyHubState(
          status: StudyHubStatus.notFound,
          errorMessage: failure.message,
        ),
      );
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        StudyHubState(
          status: StudyHubStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
