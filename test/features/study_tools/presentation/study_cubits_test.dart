import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/study_tools/domain/entities/flashcard.dart';
import 'package:studybuddy/features/study_tools/domain/entities/quiz_question.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_flashcards.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_quiz.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/summarize_note.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_state.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/quiz_state.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_state.dart';
import 'package:studybuddy/features/subjects/domain/entities/note.dart';

class MockSummarizeNote extends Mock implements SummarizeNote {}

class MockGenerateQuiz extends Mock implements GenerateQuiz {}

class MockGenerateFlashcards extends Mock implements GenerateFlashcards {}

void main() {
  final note = Note(
    id: 'n1',
    subjectId: 's1',
    title: 'Limits',
    content: 'a' * 250,
    updatedAt: DateTime(2026, 1, 10),
  );

  group('SummaryCubit', () {
    late MockSummarizeNote summarize;
    setUp(() => summarize = MockSummarizeNote());

    blocTest<SummaryCubit, SummaryState>(
      'generate emits [loading, success] (AC3)',
      build: () {
        when(() => summarize(note)).thenAnswer((_) async => '- a\n- b\n- c');
        return SummaryCubit(note, summarize);
      },
      act: (c) => c.generate(),
      expect: () => [
        const SummaryState(status: SummaryStatus.loading),
        isA<SummaryState>()
            .having((s) => s.status, 'status', SummaryStatus.success)
            .having((s) => s.summary, 'summary', '- a\n- b\n- c')
            .having((s) => s.summaryUpdatedAt, 'date', isNotNull),
      ],
    );

    blocTest<SummaryCubit, SummaryState>(
      'generate emits [loading, failure] when the AI fails (AC11)',
      build: () {
        when(
          () => summarize(note),
        ).thenThrow(const AiFailure("AI couldn't generate this. Try again."));
        return SummaryCubit(note, summarize);
      },
      act: (c) => c.generate(),
      expect: () => const [
        SummaryState(status: SummaryStatus.loading),
        SummaryState(
          status: SummaryStatus.failure,
          errorMessage: "AI couldn't generate this. Try again.",
        ),
      ],
    );

    test('a saved summary is shown immediately (AC4)', () {
      final saved = Note(
        id: 'n1',
        subjectId: 's1',
        title: 'T',
        content: 'a' * 250,
        summary: '- x',
        summaryUpdatedAt: DateTime(2026, 1, 11),
        updatedAt: DateTime(2026, 1, 10),
      );
      final state = SummaryCubit(saved, summarize).state;
      expect(state.status, SummaryStatus.success);
      expect(state.summary, '- x');
      expect(state.noteChanged, isFalse);
    });

    test('flags a note edited after its summary (AC5)', () {
      final stale = Note(
        id: 'n1',
        subjectId: 's1',
        title: 'T',
        content: 'a' * 250,
        summary: '- x',
        summaryUpdatedAt: DateTime(2026, 1, 9),
        updatedAt: DateTime(2026, 1, 10),
      );
      expect(SummaryCubit(stale, summarize).state.noteChanged, isTrue);
    });
  });

  group('QuizCubit', () {
    late MockGenerateQuiz generateQuiz;
    final questions = [
      for (var i = 0; i < 5; i++)
        QuizQuestion(
          question: 'Q$i',
          options: const ['a', 'b', 'c', 'd'],
          correctIndex: 1,
          explanation: 'e$i',
        ),
    ];

    setUp(() => generateQuiz = MockGenerateQuiz());

    Future<QuizCubit> ready() async {
      when(() => generateQuiz(note)).thenAnswer((_) async => questions);
      final cubit = QuizCubit(note, generateQuiz);
      await cubit.generate();
      return cubit;
    }

    test('generate loads 5 questions (AC6)', () async {
      final cubit = await ready();
      expect(cubit.state.status, QuizStatus.ready);
      expect(cubit.state.questions, hasLength(5));
    });

    test('generate failure shows the error state (AC11)', () async {
      when(() => generateQuiz(note)).thenThrow(const AiFailure('nope'));
      final cubit = QuizCubit(note, generateQuiz);
      await cubit.generate();
      expect(cubit.state.status, QuizStatus.failure);
      expect(cubit.state.errorMessage, 'nope');
    });

    test('a right answer scores, a wrong one does not (AC7)', () async {
      final cubit = await ready();
      cubit.select(1); // right
      expect(cubit.state.score, 1);
      cubit.next();
      cubit.select(0); // wrong
      expect(cubit.state.score, 1);
    });

    test('only the first answer to a question counts', () async {
      final cubit = await ready();
      cubit.select(0);
      cubit.select(1);
      expect(cubit.state.selected, 0);
      expect(cubit.state.score, 0);
    });

    test('next does nothing before answering', () async {
      final cubit = await ready();
      cubit.next();
      expect(cubit.state.index, 0);
    });

    test('final score is x/5 and the quiz finishes (AC8)', () async {
      final cubit = await ready();
      for (var i = 0; i < 5; i++) {
        cubit.select(i < 3 ? 1 : 0); // 3 right, 2 wrong
        cubit.next();
      }
      expect(cubit.state.finished, isTrue);
      expect(cubit.state.score, 3);
    });

    test('retrySame keeps the questions and resets the score', () async {
      final cubit = await ready();
      for (var i = 0; i < 5; i++) {
        cubit.select(1);
        cubit.next();
      }
      cubit.retrySame();
      expect(cubit.state.finished, isFalse);
      expect(cubit.state.score, 0);
      expect(cubit.state.index, 0);
      expect(cubit.state.questions, questions);
    });

    test('newQuiz asks the model again', () async {
      final cubit = await ready();
      await cubit.newQuiz();
      verify(() => generateQuiz(note)).called(2);
    });
  });

  group('FlashcardsCubit', () {
    late MockGenerateFlashcards generate;
    final cards = [
      for (var i = 0; i < 8; i++) Flashcard(front: 'Q$i', back: 'A$i'),
    ];

    setUp(() => generate = MockGenerateFlashcards());

    Future<FlashcardsCubit> ready() async {
      when(() => generate(note)).thenAnswer((_) async => cards);
      final cubit = FlashcardsCubit(note, generate);
      await cubit.generate();
      return cubit;
    }

    test('generate loads 8 cards (AC9)', () async {
      final cubit = await ready();
      expect(cubit.state.status, FlashcardsStatus.ready);
      expect(cubit.state.cards, hasLength(8));
    });

    test('flip toggles and moving to another card resets it (AC10)', () async {
      final cubit = await ready();
      cubit.flip();
      expect(cubit.state.flipped, isTrue);
      cubit.goTo(2);
      expect(cubit.state.index, 2);
      expect(cubit.state.flipped, isFalse);
    });

    test('goTo ignores out-of-range indexes', () async {
      final cubit = await ready();
      cubit.goTo(-1);
      cubit.goTo(8);
      expect(cubit.state.index, 0);
    });

    test('generate failure shows the error state (AC11)', () async {
      when(() => generate(note)).thenThrow(const AiFailure('nope'));
      final cubit = FlashcardsCubit(note, generate);
      await cubit.generate();
      expect(cubit.state.status, FlashcardsStatus.failure);
    });
  });
}
