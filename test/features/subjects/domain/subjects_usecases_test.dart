import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/subjects/domain/repositories/notes_repository.dart';
import 'package:studybuddy/features/subjects/domain/repositories/subjects_repository.dart';
import 'package:studybuddy/features/subjects/domain/usecases/create_note.dart';
import 'package:studybuddy/features/subjects/domain/usecases/create_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/delete_note.dart';
import 'package:studybuddy/features/subjects/domain/usecases/delete_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/rename_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/update_note.dart';
import 'package:studybuddy/features/subjects/domain/validators/notes_validators.dart';

class MockSubjectsRepository extends Mock implements SubjectsRepository {}

class MockNotesRepository extends Mock implements NotesRepository {}

void main() {
  late MockSubjectsRepository subjects;
  late MockNotesRepository notes;

  setUp(() {
    subjects = MockSubjectsRepository();
    notes = MockNotesRepository();
  });

  group('NotesValidators', () {
    test('subject name is 1-40 chars after trimming', () {
      expect(NotesValidators.subjectName('  '), isNotNull);
      expect(NotesValidators.subjectName('a'), isNull);
      expect(NotesValidators.subjectName('a' * 40), isNull);
      expect(NotesValidators.subjectName('a' * 41), isNotNull);
    });

    test('note title is 1-80 chars after trimming', () {
      expect(NotesValidators.noteTitle(''), isNotNull);
      expect(NotesValidators.noteTitle('a' * 80), isNull);
      expect(NotesValidators.noteTitle('a' * 81), isNotNull);
    });

    test('note content is at most 20 000 chars', () {
      expect(NotesValidators.noteContent('a' * 20000), isNull);
      expect(NotesValidators.noteContent('a' * 20001), isNotNull);
    });
  });

  group('CreateSubject', () {
    test('trims the name and delegates', () async {
      when(() => subjects.createSubject(name: 'Maths', colorValue: 1))
          .thenAnswer((_) async {});
      await CreateSubject(subjects)(name: ' Maths ', colorValue: 1);
      verify(() => subjects.createSubject(name: 'Maths', colorValue: 1))
          .called(1);
    });

    test('rejects an empty name without calling the repository', () {
      expect(
        () => CreateSubject(subjects)(name: ' ', colorValue: 1),
        throwsA(isA<ValidationFailure>()),
      );
      verifyNever(
        () => subjects.createSubject(
          name: any(named: 'name'),
          colorValue: any(named: 'colorValue'),
        ),
      );
    });

    test('propagates repository failures', () {
      when(() => subjects.createSubject(name: 'Maths', colorValue: 1))
          .thenThrow(const NetworkFailure('No connection. Try again.'));
      expect(
        () => CreateSubject(subjects)(name: 'Maths', colorValue: 1),
        throwsA(isA<NetworkFailure>()),
      );
    });
  });

  group('RenameSubject', () {
    test('trims the name and delegates', () async {
      when(() => subjects.renameSubject(id: 's1', name: 'Physics'))
          .thenAnswer((_) async {});
      await RenameSubject(subjects)(id: 's1', name: ' Physics ');
      verify(() => subjects.renameSubject(id: 's1', name: 'Physics')).called(1);
    });

    test('rejects an invalid name', () {
      expect(
        () => RenameSubject(subjects)(id: 's1', name: 'a' * 41),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });

  group('DeleteSubject', () {
    test('delegates', () async {
      when(() => subjects.deleteSubject('s1')).thenAnswer((_) async {});
      await DeleteSubject(subjects)('s1');
      verify(() => subjects.deleteSubject('s1')).called(1);
    });

    test('propagates failures', () {
      when(() => subjects.deleteSubject('s1'))
          .thenThrow(const NetworkFailure('No connection. Try again.'));
      expect(
        () => DeleteSubject(subjects)('s1'),
        throwsA(isA<NetworkFailure>()),
      );
    });
  });

  group('CreateNote', () {
    test('trims the title and delegates', () async {
      when(() => notes.createNote(subjectId: 's1', title: 'T', content: 'c'))
          .thenAnswer((_) async {});
      await CreateNote(notes)(subjectId: 's1', title: ' T ', content: 'c');
      verify(() => notes.createNote(subjectId: 's1', title: 'T', content: 'c'))
          .called(1);
    });

    test('rejects an empty title', () {
      expect(
        () => CreateNote(notes)(subjectId: 's1', title: '', content: 'c'),
        throwsA(isA<ValidationFailure>()),
      );
    });

    test('rejects content over the limit', () {
      expect(
        () => CreateNote(notes)(
          subjectId: 's1',
          title: 'T',
          content: 'a' * 20001,
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });

  group('UpdateNote', () {
    test('delegates with the trimmed title', () async {
      when(
        () => notes.updateNote(
          subjectId: 's1',
          noteId: 'n1',
          title: 'T',
          content: 'c',
        ),
      ).thenAnswer((_) async {});
      await UpdateNote(notes)(
        subjectId: 's1',
        noteId: 'n1',
        title: ' T ',
        content: 'c',
      );
      verify(
        () => notes.updateNote(
          subjectId: 's1',
          noteId: 'n1',
          title: 'T',
          content: 'c',
        ),
      ).called(1);
    });

    test('rejects an invalid title', () {
      expect(
        () => UpdateNote(notes)(
          subjectId: 's1',
          noteId: 'n1',
          title: ' ',
          content: 'c',
        ),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });

  group('DeleteNote', () {
    test('delegates', () async {
      when(() => notes.deleteNote(subjectId: 's1', noteId: 'n1'))
          .thenAnswer((_) async {});
      await DeleteNote(notes)(subjectId: 's1', noteId: 'n1');
      verify(() => notes.deleteNote(subjectId: 's1', noteId: 'n1')).called(1);
    });

    test('propagates failures', () {
      when(() => notes.deleteNote(subjectId: 's1', noteId: 'n1'))
          .thenThrow(const NotFoundFailure('This note was deleted'));
      expect(
        () => DeleteNote(notes)(subjectId: 's1', noteId: 'n1'),
        throwsA(isA<NotFoundFailure>()),
      );
    });
  });
}
