import '../../../../core/error/failure.dart';
import '../repositories/notes_repository.dart';
import '../validators/notes_validators.dart';

class CreateNote {
  const CreateNote(this._repository);

  final NotesRepository _repository;

  Future<void> call({
    required String subjectId,
    required String title,
    required String content,
  }) {
    final error =
        NotesValidators.noteTitle(title) ??
        NotesValidators.noteContent(content);
    if (error != null) throw ValidationFailure(error);
    return _repository.createNote(
      subjectId: subjectId,
      title: title.trim(),
      content: content,
    );
  }
}
