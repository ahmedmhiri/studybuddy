import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/features/study_tools/domain/entities/flashcard.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/flashcards_state.dart';
import 'package:studybuddy/features/study_tools/presentation/widgets/flashcards_tab.dart';
import 'package:studybuddy/features/subjects/domain/entities/note.dart';

class MockFlashcardsCubit extends MockCubit<FlashcardsState>
    implements FlashcardsCubit {}

void main() {
  testWidgets('reopening the deck shows the card the counter points at', (
    tester,
  ) async {
    final cubit = MockFlashcardsCubit();
    when(() => cubit.state).thenReturn(
      const FlashcardsState(
        status: FlashcardsStatus.ready,
        cards: [
          Flashcard(front: 'first', back: 'a'),
          Flashcard(front: 'second', back: 'b'),
        ],
        index: 1,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider<FlashcardsCubit>.value(
            value: cubit,
            child: FlashcardsTab(
              note: Note(
                id: 'n',
                subjectId: 's',
                title: 't',
                content: 'c' * 200,
                updatedAt: DateTime(2026),
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('2 / 2'), findsOneWidget);
    expect(find.text('second'), findsOneWidget);
    expect(find.text('first'), findsNothing);
  });
}
