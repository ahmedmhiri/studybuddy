import '../../../../core/ai/ai_config.dart';
import '../../../../core/error/failure.dart';
import '../../../subjects/domain/entities/note.dart';

/// Whether the note is long enough for the AI tools (spec F3 AC2).
bool noteLongEnough(Note note) =>
    note.content.trim().length >= AiConfig.minNoteLength;

/// Spec F3 AC2: notes shorter than 200 characters cannot use the AI tools.
void ensureNoteLongEnough(Note note) {
  if (!noteLongEnough(note)) {
    throw const ValidationFailure(
      'Write at least 200 characters to use AI tools',
    );
  }
}
