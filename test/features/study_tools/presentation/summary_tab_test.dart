import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/core/theme/app_theme.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_cubit.dart';
import 'package:studybuddy/features/study_tools/presentation/cubit/summary_state.dart';
import 'package:studybuddy/features/study_tools/presentation/widgets/summary_tab.dart';
import 'package:studybuddy/features/subjects/domain/entities/note.dart';

class MockSummaryCubit extends MockCubit<SummaryState>
    implements SummaryCubit {}

void main() {
  testWidgets(
    'a note under 200 characters disables Generate and shows the hint (AC2)',
    (tester) async {
      final cubit = MockSummaryCubit();
      whenListen(
        cubit,
        const Stream<SummaryState>.empty(),
        initialState: const SummaryState(),
      );
      final note = Note(
        id: 'n1',
        subjectId: 's1',
        title: 'Short',
        content: 'tiny',
        updatedAt: DateTime(2026),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: BlocProvider<SummaryCubit>.value(
              value: cubit,
              child: SummaryTab(note: note),
            ),
          ),
        ),
      );

      expect(
        find.text('Write at least 200 characters to use AI tools'),
        findsOneWidget,
      );
      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
    },
  );
}
