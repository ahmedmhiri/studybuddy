import 'package:equatable/equatable.dart';

import '../../domain/entities/quiz_question.dart';

enum QuizStatus { idle, loading, ready, failure }

class QuizState extends Equatable {
  const QuizState({
    this.status = QuizStatus.idle,
    this.questions = const [],
    this.index = 0,
    this.selected,
    this.score = 0,
    this.finished = false,
    this.errorMessage,
  });

  final QuizStatus status;
  final List<QuizQuestion> questions;
  final int index;

  /// The option the user picked for the current question (`null` = not yet).
  final int? selected;
  final int score;
  final bool finished;
  final String? errorMessage;

  QuizQuestion? get current =>
      questions.isEmpty || index >= questions.length ? null : questions[index];

  bool get answered => selected != null;

  QuizState copyWith({
    QuizStatus? status,
    List<QuizQuestion>? questions,
    int? index,
    int? selected,
    bool clearSelected = false,
    int? score,
    bool? finished,
    String? errorMessage,
  }) => QuizState(
    status: status ?? this.status,
    questions: questions ?? this.questions,
    index: index ?? this.index,
    selected: clearSelected ? null : (selected ?? this.selected),
    score: score ?? this.score,
    finished: finished ?? this.finished,
    errorMessage: errorMessage,
  );

  @override
  List<Object?> get props => [
    status,
    questions,
    index,
    selected,
    score,
    finished,
    errorMessage,
  ];
}
