import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../l10n/app_localizations.dart';
import 'settings_screen.dart';
import '../home/home_screen.dart';
import '../home/widgets/home_bottom_navigation.dart';
import '../library/library_screen.dart';

class UserProfileData {
  final String fullName;
  final String email;
  final String phone;
  final String occupation;
  final String age;
  final String learningGoal;

  const UserProfileData({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.occupation,
    required this.age,
    required this.learningGoal,
  });
}

class TopicProgress {
  final String title;
  final int completed;
  final int total;

  const TopicProgress({
    required this.title,
    required this.completed,
    required this.total,
  });

  double get ratio => total == 0 ? 0 : (completed / total).clamp(0.0, 1.0);
  int get percent => (ratio * 100).round();
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserProfileData _profile = const UserProfileData(
    fullName: 'Username',
    email: 'username@email.com',
    phone: '+00 123 456 789',
    occupation: 'Student',
    age: '20',
    learningGoal: 'Build a daily learning habit',
  );

  final List<TopicProgress> _topics = const [
    TopicProgress(title: 'Topic 1', completed: 8, total: 10),
    TopicProgress(title: 'Topic 2', completed: 6, total: 8),
    TopicProgress(title: 'Topic 3', completed: 5, total: 8),
    TopicProgress(title: 'Topic 4', completed: 3, total: 10),
  ];

  Future<void> _openSettings() async {
    final updated = await Navigator.push<UserProfileData>(
      context,
      MaterialPageRoute(
        builder: (_) => SettingsScreen(profile: _profile),
      ),
    );
    if (updated != null) {
      setState(() => _profile = updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final int totalArticles =
        _topics.fold(0, (sum, topic) => sum + topic.completed);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.profileTitle,
          style: AppTextStyles.montserratBody.copyWith(fontWeight: FontWeight.w600),
        ),
        actions: [
          Center(
            child: SvgPicture.asset(
              'assets/images/Lernedia-logo.svg',
              height: 26,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: AppColors.action),
            onPressed: _openSettings,
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenPadding,
          vertical: AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar with gradient ring + Name
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.mauve,
                        AppColors.action,
                        AppColors.plumInk,
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.mauve.withValues(alpha: 0.35),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.background,
                    ),
                    child: CircleAvatar(
                      radius: 32,
                      backgroundColor: AppColors.selected,
                      child: Text(
                        _profile.fullName.isNotEmpty
                            ? _profile.fullName[0].toUpperCase()
                            : 'U',
                        style: AppTextStyles.montserratTitle.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(_profile.fullName, style: AppTextStyles.montserratHeading),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),

            // Stats card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.lg,
                horizontal: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: AppColors.selected,
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              child: Row(
                children: [
                  _StatItem(value: '$totalArticles', label: l10n.articlesRead),
                  _StatItem(value: '10', label: l10n.quizzesTaken),
                  _StatItem(value: '5', label: l10n.dayStreak),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Personal information card
            Text(
              l10n.personalInformation,
              style: AppTextStyles.label.copyWith(
                letterSpacing: 1.6,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.card),
                border: Border.all(
                  color: AppColors.border,
                  width: AppSpacing.borderWidth,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _InfoRow(label: l10n.email, value: _profile.email),
                  _InfoRow(label: l10n.phone, value: _profile.phone),
                  _InfoRow(
                    label: l10n.aboutYou,
                    value: '${_profile.occupation} · ${_profile.age} ${l10n.years}',
                  ),
                  _InfoRow(
                    label: l10n.learningGoal,
                    value: _profile.learningGoal,
                    isLast: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Milestones earned
            Text(
              l10n.milestonesEarned,
              style: AppTextStyles.label.copyWith(
                letterSpacing: 1.6,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: _MilestoneCard(
                    icon: Icons.menu_book_outlined,
                    label: l10n.firstLesson,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _MilestoneCard(
                    icon: Icons.local_fire_department_outlined,
                    label: l10n.fiveDayStreak,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _MilestoneCard(
                    icon: Icons.psychology_outlined,
                    label: l10n.quizStarter,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            // Circular topics section
            Text(l10n.topicProgress, style: AppTextStyles.montserratTitle),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.progressByTopic,
              style: AppTextStyles.montserratSupporting,
            ),
            const SizedBox(height: AppSpacing.md),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _topics.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: AppSpacing.md,
                mainAxisSpacing: AppSpacing.md,
                childAspectRatio: 1.08,
              ),
              itemBuilder: (context, index) {
                return _TopicProgressCard(topic: _topics[index]);
              },
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),

      bottomNavigationBar: HomeBottomNavigation(
        currentIndex: 3,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const HomeScreen()),
            );
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const LibraryScreen()),
            );
          } else if (index == 1) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.featureComingSoon),
              ),
            );
          }
        },
      ),
    );
  }
}

class _TopicProgressCard extends StatelessWidget {
  final TopicProgress topic;

  const _TopicProgressCard({required this.topic});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: AppColors.border,
          width: AppSpacing.borderWidth,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 76,
            height: 76,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 76,
                  height: 76,
                  child: CircularProgressIndicator(
                    value: topic.ratio,
                    strokeWidth: 7,
                    strokeCap: StrokeCap.round,
                    backgroundColor: AppColors.selected,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(AppColors.primary),
                  ),
                ),
                Text(
                  '${topic.percent}%',
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            topic.title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.body.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;

  const _StatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: AppTextStyles.montserratHeading.copyWith(color: AppColors.primary),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.label,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isLast;

  const _InfoRow({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.label),
          const SizedBox(height: AppSpacing.xs),
          Text(value, style: AppTextStyles.body),
        ],
      ),
    );
  }
}

class _MilestoneCard extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MilestoneCard({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.md,
        horizontal: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.selected,
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: 24),
          const SizedBox(height: AppSpacing.sm),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.label.copyWith(color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}