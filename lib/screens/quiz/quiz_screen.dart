import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../features/profile/logic/profile_cubit.dart';
import '../../features/quiz/logic/quiz_cubit.dart';
import '../../features/quiz/logic/quiz_state.dart';
import '../../models/quiz_question.dart';
import '../../widgets/quiz_choice_card.dart';
import 'quiz_result_screen.dart';

class QuizScreen extends StatelessWidget {
  final String screenTitle;
  final String lessonSubtitle;
  final List<QuizQuestion>? questions;
  final String? topic;

  const QuizScreen({
    super.key,
    this.screenTitle = 'Quiz',
    this.lessonSubtitle = 'Sample lesson subtitle',
    this.questions,
    this.topic,
  });

  QuizChoiceState _stateForOption(QuizLoaded state, int index) {
    if (!state.hasChecked) {
      return state.selectedIndex == index
          ? QuizChoiceState.selected
          : QuizChoiceState.unselected;
    }
    if (index == state.currentQuestion.correctIndex) {
      return QuizChoiceState.correct;
    }
    if (index == state.selectedIndex && !state.isCorrect) {
      return QuizChoiceState.incorrect;
    }
    return QuizChoiceState.unselected;
  }

  @override
  Widget build(BuildContext context) {
    const letters = ['A', 'B', 'C', 'D'];

    return BlocProvider(
      create: (_) => QuizCubit()
        ..loadQuestions(initialQuestions: questions, topic: topic),
      child: BlocConsumer<QuizCubit, QuizState>(
        listener: (context, state) {
          if (state is QuizCompleted) {
            context.read<ProfileCubit>().loadProfile();
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => QuizResultScreen(
                  questions: state.questions,
                  results: state.results,
                  screenTitle: screenTitle,
                  lessonSubtitle: lessonSubtitle,
                ),
              ),
            );
          }
        },
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              title: Text(
                screenTitle,
                style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            body: SafeArea(
              child: _buildBody(context, state, letters),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    QuizState state,
    List<String> letters,
  ) {
    if (state is QuizInitial || state is QuizLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is QuizError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: Text(state.message, textAlign: TextAlign.center),
        ),
      );
    }

    if (state is! QuizLoaded) {
      return const SizedBox.shrink();
    }

    final question = state.currentQuestion;
    final cubit = context.read<QuizCubit>();

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'QUESTION ${state.currentIndex + 1} OF ${state.questions.length}',
                style: AppTextStyles.label.copyWith(
                  letterSpacing: 1.6,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: List.generate(state.questions.length, (i) {
              final bool filled = i <= state.currentIndex;
              return Expanded(
                child: Container(
                  height: 3.5,
                  margin: EdgeInsets.only(
                    right: i == state.questions.length - 1 ? 0 : 6,
                  ),
                  decoration: BoxDecoration(
                    color: filled ? AppColors.primary : AppColors.border,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(lessonSubtitle, style: AppTextStyles.supporting),
          const SizedBox(height: AppSpacing.lg),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(question.prompt, style: AppTextStyles.montserratHeading),
                  if (!state.hasChecked) ...[
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  ...List.generate(question.options.length, (index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: QuizChoiceCard(
                        letter: letters[index],
                        text: question.options[index],
                        state: _stateForOption(state, index),
                        onTap: state.hasChecked
                            ? null
                            : () => cubit.selectOption(index),
                      ),
                    );
                  }),
                  if (state.hasChecked) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.selected,
                        borderRadius: BorderRadius.circular(AppRadius.card),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                state.isCorrect
                                    ? Icons.check_circle_outline_rounded
                                    : Icons.cancel_outlined,
                                size: 20,
                                color: AppColors.textPrimary,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Text(
                                state.isCorrect ? 'Correct' : 'Incorrect',
                                style: AppTextStyles.body.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            question.explanation,
                            style: AppTextStyles.supporting.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                ],
              ),
            ),
          ),
          if (!state.hasChecked) ...[
            Text(
              'Choose your answer, then check',
              style: AppTextStyles.label,
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: state.hasChecked
                  ? () => cubit.nextQuestion(topic: topic ?? lessonSubtitle)
                  : (state.selectedIndex != null ? cubit.checkAnswer : null),
              child: Text(
                state.hasChecked
                    ? (state.isLastQuestion ? 'See results' : 'Next question')
                    : 'Check answer',
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}