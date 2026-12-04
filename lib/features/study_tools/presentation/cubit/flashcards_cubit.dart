import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../subjects/domain/entities/note.dart';
import '../../domain/usecases/generate_flashcards.dart';
import 'flashcards_state.dart';

class FlashcardsCubit extends Cubit<FlashcardsState> {
  FlashcardsCubit(this._note, this._generateFlashcards)
    : super(const FlashcardsState());

  final Note _note;
  final GenerateFlashcards _generateFlashcards;

  Future<void> generate() async {
    if (state.status == FlashcardsStatus.loading) return;
    emit(const FlashcardsState(status: FlashcardsStatus.loading));
    try {
      final cards = await _generateFlashcards(_note);
      if (isClosed) return;
      emit(FlashcardsState(status: FlashcardsStatus.ready, cards: cards));
    } on Failure catch (failure) {
      if (isClosed) return;
      emit(
        FlashcardsState(
          status: FlashcardsStatus.failure,
          errorMessage: failure.message,
        ),
      );
    }
  }

  void flip() {
    if (state.status != FlashcardsStatus.ready) return;
    emit(
      FlashcardsState(
        status: state.status,
        cards: state.cards,
        index: state.index,
        flipped: !state.flipped,
      ),
    );
  }

  /// Shows card [index] face-up on its front (used by swipe and the arrows).
  void goTo(int index) {
    if (state.status != FlashcardsStatus.ready ||
        index < 0 ||
        index >= state.cards.length ||
        index == state.index) {
      return;
    }
    emit(
      FlashcardsState(status: state.status, cards: state.cards, index: index),
    );
  }
}
