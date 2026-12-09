import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/subjects/domain/entities/note.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/count_subject_notes.dart';
import 'package:studybuddy/features/subjects/domain/usecases/create_note.dart';
import 'package:studybuddy/features/subjects/domain/usecases/create_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/delete_note.dart';
import 'package:studybuddy/features/subjects/domain/usecases/delete_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/get_note.dart';
import 'package:studybuddy/features/subjects/domain/usecases/rename_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/update_note.dart';
import 'package:studybuddy/features/subjects/domain/usecases/watch_notes.dart';
import 'package:studybuddy/features/subjects/domain/usecases/watch_subjects.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/note_editor_cubit.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/note_editor_state.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/notes_cubit.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/notes_state.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_state.dart';

class MockWatchSubjects extends Mock implements WatchSubjects {}

class MockCreateSubject extends Mock implements CreateSubject {}

class MockRenameSubject extends Mock implements RenameSubject {}

class MockDeleteSubject extends Mock implements DeleteSubject {}

class MockCountSubjectNotes extends Mock implements CountSubjectNotes {}

class MockWatchNotes extends Mock implements WatchNotes {}

class MockGetNote extends Mock implements GetNote {}

class MockCreateNote extends Mock implements CreateNote {}

class MockUpdateNote extends Mock implements UpdateNote {}

class MockDeleteNote extends Mock implements DeleteNote {}

void main() {
  final subject = Subject(
    id: 's1',
    name: 'Maths',
    colorValue: 1,
    createdAt: DateTime(2026),
  );
  final note = Note(
    id: 'n1',
    subjectId: 's1',
    title: 'Limits',
    content: 'Body',
    updatedAt: DateTime(2026),
  );

  group('SubjectsCubit', () {
    late MockWatchSubjects watch;
    late MockCreateSubject create;
    late MockRenameSubject rename;
    late MockDeleteSubject delete;
    late MockCountSubjectNotes count;

    setUp(() {
      watch = MockWatchSubjects();
      create = MockCreateSubject();
      rename = MockRenameSubject();
      delete = MockDeleteSubject();
      count = MockCountSubjectNotes();
    });

    SubjectsCubit build() =>
        SubjectsCubit(watch, create, rename, delete, count);

    blocTest<SubjectsCubit, SubjectsState>(
      'start emits [loading, success] when the stream emits (AC2/AC3)',
      build: () {
        when(() => watch()).thenAnswer((_) => Stream.value([subject]));
        return build();
      },
      act: (c) => c.start(),
      expect: () => [
        const SubjectsState(),
        SubjectsState(status: SubjectsStatus.success, subjects: [subject]),
      ],
    );

    blocTest<SubjectsCubit, SubjectsState>(
      'start emits failure when the stream errors',
      build: () {
        when(() => watch()).thenAnswer(
          (_) =>
              Stream.error(const NetworkFailure('No connection. Try again.')),
        );
        return build();
      },
      act: (c) => c.start(),
      expect: () => const [
        SubjectsState(),
        SubjectsState(
          status: SubjectsStatus.failure,
          errorMessage: 'No connection. Try again.',
        ),
      ],
    );

    blocTest<SubjectsCubit, SubjectsState>(
      'create failure surfaces an action error',
      build: () {
        when(
          () => create(name: 'x', colorValue: 1),
        ).thenThrow(const NetworkFailure('Something went wrong. Try again.'));
        return build();
      },
      act: (c) => c.create(name: 'x', colorValue: 1),
      expect: () => const [
        SubjectsState(actionError: 'Something went wrong. Try again.'),
      ],
    );

    blocTest<SubjectsCubit, SubjectsState>(
      'create success emits nothing (the live stream updates the list)',
      build: () {
        when(() => create(name: 'x', colorValue: 1)).thenAnswer((_) async {});
        return build();
      },
      act: (c) => c.create(name: 'x', colorValue: 1),
      expect: () => <SubjectsState>[],
    );

    test('noteCount returns null when counting fails', () async {
      when(() => count('s1')).thenThrow(const NetworkFailure('offline'));
      expect(await build().noteCount('s1'), isNull);
    });
  });

  group('NotesCubit', () {
    late MockWatchNotes watchNotes;
    late MockWatchSubjects watchSubjects;

    setUp(() {
      watchNotes = MockWatchNotes();
      watchSubjects = MockWatchSubjects();
      when(() => watchSubjects()).thenAnswer((_) => Stream.value([subject]));
    });

    blocTest<NotesCubit, NotesState>(
      'start loads notes and the subject name (AC6)',
      build: () {
        when(() => watchNotes('s1')).thenAnswer((_) => Stream.value([note]));
        return NotesCubit('s1', watchNotes, watchSubjects);
      },
      act: (c) => c.start(),
      wait: const Duration(milliseconds: 20),
      verify: (c) {
        expect(c.state.status, NotesStatus.success);
        expect(c.state.notes, [note]);
        expect(c.state.subjectName, 'Maths');
      },
    );

    blocTest<NotesCubit, NotesState>(
      'start emits failure when the notes stream errors',
      build: () {
        when(() => watchNotes('s1')).thenAnswer(
          (_) =>
              Stream.error(const NetworkFailure('No connection. Try again.')),
        );
        return NotesCubit('s1', watchNotes, watchSubjects);
      },
      act: (c) => c.start(),
      wait: const Duration(milliseconds: 20),
      verify: (c) {
        expect(c.state.status, NotesStatus.failure);
        expect(c.state.errorMessage, 'No connection. Try again.');
      },
    );
  });

  group('NoteEditorCubit', () {
    late MockGetNote getNote;
    late MockCreateNote createNote;
    late MockUpdateNote updateNote;
    late MockDeleteNote deleteNote;

    setUp(() {
      getNote = MockGetNote();
      createNote = MockCreateNote();
      updateNote = MockUpdateNote();
      deleteNote = MockDeleteNote();
    });

    NoteEditorCubit build({String? noteId}) => NoteEditorCubit(
      's1',
      noteId,
      getNote,
      createNote,
      updateNote,
      deleteNote,
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'save on a new note emits [saving, saved] (AC10)',
      build: () {
        when(() => createNote(subjectId: 's1', title: 'T', content: 'c'))
            .thenAnswer((_) async {});
        return build();
      },
      act: (c) => c.save(title: 'T', content: 'c'),
      expect: () => const [
        NoteEditorState(status: NoteEditorStatus.saving),
        NoteEditorState(status: NoteEditorStatus.saved),
      ],
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'save with an empty title shows a field error and makes no call (AC9)',
      build: build,
      act: (c) => c.save(title: '', content: 'c'),
      verify: (_) => verifyNever(
        () => createNote(
          subjectId: any(named: 'subjectId'),
          title: any(named: 'title'),
          content: any(named: 'content'),
        ),
      ),
      expect: () => [
        isA<NoteEditorState>().having(
          (s) => s.titleError,
          'titleError',
          isNotNull,
        ),
      ],
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'save emits failure when the repository fails',
      build: () {
        when(
          () => createNote(subjectId: 's1', title: 'T', content: 'c'),
        ).thenThrow(const NetworkFailure('Something went wrong. Try again.'));
        return build();
      },
      act: (c) => c.save(title: 'T', content: 'c'),
      expect: () => const [
        NoteEditorState(status: NoteEditorStatus.saving),
        NoteEditorState(
          status: NoteEditorStatus.failure,
          errorMessage: 'Something went wrong. Try again.',
        ),
      ],
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'load then edit marks dirty; reverting clears it (AC11)',
      build: () {
        when(() => getNote(subjectId: 's1', noteId: 'n1'))
            .thenAnswer((_) async => note);
        return build(noteId: 'n1');
      },
      act: (c) async {
        await c.load();
        c.changed(title: 'Limits!', content: 'Body');
        c.changed(title: 'Limits', content: 'Body');
      },
      skip: 2,
      expect: () => [
        isA<NoteEditorState>().having((s) => s.isDirty, 'isDirty', true),
        isA<NoteEditorState>().having((s) => s.isDirty, 'isDirty', false),
      ],
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'load emits notFound when the note no longer exists',
      build: () {
        when(() => getNote(subjectId: 's1', noteId: 'n1'))
            .thenThrow(const NotFoundFailure('This note was deleted'));
        return build(noteId: 'n1');
      },
      act: (c) => c.load(),
      expect: () => const [
        NoteEditorState(status: NoteEditorStatus.loading),
        NoteEditorState(
          status: NoteEditorStatus.notFound,
          errorMessage: 'This note was deleted',
        ),
      ],
    );

    blocTest<NoteEditorCubit, NoteEditorState>(
      'delete emits [saving, deleted] (AC13)',
      build: () {
        when(() => getNote(subjectId: 's1', noteId: 'n1'))
            .thenAnswer((_) async => note);
        when(() => deleteNote(subjectId: 's1', noteId: 'n1'))
            .thenAnswer((_) async {});
        return build(noteId: 'n1');
      },
      act: (c) async {
        await c.load();
        await c.delete();
      },
      skip: 2,
      expect: () => [
        isA<NoteEditorState>().having(
          (s) => s.status,
          'status',
          NoteEditorStatus.saving,
        ),
        isA<NoteEditorState>().having(
          (s) => s.status,
          'status',
          NoteEditorStatus.deleted,
        ),
      ],
    );
  });
}
