import '../../../../core/error/failure.dart';
import '../repositories/subjects_repository.dart';
import '../validators/notes_validators.dart';

class RenameSubject {
  const RenameSubject(this._repository);

  final SubjectsRepository _repository;

  Future<void> call({required String id, required String name}) {
    final error = NotesValidators.subjectName(name);
    if (error != null) throw ValidationFailure(error);
    return _repository.renameSubject(id: id, name: name.trim());
  }
}
