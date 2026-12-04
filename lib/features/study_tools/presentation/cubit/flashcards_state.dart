import 'package:equatable/equatable.dart';

import '../../domain/entities/flashcard.dart';

enum FlashcardsStatus { idle, loading, ready, failure }

class FlashcardsState extends Equatable {
  const FlashcardsState({
    this.status = FlashcardsStatus.idle,
    this.cards = const [],
    this.index = 0,
    this.flipped = false,
    this.errorMessage,
  });

  final FlashcardsStatus status;
  final List<Flashcard> cards;
  final int index;
  final bool flipped;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, cards, index, flipped, errorMessage];
}
