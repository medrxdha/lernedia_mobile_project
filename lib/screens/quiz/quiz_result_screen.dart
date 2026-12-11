import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../l10n/app_localizations.dart';
import '../../models/quiz_question.dart';

class QuizResultScreen extends StatelessWidget {
  final List<QuizQuestion> questions;
  final List<bool> results;
  final String screenTitle;
  final String lessonSubtitle;

  const QuizResultScreen({
    super.key,
    required this.questions,
    required this.results,
    required this.screenTitle,
    required this.lessonSubtitle,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final int correctCount = results.where((r) => r).length;
    final int total = questions.length;
    final int percent = total == 0 ? 0 : ((correctCount / total) * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.quizSummary,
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
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: Column(
                  children: [
                    SvgPicture.asset(
                      'assets/images/Lernedia-logo.svg',
                      height: 56,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'QUIZ COMPLETE',
                      style: AppTextStyles.label.copyWith(
                        letterSpacing: 1.6,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('Result', style: AppTextStyles.montserratHeading),
              const SizedBox(height: AppSpacing.md),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.xl,
                  horizontal: AppSpacing.md,
                ),
                decoration: BoxDecoration(
                  color: AppColors.selected,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                ),
                child: Column(
                  children: [
                    Text(
                      '$correctCount / $total',
                      style: AppTextStyles.montserratScore,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '($percent% correct)',
                      style: AppTextStyles.supporting.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.maybePop(context),
                  child: Text(l10n.backToHome),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}