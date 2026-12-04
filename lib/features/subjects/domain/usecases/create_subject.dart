import '../../../../core/error/failure.dart';
import '../repositories/subjects_repository.dart';
import '../validators/notes_validators.dart';

class CreateSubject {
  const CreateSubject(this._repository);

  final SubjectsRepository _repository;

  Future<void> call({required String name, required int colorValue}) {
    final error = NotesValidators.subjectName(name);
    if (error != null) throw ValidationFailure(error);
    return _repository.createSubject(name: name.trim(), colorValue: colorValue);
  }
}
