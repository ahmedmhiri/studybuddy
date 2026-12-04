/// Gemini configuration for Firebase AI Logic.
///
/// The model id comes from the Firebase AI Logic "models" page
/// (https://firebase.google.com/docs/ai-logic/models), checked 2026-12-04:
/// `gemini-3.5-flash-lite` is listed as Stable, not deprecated. Models are
/// retired often: re-check that page before shipping or when calls start
/// failing with "model not found". Never copy a model name from memory.
class AiConfig {
  const AiConfig._();

  static const String modelName = 'gemini-3.5-flash-lite';

  /// A note shorter than this cannot be sent to the AI tools (spec F3 AC2).
  static const int minNoteLength = 200;

  static const int quizSize = 5;
  static const int quizOptions = 4;
  static const int flashcardCount = 8;
}
