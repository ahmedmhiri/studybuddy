import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/theme/app_theme.dart';
import 'package:studybuddy/features/subjects/domain/entities/subject.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/note_editor_cubit.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/note_editor_state.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/notes_cubit.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/notes_state.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_state.dart';
import 'package:studybuddy/features/subjects/presentation/pages/note_editor_page.dart';
import 'package:studybuddy/features/subjects/presentation/pages/subject_notes_page.dart';
import 'package:studybuddy/features/subjects/presentation/pages/subjects_page.dart';

class MockSubjectsCubit extends MockCubit<SubjectsState>
    implements SubjectsCubit {}

class MockNotesCubit extends MockCubit<NotesState> implements NotesCubit {}

class MockEditorCubit extends MockCubit<NoteEditorState>
    implements NoteEditorCubit {}

void main() {
  Future<void> pump<C extends StateStreamableSource<Object?>>(
    WidgetTester tester,
    C cubit,
    Widget child,
  ) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: BlocProvider<C>.value(value: cubit, child: child),
      ),
    );
  }

  final loading = find.byType(CircularProgressIndicator);

  testWidgets('subjects page shows loading and error', (tester) async {
    final cubit = MockSubjectsCubit();
    when(() => cubit.state).thenReturn(const SubjectsState());
    await pump<SubjectsCubit>(tester, cubit, const SubjectsView());
    expect(loading, findsOneWidget);

    when(() => cubit.state).thenReturn(
      const SubjectsState(status: SubjectsStatus.failure, errorMessage: 'boom'),
    );
    await pump<SubjectsCubit>(tester, cubit, const SubjectsView());
    expect(find.text('boom'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  Future<void> openDelete(WidgetTester tester, int? count) async {
    final cubit = MockSubjectsCubit();
    when(() => cubit.state).thenReturn(
      SubjectsState(
        status: SubjectsStatus.success,
        subjects: [
          Subject(
            id: 's',
            name: 'Math',
            colorValue: 0xFFFFFFFF,
            createdAt: DateTime(2026),
          ),
        ],
      ),
    );
    when(() => cubit.noteCount('s')).thenAnswer((_) async => count);
    await pump<SubjectsCubit>(tester, cubit, const SubjectsView());
    await tester.tap(find.byTooltip('Subject options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
  }

  testWidgets('delete confirmation shows the note count (AC5)', (tester) async {
    await openDelete(tester, 3);
    expect(find.text('Delete Math and its 3 notes?'), findsOneWidget);
  });

  testWidgets('delete confirmation gives no number when counting fails', (
    tester,
  ) async {
    await openDelete(tester, null);
    expect(find.text('Delete Math and all its notes?'), findsOneWidget);
  });

  testWidgets('notes page shows loading and error', (tester) async {
    final cubit = MockNotesCubit();
    when(() => cubit.state).thenReturn(const NotesState());
    await pump<NotesCubit>(
      tester,
      cubit,
      const SubjectNotesView(subjectId: 's'),
    );
    expect(loading, findsOneWidget);

    when(() => cubit.state).thenReturn(
      const NotesState(status: NotesStatus.failure, errorMessage: 'boom'),
    );
    await pump<NotesCubit>(
      tester,
      cubit,
      const SubjectNotesView(subjectId: 's'),
    );
    expect(find.text('boom'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('note editor shows loading and load error', (tester) async {
    final cubit = MockEditorCubit();
    when(() => cubit.noteId).thenReturn('n');
    when(() => cubit.state)
        .thenReturn(const NoteEditorState(status: NoteEditorStatus.loading));
    await pump<NoteEditorCubit>(tester, cubit, const NoteEditorView());
    expect(loading, findsOneWidget);

    when(() => cubit.state).thenReturn(
      const NoteEditorState(
        status: NoteEditorStatus.failure,
        errorMessage: 'boom',
      ),
    );
    await pump<NoteEditorCubit>(tester, cubit, const NoteEditorView());
    expect(find.text('boom'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });
}
