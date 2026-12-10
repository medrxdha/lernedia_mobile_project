import 'package:flutter/material.dart';
import 'package:lernedia_mobile_project/screens/home/home_screen.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import 'widgets/onboarding_progress_bar.dart';
import 'widgets/topic_chip.dart';
import '../../data/services/user_service.dart';

class TopicsScreen extends StatefulWidget {
  static const routeName = '/topics';
  const TopicsScreen({super.key});

  @override
  State<TopicsScreen> createState() => _TopicsScreenState();
}

class _TopicsScreenState extends State<TopicsScreen> {
  final Set<String> _selectedTopics = {'AI', 'Science', 'Psychology'};

  final List<Map<String, dynamic>> _topics = [
    {'label': 'AI', 'icon': Icons.auto_awesome},
    {'label': 'Science', 'icon': Icons.science_outlined},
    {'label': 'Psychology', 'icon': Icons.psychology_outlined},
    {'label': 'Health', 'icon': Icons.favorite_border},
    {'label': 'History', 'icon': Icons.account_balance_outlined},
    {'label': 'Business', 'icon': Icons.work_outline},
    {'label': 'Philosophy', 'icon': Icons.chat_bubble_outline},
  ];

  void _toggleTopic(String label) {
    if (_selectedTopics.contains(label)) {
      setState(() => _selectedTopics.remove(label));
      return;
    }

    if (_selectedTopics.length >= 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You can only choose up to 3 topics.'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() => _selectedTopics.add(label));
  }

  Future<void> _handleContinue() async {
      try {
        // Call the Business Logic layer
        await UserService.instance.saveUserTopics(_selectedTopics.toList());

        if (!mounted) return;
        // it's supposed to take to premium page, but for now, it only takes to the homePage
        Navigator.pushNamedAndRemoveUntil(context, HomeScreen.routeName, (_) => false);
        
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to save topics. Please try again.')),
        );
      }
    }
  @override
  Widget build(BuildContext context) {
    final count = _selectedTopics.length;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          'Your interests',
          style: AppTextStyles.body.copyWith(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.screenPadding,
                  vertical: AppSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: AppSpacing.sm),
                    const OnboardingProgressBar(currentStep: 2),

                    const SizedBox(height: AppSpacing.xl),

                    Text(
                      'STEP 2 OF 3',
                      style: AppTextStyles.label.copyWith(
                        letterSpacing: 0.8,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'What draws\nyou in?',
                      style: AppTextStyles.heading,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      "Choose the topics you're curious about. We'll leave a little room for serendipity.",
                      style: AppTextStyles.supporting.copyWith(height: 1.5),
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.md,
                      children: _topics.map((topic) {
                        final label = topic['label'] as String;
                        final icon = topic['icon'] as IconData;
                        return TopicChip(
                          label: label,
                          icon: icon,
                          isSelected: _selectedTopics.contains(label),
                          onTap: () => _toggleTopic(label),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: AppSpacing.xl),

                    Row(
                      children: [
                        const Icon(
                          Icons.check,
                          size: 18,
                          color: AppColors.action,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          '$count topic${count == 1 ? '' : 's'} selected',
                          style: AppTextStyles.body.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.action,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: AppSpacing.xxl),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPadding,
                vertical: AppSpacing.md,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: count > 0 ? _handleContinue : null,
                      child: Text('Continue with $count topic${count == 1 ? '' : 's'}'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Your interests can evolve. Edit them anytime.',
                    style: AppTextStyles.supporting.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}