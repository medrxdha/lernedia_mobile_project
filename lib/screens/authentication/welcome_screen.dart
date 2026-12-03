import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:lernedia_mobile_project/screens/authentication/register_screen.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/lernedia_logo.dart';
import 'login.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.blush,
          image: DecorationImage(
            image: const AssetImage('assets/images/welcome_bg.jpg'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              AppColors.blush.withValues(alpha: 0.70),
              BlendMode.srcOver,
            ),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenPadding,
              vertical: AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.md),

                //Logo
                LernediaLogo(size: 40, showWordmark: true),

                const SizedBox(height: AppSpacing.lg),

                Text(
                  'FOLLOW YOUR CURIOSITY',
                  style: AppTextStyles.label
                ),

                const SizedBox(height: AppSpacing.sm),

                Text(
                  'A little learning.\nA bigger world.',
                  style: AppTextStyles.heading
                ),

                const SizedBox(height: AppSpacing.md),

                Text(
                  'Discover a new idea, make it your own, and\ncarry it into your day.',
                  style: AppTextStyles.body
                ),

                const Spacer(),

                //Create Account
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamed(context, RegisterScreen.routeName);
                    },
                    child: const Text('Create Account'),
                  ),
                ),

                const SizedBox(height: AppSpacing.md),

                //Log In
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.surface,
                      side: BorderSide.none,
                    ),
                    onPressed: () {
                      Navigator.pushNamed(context, LoginScreen.routeName);
                    },
                    child: const Text('Log In'),
                  ),
                ),

                const SizedBox(height: AppSpacing.md),

                // Footer Legal Copy with underlined link
                Text.rich(
                  TextSpan(
                    text: 'By continuing, you agree to our ',
                    style: AppTextStyles.label.copyWith(
                      fontSize: 11.5,
                      color: AppColors.action,
                    ),
                    children: [
                      TextSpan(
                        text: 'Terms & Privacy Policy.',
                        style: AppTextStyles.label.copyWith(
                          fontSize: 11.5,
                          decoration: TextDecoration.underline,
                          decorationColor: AppColors.action,
                          color: AppColors.action,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            // TODO: Open Terms & Privacy Policy
                          },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
