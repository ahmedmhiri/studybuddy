import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/core/theme/app_theme.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_state.dart';
import 'package:studybuddy/features/subjects/presentation/pages/subjects_page.dart';

class MockSubjectsCubit extends MockCubit<SubjectsState>
    implements SubjectsCubit {}

void main() {
  testWidgets('empty state shows the create button (AC1)', (tester) async {
    final cubit = MockSubjectsCubit();
    whenListen(
      cubit,
      const Stream<SubjectsState>.empty(),
      initialState: const SubjectsState(status: SubjectsStatus.success),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: BlocProvider<SubjectsCubit>.value(
          value: cubit,
          child: const SubjectsView(),
        ),
      ),
    );

    expect(find.text('Create your first subject'), findsOneWidget);
  });
}
