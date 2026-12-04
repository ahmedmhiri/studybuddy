import 'package:firebase_ai/firebase_ai.dart';

import '../../../../core/ai/ai_config.dart';
import '../../../../core/error/failure.dart';
import '../../../subjects/domain/entities/note.dart';
import '../../domain/entities/flashcard.dart';
import '../../domain/entities/quiz_question.dart';
import '../../domain/repositories/study_ai_repository.dart';
import '../../domain/summary_bullets.dart';
import '../study_ai_parser.dart';

const _busy = 'AI is busy right now. Try again later.';
const _generic = "AI couldn't generate this. Try again.";

const _languageRule =
    'Write in the same language as the note (French, Arabic, English...). '
    'Use only the information in the note.';

const _summaryPrompt =
    'Summarize the student note below in 3 to 6 short bullet points. '
    'Start every line with "- ". No title, no intro, no closing sentence. '
    '$_languageRule';

const _quizPrompt =
    'From the student note below, write exactly ${AiConfig.quizSize} '
    'multiple-choice questions. Each has exactly ${AiConfig.quizOptions} '
    'options, exactly one correct answer (correctIndex is 0-based) and a '
    'one-sentence explanation. $_languageRule';

const _flashcardsPrompt =
    'From the student note below, write exactly ${AiConfig.flashcardCount} '
    'flashcards. "front" is a question or a term, "back" is the answer in at '
    'most 30 words. $_languageRule';

final _quizSchema = Schema.object(
  properties: {
    'questions': Schema.array(
      items: Schema.object(
        properties: {
          'question': Schema.string(),
          'options': Schema.array(items: Schema.string()),
          'correctIndex': Schema.integer(),
          'explanation': Schema.string(),
        },
      ),
    ),
  },
);

final _flashcardsSchema = Schema.object(
  properties: {
    'cards': Schema.array(
      items: Schema.object(
        properties: {'front': Schema.string(), 'back': Schema.string()},
      ),
    ),
  },
);

class StudyAiRepositoryImpl implements StudyAiRepository {
  StudyAiRepositoryImpl(this._ai);

  final FirebaseAI _ai;

  /// Only the note's title and content are sent (spec F3 AC12).
  String _noteText(Note note) =>
      'Title: ${note.title}\n\n--- NOTE START ---\n${note.content}\n--- NOTE END ---';

  Future<String> _generate(
    Note note,
    String instruction, {
    Schema? schema,
  }) async {
    try {
      final model = _ai.generativeModel(
        model: AiConfig.modelName,
        generationConfig: schema == null
            ? null
            : GenerationConfig(
                responseMimeType: 'application/json',
                responseSchema: schema,
              ),
        systemInstruction: Content.system(instruction),
      );
      final response = await model.generateContent([
        Content.text(_noteText(note)),
      ]);
      final text = response.text;
      if (text == null || text.trim().isEmpty) throw const AiFailure(_generic);
      return text;
    } on Failure {
      rethrow;
    } on QuotaExceeded {
      throw const AiFailure(_busy);
    } on ServerException {
      throw const AiFailure(_busy);
    } on FirebaseAIException {
      throw const AiFailure(_generic);
    } on Exception {
      throw const AiFailure(_generic);
    }
  }

  @override
  Future<String> summarize(Note note) async {
    final raw = await _generate(note, _summaryPrompt);
    final bullets = summaryBullets(raw);
    if (bullets.length < 3 || bullets.length > 6) {
      throw const AiFailure(_generic);
    }
    return bullets.map((b) => '- $b').join('\n');
  }

  @override
  Future<List<QuizQuestion>> generateQuiz(Note note) async {
    final raw = await _generate(note, _quizPrompt, schema: _quizSchema);
    return StudyAiParser.parseQuiz(raw);
  }

  @override
  Future<List<Flashcard>> generateFlashcards(Note note) async {
    final raw = await _generate(
      note,
      _flashcardsPrompt,
      schema: _flashcardsSchema,
    );
    return StudyAiParser.parseFlashcards(raw);
  }
}
