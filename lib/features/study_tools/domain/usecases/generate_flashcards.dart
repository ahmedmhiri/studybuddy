import '../../../subjects/domain/entities/note.dart';
import '../entities/flashcard.dart';
import '../repositories/study_ai_repository.dart';
import 'note_length_guard.dart';

class GenerateFlashcards {
  const GenerateFlashcards(this._ai);

  final StudyAiRepository _ai;

  Future<List<Flashcard>> call(Note note) {
    ensureNoteLongEnough(note);
    return _ai.generateFlashcards(note);
  }
}
