import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../subjects/domain/entities/note.dart';
import '../../../subjects/presentation/widgets/date_format.dart';
import '../../domain/summary_bullets.dart';
import '../../domain/usecases/note_length_guard.dart';
import '../cubit/summary_cubit.dart';
import '../cubit/summary_state.dart';
import 'study_states.dart';

const _tooShortHint = 'Write at least 200 characters to use AI tools';

class SummaryTab extends StatelessWidget {
  const SummaryTab({super.key, required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    final enabled = noteLongEnough(note);
    return BlocBuilder<SummaryCubit, SummaryState>(
      builder: (context, state) {
        void generate() => context.read<SummaryCubit>().generate();
        return switch (state.status) {
          SummaryStatus.idle => StudyIdleView(
            icon: Icons.notes_outlined,
            title: 'Summarize this note in a few bullet points',
            buttonLabel: 'Generate summary',
            enabled: enabled,
            hint: _tooShortHint,
            onGenerate: generate,
          ),
          SummaryStatus.loading => const StudyLoadingView(
            label: 'Summarizing…',
          ),
          SummaryStatus.failure => StudyErrorView(
            message:
                state.errorMessage ?? "AI couldn't generate this. Try again.",
            onRetry: generate,
          ),
          SummaryStatus.success => _SummaryResult(
            state: state,
            canRegenerate: enabled,
            onRegenerate: generate,
          ),
        };
      },
    );
  }
}

class _SummaryResult extends StatelessWidget {
  const _SummaryResult({
    required this.state,
    required this.canRegenerate,
    required this.onRegenerate,
  });

  final SummaryState state;
  final bool canRegenerate;
  final VoidCallback onRegenerate;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final bullets = summaryBullets(state.summary ?? '');
    final date = state.summaryUpdatedAt;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (state.noteChanged)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceHigh,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.primary),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, color: AppColors.primary),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text('Your note changed since this summary'),
                    ),
                  ],
                ),
              ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.onSurface.withValues(alpha: 0.07),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final bullet in bullets)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 6, right: 12),
                            child: CircleAvatar(
                              radius: 3,
                              backgroundColor: AppColors.primary,
                            ),
                          ),
                          Expanded(
                            child: Text(bullet, style: textTheme.bodyLarge),
                          ),
                        ],
                      ),
                    ),
                  if (date != null)
                    Text(
                      'Generated ${formatDate(date)}',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.outline,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: canRegenerate ? onRegenerate : null,
              icon: const Icon(Icons.refresh),
              label: const Text('Regenerate'),
            ),
          ],
        ),
      ),
    );
  }
}
