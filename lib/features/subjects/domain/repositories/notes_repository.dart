import '../entities/note.dart';

abstract interface class NotesRepository {
  /// Live list of a subject's notes, sorted by `updatedAt` descending.
  Stream<List<Note>> watchNotes(String subjectId);

  /// Throws `NotFoundFailure` when the note no longer exists.
  Future<Note> getNote({required String subjectId, required String noteId});

  Future<void> createNote({
    required String subjectId,
    required String title,
    required String content,
  });

  Future<void> updateNote({
    required String subjectId,
    required String noteId,
    required String title,
    required String content,
  });

  /// Saves an AI summary on the note (`summary` + `summaryUpdatedAt`).
  /// Does not touch `updatedAt`, so the note does not look edited.
  Future<void> updateSummary({
    required String subjectId,
    required String noteId,
    required String summary,
  });

  Future<void> deleteNote({required String subjectId, required String noteId});
}
