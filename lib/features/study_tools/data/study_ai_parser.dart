import 'dart:convert';

import '../../../core/ai/ai_config.dart';
import '../../../core/error/failure.dart';
import '../domain/entities/flashcard.dart';
import '../domain/entities/quiz_question.dart';

const _genericError = "AI couldn't generate this. Try again.";

/// Pure-Dart parsing and validation of the model's JSON output.
/// Anything unexpected throws `AiFailure`: we never show a partial quiz.
class StudyAiParser {
  const StudyAiParser._();

  static List<QuizQuestion> parseQuiz(
    String raw, {
    int count = AiConfig.quizSize,
  }) {
    final items = _items(raw, 'questions', count);
    return [
      for (final item in items)
        () {
          final question = _text(item['question']);
          final options = item['options'];
          final correct = item['correctIndex'];
          final explanation = _text(item['explanation']);
          if (options is! List ||
              options.length != AiConfig.quizOptions ||
              correct is! int ||
              correct < 0 ||
              correct >= AiConfig.quizOptions) {
            throw const AiFailure(_genericError);
          }
          return QuizQuestion(
            question: question,
            options: [for (final o in options) _text(o)],
            correctIndex: correct,
            explanation: explanation,
          );
        }(),
    ];
  }

  static List<Flashcard> parseFlashcards(
    String raw, {
    int count = AiConfig.flashcardCount,
  }) {
    final items = _items(raw, 'cards', count);
    return [
      for (final item in items)
        Flashcard(front: _text(item['front']), back: _text(item['back'])),
    ];
  }

  static List<Map<String, dynamic>> _items(String raw, String key, int count) {
    final Object? decoded;
    try {
      decoded = jsonDecode(_stripFences(raw));
    } on FormatException {
      throw const AiFailure(_genericError);
    }
    final list = decoded is Map<String, dynamic> ? decoded[key] : null;
    if (list is! List || list.length != count) {
      throw const AiFailure(_genericError);
    }
    final items = <Map<String, dynamic>>[];
    for (final item in list) {
      if (item is! Map<String, dynamic>) throw const AiFailure(_genericError);
      items.add(item);
    }
    return items;
  }

  static String _text(Object? value) {
    if (value is! String || value.trim().isEmpty) {
      throw const AiFailure(_genericError);
    }
    return value.trim();
  }

  static String _stripFences(String raw) {
    var text = raw.trim();
    if (text.startsWith('```')) {
      text = text.replaceFirst(RegExp(r'^```[a-zA-Z]*\s*'), '');
      text = text.replaceFirst(RegExp(r'\s*```$'), '');
    }
    return text;
  }
}
