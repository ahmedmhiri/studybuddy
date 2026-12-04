import '../entities/subject.dart';

abstract interface class SubjectsRepository {
  /// Live list, sorted by `createdAt` ascending.
  Stream<List<Subject>> watchSubjects();

  Future<void> createSubject({required String name, required int colorValue});

  Future<void> renameSubject({required String id, required String name});

  /// Number of notes in a subject (shown in the delete confirmation).
  Future<int> countNotes(String subjectId);

  /// Deletes the subject's notes (batches of 500), then the subject.
  Future<void> deleteSubject(String id);
}
