import '../../../subjects/domain/entities/note.dart';
import '../../../subjects/domain/repositories/notes_repository.dart';
import '../repositories/study_ai_repository.dart';
import 'note_length_guard.dart';

/// Generates a summary and saves it on the note.
class SummarizeNote {
  const SummarizeNote(this._ai, this._notes);

  final StudyAiRepository _ai;
  final NotesRepository _notes;

  Future<String> call(Note note) async {
    ensureNoteLongEnough(note);
    final summary = await _ai.summarize(note);
    await _notes.updateSummary(
      subjectId: note.subjectId,
      noteId: note.id,
      summary: summary,
    );
    return summary;
  }
}
