import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/core/theme/app_theme.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_state.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_state.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/study_hub_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/study_hub_state.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_state.dart';
import 'package:studybuddy/features/study_tools/presentation/pages/study_hub_page.dart';
import 'package:studybuddy/features/study_tools/presentation/widgets/flashcards_tab.dart';
import 'package:studybuddy/features/study_tools/presentation/widgets/quiz_tab.dart';
import 'package:studybuddy/features/study_tools/presentation/widgets/summary_tab.dart';
import 'package:studybuddy/features/subjects/domain/entities/note.dart';
import 'package:studybuddy/features/subjects/domain/usecases/get_note.dart';

class MockGetNote extends Mock implements GetNote {}

class MockHubCubit extends MockCubit<StudyHubState> implements StudyHubCubit {}

class MockSummaryCubit extends MockCubit<SummaryState>
    implements SummaryCubit {}

class MockQuizCubit extends MockCubit<QuizState> implements QuizCubit {}

class MockFlashcardsCubit extends MockCubit<FlashcardsState>
    implements FlashcardsCubit {}

void main() {
  final note = Note(
    id: 'n',
    subjectId: 's',
    title: 't',
    content: 'c' * 200,
    updatedAt: DateTime(2026),
  );

  group('StudyHubCubit', () {
    late MockGetNote getNote;

    setUp(() => getNote = MockGetNote());

    void answer(Future<Note> Function() result) =>
        when(() => getNote(subjectId: 's', noteId: 'n'))
            .thenAnswer((_) => result());

    blocTest<StudyHubCubit, StudyHubState>(
      'load emits [loading, ready]',
      build: () {
        answer(() async => note);
        return StudyHubCubit('s', 'n', getNote);
      },
      act: (c) => c.load(),
      expect: () => [
        const StudyHubState(),
        StudyHubState(status: StudyHubStatus.ready, note: note),
      ],
    );

    blocTest<StudyHubCubit, StudyHubState>(
      'load emits notFound for a deleted note',
      build: () {
        answer(() async => throw const NotFoundFailure('gone'));
        return StudyHubCubit('s', 'n', getNote);
      },
      act: (c) => c.load(),
      expect: () => const [
        StudyHubState(),
        StudyHubState(status: StudyHubStatus.notFound, errorMessage: 'gone'),
      ],
    );

    blocTest<StudyHubCubit, StudyHubState>(
      'load emits failure on a repository error',
      build: () {
        answer(() async => throw const NetworkFailure('offline'));
        return StudyHubCubit('s', 'n', getNote);
      },
      act: (c) => c.load(),
      expect: () => const [
        StudyHubState(),
        StudyHubState(status: StudyHubStatus.failure, errorMessage: 'offline'),
      ],
    );
  });

  Future<void> pump<C extends StateStreamableSource<Object?>>(
    WidgetTester tester,
    C cubit,
    Widget child,
  ) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark,
      home: BlocProvider<C>.value(
        value: cubit,
        child: Scaffold(body: child),
      ),
    ),
  );

  void expectLoading() =>
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

  void expectError() {
    expect(find.text('boom'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  }

  testWidgets('hub shows loading, then the error with retry', (tester) async {
    final cubit = MockHubCubit();
    whenListen(
      cubit,
      const Stream<StudyHubState>.empty(),
      initialState: const StudyHubState(),
    );
    await pump<StudyHubCubit>(tester, cubit, const StudyHubView());
    expectLoading();

    final failed = MockHubCubit();
    whenListen(
      failed,
      const Stream<StudyHubState>.empty(),
      initialState: const StudyHubState(
        status: StudyHubStatus.failure,
        errorMessage: 'boom',
      ),
    );
    await tester.pumpWidget(const SizedBox());
    await pump<StudyHubCubit>(tester, failed, const StudyHubView());
    expectError();
  });

  testWidgets('summary tab shows loading and error', (tester) async {
    for (final state in const [
      SummaryState(status: SummaryStatus.loading),
      SummaryState(status: SummaryStatus.failure, errorMessage: 'boom'),
    ]) {
      final cubit = MockSummaryCubit();
      when(() => cubit.state).thenReturn(state);
      await tester.pumpWidget(const SizedBox());
      await pump<SummaryCubit>(tester, cubit, SummaryTab(note: note));
      state.status == SummaryStatus.loading ? expectLoading() : expectError();
    }
  });

  testWidgets('quiz tab shows loading and error', (tester) async {
    for (final state in const [
      QuizState(status: QuizStatus.loading),
      QuizState(status: QuizStatus.failure, errorMessage: 'boom'),
    ]) {
      final cubit = MockQuizCubit();
      when(() => cubit.state).thenReturn(state);
      await tester.pumpWidget(const SizedBox());
      await pump<QuizCubit>(tester, cubit, QuizTab(note: note));
      state.status == QuizStatus.loading ? expectLoading() : expectError();
    }
  });

  testWidgets('flashcards tab shows loading and error', (tester) async {
    for (final state in const [
      FlashcardsState(status: FlashcardsStatus.loading),
      FlashcardsState(status: FlashcardsStatus.failure, errorMessage: 'boom'),
    ]) {
      final cubit = MockFlashcardsCubit();
      when(() => cubit.state).thenReturn(state);
      await tester.pumpWidget(const SizedBox());
      await pump<FlashcardsCubit>(tester, cubit, FlashcardsTab(note: note));
      state.status == FlashcardsStatus.loading
          ? expectLoading()
          : expectError();
    }
  });
}
