import '../../../subjects/domain/entities/note.dart';
import '../entities/flashcard.dart';
import '../entities/quiz_question.dart';

/// Talks to the AI model. Only the note's title and content may be sent.
/// Every method throws `AiFailure` on any problem.
abstract interface class StudyAiRepository {
  Future<String> summarize(Note note);

  Future<List<QuizQuestion>> generateQuiz(Note note);

  Future<List<Flashcard>> generateFlashcards(Note note);
}
