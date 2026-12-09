import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/auth/domain/entities/app_user.dart';
import 'package:studybuddy/features/auth/domain/repositories/auth_repository.dart';
import 'package:studybuddy/features/auth/domain/usecases/get_current_user.dart';
import 'package:studybuddy/features/subjects/domain/entities/note.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy/features/subjects/domain/repositories/notes_repository.dart';
import 'package:studybuddy/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:studybuddy/features/subjects/domain/usecases/count_subject_notes.dart';
import 'package:studybuddy/features/subjects/domain/usecases/get_note.dart';
import 'package:studybuddy/features/subjects/domain/usecases/watch_notes.dart';
import 'package:studybuddy/features/subjects/domain/usecases/watch_subjects.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockSubjectsRepository extends Mock implements SubjectsRepository {}

class MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  const failure = NetworkFailure('offline');
  late MockAuthRepository auth;
  late MockSubjectsRepository subjects;
  late MockNotesRepository notes;

  setUp(() {
    auth = MockAuthRepository();
    subjects = MockSubjectsRepository();
    notes = MockNotesRepository();
  });

  group('GetCurrentUser', () {
    test('returns the signed-in user', () {
      const user = AppUser(id: 'u', email: 'a@b.co', displayName: 'Ada');
      when(() => auth.currentUser).thenReturn(user);
      expect(GetCurrentUser(auth)(), user);
    });

    test('returns null when nobody is signed in', () {
      when(() => auth.currentUser).thenReturn(null);
      expect(GetCurrentUser(auth)(), isNull);
    });
  });

  group('WatchSubjects', () {
    test('forwards the repository list', () {
      final list = [
        Subject(
          id: 's',
          name: 'Math',
          colorValue: 1,
          createdAt: DateTime(2026),
        ),
      ];
      when(subjects.watchSubjects).thenAnswer((_) => Stream.value(list));
      expect(WatchSubjects(subjects)(), emits(list));
    });

    test('forwards a repository failure', () {
      when(subjects.watchSubjects).thenAnswer((_) => Stream.error(failure));
      expect(WatchSubjects(subjects)(), emitsError(failure));
    });
  });

  group('WatchNotes', () {
    test('forwards the notes of the subject', () {
      when(() => notes.watchNotes('s'))
          .thenAnswer((_) => Stream.value(const <Note>[]));
      expect(WatchNotes(notes)('s'), emits(isEmpty));
    });

    test('forwards a repository failure', () {
      when(() => notes.watchNotes('s'))
          .thenAnswer((_) => Stream.error(failure));
      expect(WatchNotes(notes)('s'), emitsError(failure));
    });
  });

  group('GetNote', () {
    test('returns the note', () async {
      final note = Note(
        id: 'n',
        subjectId: 's',
        title: 't',
        content: 'c',
        updatedAt: DateTime(2026),
      );
      when(() => notes.getNote(subjectId: 's', noteId: 'n'))
          .thenAnswer((_) async => note);
      expect(await GetNote(notes)(subjectId: 's', noteId: 'n'), note);
    });

    test('propagates failures', () {
      when(() => notes.getNote(subjectId: 's', noteId: 'n'))
          .thenAnswer((_) async => throw failure);
      expect(GetNote(notes)(subjectId: 's', noteId: 'n'), throwsA(failure));
    });
  });

  group('CountSubjectNotes', () {
    test('returns the count', () async {
      when(() => subjects.countNotes('s')).thenAnswer((_) async => 3);
      expect(await CountSubjectNotes(subjects)('s'), 3);
    });

    test('propagates failures', () {
      when(() => subjects.countNotes('s'))
          .thenAnswer((_) async => throw failure);
      expect(CountSubjectNotes(subjects)('s'), throwsA(failure));
    });
  });
}
