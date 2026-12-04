import '../../../subjects/domain/entities/note.dart';
import '../entities/quiz_question.dart';
import '../repositories/study_ai_repository.dart';
import 'note_length_guard.dart';

class GenerateQuiz {
  const GenerateQuiz(this._ai);

  final StudyAiRepository _ai;

  Future<List<QuizQuestion>> call(Note note) {
    ensureNoteLongEnough(note);
    return _ai.generateQuiz(note);
  }
}
