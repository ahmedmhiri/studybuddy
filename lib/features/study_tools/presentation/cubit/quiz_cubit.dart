import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../subjects/domain/entities/note.dart';
import '../../domain/usecases/generate_quiz.dart';
import 'quiz_state.dart';

class QuizCubit extends Cubit<QuizState> {
  QuizCubit(this._note, this._generateQuiz) : super(const QuizState());

  final Note _note;
  final GenerateQuiz _generateQuiz;

  Future<void> generate() async {
    if (state.status == QuizStatus.loading) return;
    emit(const QuizState(status: QuizStatus.loading));
    try {
      final questions = await _generateQuiz(_note);
      if (isClosed) return;
      emit(QuizState(status: QuizStatus.ready, questions: questions));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        QuizState(status: QuizStatus.failure, errorMessage: failure.message),
      );
    }
  }

  /// Records the answer for the current question. Only the first tap counts.
  void select(int option) {
    final question = state.current;
    if (question == null || state.answered || state.finished) return;
    emit(
      state.copyWith(
        selected: option,
        score: option == question.correctIndex ? state.score + 1 : state.score,
      ),
    );
  }

  /// Moves to the next question, or finishes after the last one.
  void next() {
    if (!state.answered) return;
    if (state.index >= state.questions.length - 1) {
      emit(state.copyWith(finished: true));
    } else {
      emit(state.copyWith(index: state.index + 1, clearSelected: true));
    }
  }

  /// *Retry same quiz*: same questions, score back to zero.
  void retrySame() {
    emit(QuizState(status: QuizStatus.ready, questions: state.questions));
  }

  /// *New quiz*: ask the model again.
  Future<void> newQuiz() => generate();
}
