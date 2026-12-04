import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/ai/ai_config.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../subjects/domain/entities/note.dart';
import '../../domain/entities/quiz_question.dart';
import '../../domain/usecases/note_length_guard.dart';
import '../cubit/quiz_cubit.dart';
import '../cubit/quiz_state.dart';
import 'study_states.dart';

class QuizTab extends StatelessWidget {
  const QuizTab({super.key, required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    final enabled = noteLongEnough(note);
    return BlocBuilder<QuizCubit, QuizState>(
      builder: (context, state) {
        void generate() => context.read<QuizCubit>().generate();
        return switch (state.status) {
          QuizStatus.idle => StudyIdleView(
            icon: Icons.quiz_outlined,
            title: 'Test yourself with ${AiConfig.quizSize} questions',
            buttonLabel: 'Generate quiz',
            enabled: enabled,
            hint: 'Write at least 200 characters to use AI tools',
            onGenerate: generate,
          ),
          QuizStatus.loading => const StudyLoadingView(
            label: 'Writing your quiz…',
          ),
          QuizStatus.failure => StudyErrorView(
            message:
                state.errorMessage ?? "AI couldn't generate this. Try again.",
            onRetry: generate,
          ),
          QuizStatus.ready =>
            state.finished
                ? _QuizResult(state: state)
                : _QuestionView(state: state),
        };
      },
    );
  }
}

class _QuestionView extends StatelessWidget {
  const _QuestionView({required this.state});

  final QuizState state;

  @override
  Widget build(BuildContext context) {
    final question = state.current!;
    final textTheme = Theme.of(context).textTheme;
    final total = state.questions.length;
    final isLast = state.index == total - 1;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'QUESTION ${state.index + 1} / $total',
                  style: textTheme.labelMedium?.copyWith(
                    letterSpacing: 0.6,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                Text(
                  'Score ${state.score}',
                  style: textTheme.labelMedium?.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: (state.index + (state.answered ? 1 : 0)) / total,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
            const SizedBox(height: 24),
            Text(
              question.question,
              style: textTheme.titleLarge?.copyWith(
                fontFamily: AppTheme.serifFamily,
                fontFamilyFallback: const ['Georgia', 'serif'],
              ),
            ),
            const SizedBox(height: 24),
            for (var i = 0; i < question.options.length; i++)
              _OptionTile(
                letter: String.fromCharCode(65 + i),
                text: question.options[i],
                state: _optionState(question, i),
                onTap: state.answered
                    ? null
                    : () => context.read<QuizCubit>().select(i),
              ),
            if (state.answered) ...[
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(8),
                  border: const Border(
                    left: BorderSide(color: AppColors.tertiary, width: 3),
                  ),
                ),
                child: Text(question.explanation, style: textTheme.bodyMedium),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => context.read<QuizCubit>().next(),
                child: Text(isLast ? 'See results' : 'Next question'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  _OptionState _optionState(QuizQuestion question, int i) {
    if (!state.answered) return _OptionState.idle;
    if (i == question.correctIndex) return _OptionState.correct;
    if (i == state.selected) return _OptionState.wrong;
    return _OptionState.dimmed;
  }
}

enum _OptionState { idle, correct, wrong, dimmed }

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.letter,
    required this.text,
    required this.state,
    required this.onTap,
  });

  final String letter;
  final String text;
  final _OptionState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (background, badge, icon) = switch (state) {
      _OptionState.correct => (
        AppColors.mintContainer,
        AppColors.tertiary,
        Icons.check_circle_outline,
      ),
      _OptionState.wrong => (
        AppColors.errorContainer,
        AppColors.error,
        Icons.cancel_outlined,
      ),
      _ => (AppColors.surfaceHigh, AppColors.surfaceHighest, null),
    };
    final dimmed = state == _OptionState.dimmed;
    return Opacity(
      opacity: dimmed ? 0.5 : 1,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: background,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: badge,
                      child: Text(
                        letter,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: AppColors.surface,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(text)),
                    if (icon != null) Icon(icon),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuizResult extends StatelessWidget {
  const _QuizResult({required this.state});

  final QuizState state;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final total = state.questions.length;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 160,
                height: 160,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: state.score / total,
                        strokeWidth: 10,
                        backgroundColor: AppColors.surfaceHigh,
                      ),
                    ),
                    Text(
                      '${state.score}/$total',
                      style: textTheme.displaySmall?.copyWith(
                        fontFamily: AppTheme.serifFamily,
                        fontFamilyFallback: const ['Georgia', 'serif'],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(_message(state.score, total), style: textTheme.titleMedium),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => context.read<QuizCubit>().retrySame(),
                  child: const Text('Retry same quiz'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => context.read<QuizCubit>().newQuiz(),
                  child: const Text('New quiz'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _message(int score, int total) {
    if (score == total) return 'Perfect score!';
    if (score >= total / 2) return 'Good work, keep going.';
    return 'Review your note and try again.';
  }
}
