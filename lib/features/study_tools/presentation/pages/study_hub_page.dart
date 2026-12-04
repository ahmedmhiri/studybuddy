import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../subjects/domain/entities/note.dart';
import '../../../subjects/presentation/widgets/screen_states.dart';
import '../cubit/flashcards_cubit.dart';
import '../cubit/quiz_cubit.dart';
import '../cubit/study_hub_cubit.dart';
import '../cubit/study_hub_state.dart';
import '../cubit/summary_cubit.dart';
import '../widgets/flashcards_tab.dart';
import '../widgets/quiz_tab.dart';
import '../widgets/summary_tab.dart';

class StudyHubPage extends StatelessWidget {
  const StudyHubPage({
    super.key,
    required this.subjectId,
    required this.noteId,
  });

  final String subjectId;
  final String noteId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<StudyHubCubit>(param1: subjectId, param2: noteId)..load(),
      child: const StudyHubView(),
    );
  }
}

class StudyHubView extends StatelessWidget {
  const StudyHubView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<StudyHubCubit, StudyHubState>(
      listenWhen: (previous, current) =>
          current.status == StudyHubStatus.notFound,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.errorMessage ?? 'This note was deleted'),
          ),
        );
        context.pop();
      },
      builder: (context, state) {
        final note = state.note;
        if (state.status != StudyHubStatus.ready || note == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Study')),
            body: state.status == StudyHubStatus.failure
                ? ErrorView(
                    message: state.errorMessage ?? 'Something went wrong.',
                    onRetry: () => context.read<StudyHubCubit>().load(),
                  )
                : const LoadingView(),
          );
        }
        return _HubTabs(note: note);
      },
    );
  }
}

class _HubTabs extends StatelessWidget {
  const _HubTabs({required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<SummaryCubit>(param1: note)),
        BlocProvider(create: (_) => sl<QuizCubit>(param1: note)),
        BlocProvider(create: (_) => sl<FlashcardsCubit>(param1: note)),
      ],
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: Text(
              note.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            bottom: const TabBar(
              tabs: [
                Tab(text: 'Summary'),
                Tab(text: 'Quiz'),
                Tab(text: 'Flashcards'),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              SummaryTab(note: note),
              QuizTab(note: note),
              FlashcardsTab(note: note),
            ],
          ),
        ),
      ),
    );
  }
}
