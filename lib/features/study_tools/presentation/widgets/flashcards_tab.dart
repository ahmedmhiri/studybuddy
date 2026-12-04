import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/ai/ai_config.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../subjects/domain/entities/note.dart';
import '../../domain/usecases/note_length_guard.dart';
import '../cubit/flashcards_cubit.dart';
import '../cubit/flashcards_state.dart';
import 'study_states.dart';

class FlashcardsTab extends StatelessWidget {
  const FlashcardsTab({super.key, required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    final enabled = noteLongEnough(note);
    return BlocBuilder<FlashcardsCubit, FlashcardsState>(
      builder: (context, state) {
        void generate() => context.read<FlashcardsCubit>().generate();
        return switch (state.status) {
          FlashcardsStatus.idle => StudyIdleView(
            icon: Icons.style_outlined,
            title: 'Memorize with ${AiConfig.flashcardCount} flashcards',
            buttonLabel: 'Generate flashcards',
            enabled: enabled,
            hint: 'Write at least 200 characters to use AI tools',
            onGenerate: generate,
          ),
          FlashcardsStatus.loading => const StudyLoadingView(
            label: 'Making flashcards…',
          ),
          FlashcardsStatus.failure => StudyErrorView(
            message:
                state.errorMessage ?? "AI couldn't generate this. Try again.",
            onRetry: generate,
          ),
          FlashcardsStatus.ready => const _CardDeck(),
        };
      },
    );
  }
}

class _CardDeck extends StatefulWidget {
  const _CardDeck();

  @override
  State<_CardDeck> createState() => _CardDeckState();
}

class _CardDeckState extends State<_CardDeck> {
  final _controller = PageController(); // purely visual state

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(int page) => _controller.animateToPage(
    page,
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FlashcardsCubit, FlashcardsState>(
      builder: (context, state) {
        final total = state.cards.length;
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Text(
                    '${state.index + 1} / $total',
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(color: AppColors.onSurfaceVariant),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: total,
                    onPageChanged: (page) =>
                        context.read<FlashcardsCubit>().goTo(page),
                    itemBuilder: (context, page) => Padding(
                      padding: const EdgeInsets.all(16),
                      child: _Card(
                        text: page == state.index && state.flipped
                            ? state.cards[page].back
                            : state.cards[page].front,
                        isBack: page == state.index && state.flipped,
                        onTap: () => context.read<FlashcardsCubit>().flip(),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        tooltip: 'Previous card',
                        onPressed: state.index > 0
                            ? () => _go(state.index - 1)
                            : null,
                        icon: const Icon(Icons.chevron_left),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        'Tap the card to flip',
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: AppColors.outline),
                      ),
                      const SizedBox(width: 16),
                      IconButton(
                        tooltip: 'Next card',
                        onPressed: state.index < total - 1
                            ? () => _go(state.index + 1)
                            : null,
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.text, required this.isBack, required this.onTap});

  final String text;
  final bool isBack;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: isBack
          ? 'Answer. Tap to show the question'
          : 'Question. Tap to show the answer',
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isBack ? AppColors.mintContainer : AppColors.surfaceHigh,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.onSurface.withValues(alpha: 0.07),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isBack ? 'ANSWER' : 'PROMPT',
                style: textTheme.labelMedium?.copyWith(
                  letterSpacing: 0.8,
                  color: isBack ? AppColors.tertiary : AppColors.primary,
                ),
              ),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Text(
                      text,
                      textAlign: TextAlign.center,
                      style: textTheme.headlineSmall?.copyWith(
                        fontFamily: AppTheme.serifFamily,
                        fontFamilyFallback: const ['Georgia', 'serif'],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
