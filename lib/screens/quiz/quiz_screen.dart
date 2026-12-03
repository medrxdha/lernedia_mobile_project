import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/quiz_question.dart';
import '../../widgets/quiz_choice_card.dart';
import 'quiz_result_screen.dart';

class QuizScreen extends StatefulWidget {
  final String screenTitle;
  final String lessonSubtitle;
  final List<QuizQuestion> questions;

  const QuizScreen({
    super.key,
    this.screenTitle = 'Quiz',
    this.lessonSubtitle = 'Sample lesson subtitle',
    this.questions = dummyQuizQuestions,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _currentIndex = 0;
  int? _selectedIndex;
  bool _hasChecked = false;
  final List<bool> _results = [];

  QuizQuestion get _question => widget.questions[_currentIndex];
  bool get _isCorrect => _selectedIndex == _question.correctIndex;
  bool get _isLastQuestion => _currentIndex == widget.questions.length - 1;

  QuizChoiceState _stateForOption(int index) {
    if (!_hasChecked) {
      return _selectedIndex == index
          ? QuizChoiceState.selected
          : QuizChoiceState.unselected;
    }
    if (index == _question.correctIndex) {
      return QuizChoiceState.correct;
    }
    if (index == _selectedIndex && !_isCorrect) {
      return QuizChoiceState.incorrect;
    }
    return QuizChoiceState.unselected;
  }

  void _checkAnswer() {
    if (_selectedIndex == null || _hasChecked) return;
    setState(() {
      _hasChecked = true;
      _results.add(_isCorrect);
    });
  }

  void _nextQuestion() {
    if (!_isLastQuestion) {
      setState(() {
        _currentIndex++;
        _selectedIndex = null;
        _hasChecked = false;
      });
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => QuizResultScreen(
            questions: widget.questions,
            results: _results,
            screenTitle: widget.screenTitle,
            lessonSubtitle: widget.lessonSubtitle,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const letters = ['A', 'B', 'C', 'D'];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.screenTitle,
          style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: Padding(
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
                    'QUESTION ${_currentIndex + 1} OF ${widget.questions.length}',
                    style: AppTextStyles.label.copyWith(
                      letterSpacing: 1.6,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: List.generate(widget.questions.length, (i) {
                  final bool filled = i <= _currentIndex;
                  return Expanded(
                    child: Container(
                      height: 3.5,
                      margin: EdgeInsets.only(
                        right: i == widget.questions.length - 1 ? 0 : 6,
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
              Text(widget.lessonSubtitle, style: AppTextStyles.supporting),
              const SizedBox(height: AppSpacing.lg),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_question.prompt, style: AppTextStyles.montserratHeading),
                      if (!_hasChecked) ...[
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      const SizedBox(height: AppSpacing.lg),
                      ...List.generate(_question.options.length, (index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: QuizChoiceCard(
                            letter: letters[index],
                            text: _question.options[index],
                            state: _stateForOption(index),
                            onTap: _hasChecked
                                ? null
                                : () => setState(() => _selectedIndex = index),
                          ),
                        );
                      }),
                      if (_hasChecked) ...[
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
                                    _isCorrect
                                        ? Icons.check_circle_outline_rounded
                                        : Icons.cancel_outlined,
                                    size: 20,
                                    color: AppColors.textPrimary,
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Text(
                                    _isCorrect ? 'Correct' : 'Incorrect',
                                    style: AppTextStyles.body.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                _question.explanation,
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
              if (!_hasChecked) ...[
                Text(
                  'Choose your answer, then check',
                  style: AppTextStyles.label,
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _hasChecked
                      ? _nextQuestion
                      : (_selectedIndex != null ? _checkAnswer : null),
                  child: Text(
                    _hasChecked
                        ? (_isLastQuestion ? 'See results' : 'Next question')
                        : 'Check answer',
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}