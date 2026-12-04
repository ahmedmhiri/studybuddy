import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/core/error/failure.dart';
import 'package:studybuddy/features/study_tools/data/study_ai_parser.dart';
import 'package:studybuddy/features/study_tools/domain/entities/flashcard.dart';
import 'package:studybuddy/features/study_tools/domain/entities/quiz_question.dart';
import 'package:studybuddy/features/study_tools/domain/repositories/study_ai_repository.dart';
import 'package:studybuddy/features/study_tools/domain/summary_bullets.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_flashcards.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/generate_quiz.dart';
import 'package:studybuddy/features/study_tools/domain/usecases/summarize_note.dart';
import 'package:studybuddy/features/subjects/domain/entities/note.dart';
import 'package:studybuddy/features/subjects/domain/repositories/notes_repository.dart';

class MockAi extends Mock implements StudyAiRepository {}

class MockNotes extends Mock implements NotesRepository {}

Note _note(String content) => Note(
  id: 'n1',
  subjectId: 's1',
  title: 'Limits',
  content: content,
  updatedAt: DateTime(2026),
);

final longNote = _note('a' * 250);
final shortNote = _note('too short');

Map<String, dynamic> _question([int correct = 1, int options = 4]) => {
  'question': 'What is a limit?',
  'options': List.generate(options, (i) => 'Option $i'),
  'correctIndex': correct,
  'explanation': 'Because.',
};

String _quizJson({int count = 5, int correct = 1, int options = 4}) =>
    jsonEncode({
      'questions': List.generate(count, (_) => _question(correct, options)),
    });

String _cardsJson({int count = 8}) => jsonEncode({
  'cards': List.generate(count, (i) => {'front': 'Q$i', 'back': 'A$i'}),
});

void main() {
  setUpAll(() => registerFallbackValue(longNote));

  group('StudyAiParser.parseQuiz', () {
    test('valid JSON gives 5 questions', () {
      final quiz = StudyAiParser.parseQuiz(_quizJson());
      expect(quiz, hasLength(5));
      expect(quiz.first.options, hasLength(4));
      expect(quiz.first.correctIndex, 1);
    });

    test('accepts JSON wrapped in a code fence', () {
      final quiz = StudyAiParser.parseQuiz('```json\n${_quizJson()}\n```');
      expect(quiz, hasLength(5));
    });

    test('rejects invalid JSON', () {
      expect(
        () => StudyAiParser.parseQuiz('not json'),
        throwsA(isA<AiFailure>()),
      );
    });

    test('rejects a wrong question count', () {
      expect(
        () => StudyAiParser.parseQuiz(_quizJson(count: 4)),
        throwsA(isA<AiFailure>()),
      );
    });

    test('rejects a wrong option count', () {
      expect(
        () => StudyAiParser.parseQuiz(_quizJson(options: 3)),
        throwsA(isA<AiFailure>()),
      );
    });

    test('rejects an out-of-range correctIndex', () {
      expect(
        () => StudyAiParser.parseQuiz(_quizJson(correct: 4)),
        throwsA(isA<AiFailure>()),
      );
    });
  });

  group('StudyAiParser.parseFlashcards', () {
    test('valid JSON gives 8 cards', () {
      expect(StudyAiParser.parseFlashcards(_cardsJson()), hasLength(8));
    });

    test('rejects the wrong count and empty text', () {
      expect(
        () => StudyAiParser.parseFlashcards(_cardsJson(count: 7)),
        throwsA(isA<AiFailure>()),
      );
      final blank = jsonEncode({
        'cards': List.generate(8, (_) => {'front': ' ', 'back': 'x'}),
      });
      expect(
        () => StudyAiParser.parseFlashcards(blank),
        throwsA(isA<AiFailure>()),
      );
    });
  });

  test('summaryBullets strips markers and blank lines', () {
    expect(summaryBullets('- one\n\n* two\n• three'), ['one', 'two', 'three']);
  });

  group('SummarizeNote', () {
    late MockAi ai;
    late MockNotes notes;
    setUp(() {
      ai = MockAi();
      notes = MockNotes();
    });

    test('generates the summary and saves it on the note', () async {
      when(() => ai.summarize(longNote))
          .thenAnswer((_) async => '- a\n- b\n- c');
      when(
        () => notes.updateSummary(
          subjectId: 's1',
          noteId: 'n1',
          summary: '- a\n- b\n- c',
        ),
      ).thenAnswer((_) async {});

      final result = await SummarizeNote(ai, notes)(longNote);

      expect(result, '- a\n- b\n- c');
      verify(
        () => notes.updateSummary(
          subjectId: 's1',
          noteId: 'n1',
          summary: '- a\n- b\n- c',
        ),
      ).called(1);
    });

    test('propagates AiFailure and saves nothing', () async {
      when(() => ai.summarize(longNote))
          .thenThrow(const AiFailure('AI is busy right now. Try again later.'));
      await expectLater(
        SummarizeNote(ai, notes)(longNote),
        throwsA(isA<AiFailure>()),
      );
      verifyNever(
        () => notes.updateSummary(
          subjectId: any(named: 'subjectId'),
          noteId: any(named: 'noteId'),
          summary: any(named: 'summary'),
        ),
      );
    });

    test('rejects a note shorter than 200 characters without calling AI', () {
      expect(
        () => SummarizeNote(ai, notes)(shortNote),
        throwsA(isA<ValidationFailure>()),
      );
      verifyNever(() => ai.summarize(any()));
    });
  });

  group('GenerateQuiz', () {
    final questions = [
      const QuizQuestion(
        question: 'q',
        options: ['a', 'b', 'c', 'd'],
        correctIndex: 0,
        explanation: 'e',
      ),
    ];

    test('returns the questions', () async {
      final ai = MockAi();
      when(() => ai.generateQuiz(longNote)).thenAnswer((_) async => questions);
      expect(await GenerateQuiz(ai)(longNote), questions);
    });

    test('propagates AiFailure', () {
      final ai = MockAi();
      when(() => ai.generateQuiz(longNote)).thenThrow(const AiFailure('x'));
      expect(() => GenerateQuiz(ai)(longNote), throwsA(isA<AiFailure>()));
    });

    test('rejects a short note', () {
      expect(
        () => GenerateQuiz(MockAi())(shortNote),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });

  group('GenerateFlashcards', () {
    const cards = [Flashcard(front: 'f', back: 'b')];

    test('returns the cards', () async {
      final ai = MockAi();
      when(() => ai.generateFlashcards(longNote))
          .thenAnswer((_) async => cards);
      expect(await GenerateFlashcards(ai)(longNote), cards);
    });

    test('propagates AiFailure', () {
      final ai = MockAi();
      when(() => ai.generateFlashcards(longNote))
          .thenThrow(const AiFailure('x'));
      expect(() => GenerateFlashcards(ai)(longNote), throwsA(isA<AiFailure>()));
    });

    test('rejects a short note', () {
      expect(
        () => GenerateFlashcards(MockAi())(shortNote),
        throwsA(isA<ValidationFailure>()),
      );
    });
  });
}
