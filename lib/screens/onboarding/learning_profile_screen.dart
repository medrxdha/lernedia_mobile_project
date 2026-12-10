import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/user_service.dart';
import 'widgets/onboarding_progress_bar.dart';
import 'widgets/info_card.dart';
import 'topics_screen.dart';

class LearningProfileScreen extends StatefulWidget {
  static const routeName = '/onboarding/profile';
  const LearningProfileScreen({super.key});

  @override
  State<LearningProfileScreen> createState() => _LearningProfileScreenState();
}

class _LearningProfileScreenState extends State<LearningProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ageController = TextEditingController();

  String? _occupation;
  String? _learningGoal;
  String? _firstName;

  // Dropdown options
  final List<String> _occupations = [
    'Product designer',
    'Software Engineer',
    'Student',
    'Teacher',
    'Healthcare',
    'Other',
  ];

  final List<String> _goals = [
    'Broaden my perspective',
    'Advance my career',
    'Learn a new skill',
    'Just for fun',
  ];

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  @override
  void dispose() {
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _loadUser() async {
    final user = await AuthService.instance.currentUser();
    if (!mounted) return;
    
    final fullName = user?.fullName ?? '';
    final first = fullName.trim().isEmpty ? null : fullName.trim().split(' ').first;
    
    setState(() => _firstName = first);
  }

   Future<void> _handleContinue() async {
      FocusScope.of(context).unfocus();
      if (!(_formKey.currentState?.validate() ?? false)) return;
      if (_occupation == null || _learningGoal == null) return;

      try {
        // Call the Business Logic layer
        await UserService.instance.saveOnboardingProfile(
          occupation: _occupation!,
          age: _ageController.text.trim(),
          learningGoal: _learningGoal!,
        );

        if (!mounted) return;
        Navigator.pushNamed(context, TopicsScreen.routeName);
        
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to save profile. Please try again.')),
        );
      }
    }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          'Your learning profile',
          style: AppTextStyles.body.copyWith(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.screenPadding,
            vertical: AppSpacing.md,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.sm),
                const OnboardingProgressBar(currentStep: 1),
                
                const SizedBox(height: AppSpacing.xl),
                Text(
                  'STEP 1 OF 3',
                  style: AppTextStyles.label.copyWith(
                    letterSpacing: 0.8,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'A little about you,\n${_firstName ?? 'friend'}.',
                  style: AppTextStyles.heading,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  "We'll shape your daily discoveries around your life and what you want to learn.",
                  style: AppTextStyles.supporting.copyWith(height: 1.5),
                ),

                const SizedBox(height: AppSpacing.xl),

                Text('Occupation', style: AppTextStyles.formLabel),
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<String>(
                  initialValue: _occupation,
                  hint: const Text('Select occupation'),
                  isExpanded: true,
                  icon: const Icon(Icons.expand_more, color: AppColors.textSecondary),
                  style: AppTextStyles.body,
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.md,
                    ),
                  ),
                  items: _occupations.map((String item) {
                    return DropdownMenuItem<String>(
                      value: item,
                      child: Text(item),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _occupation = val),
                ),

                const SizedBox(height: AppSpacing.lg),

                Text('Age', style: AppTextStyles.formLabel),
                const SizedBox(height: AppSpacing.sm),
                TextFormField(
                  controller: _ageController,
                  keyboardType: TextInputType.number,
                  style: AppTextStyles.body,
                  decoration: const InputDecoration(
                    hintText: 'Enter your age',
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),

                Text('Main learning goal', style: AppTextStyles.formLabel),
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<String>(
                  initialValue: _learningGoal,
                  hint: const Text('Select goal'),
                  isExpanded: true,
                  icon: const Icon(Icons.expand_more, color: AppColors.textSecondary),
                  style: AppTextStyles.body,
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.md,
                    ),
                  ),
                  items: _goals.map((String item) {
                    return DropdownMenuItem<String>(
                      value: item,
                      child: Text(item),
                    );
                  }).toList(),
                  onChanged: (val) => setState(() => _learningGoal = val),
                ),

                const SizedBox(height: AppSpacing.xl),

                const InfoCard(
                  title: 'Small steps. A wider perspective.',
                  body: 'A few thoughtful minutes can open up a whole new way of seeing.',
                ),

                const SizedBox(height: AppSpacing.xxl),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _handleContinue,
                    child: const Text('Continue'),
                  ),
                ),

                const SizedBox(height: AppSpacing.md),

                Center(
                  child: Text(
                    'You can change these details in your profile.',
                    style: AppTextStyles.supporting.copyWith(
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}