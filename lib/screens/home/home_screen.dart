import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import '../../data/services/article_service.dart';
import '../../models/artilce.dart';
import '../authentication/services/auth_service.dart'; 

import 'widgets/home_header.dart';
import 'widgets/welcome_section.dart';
import 'widgets/random_article_button.dart';
import 'widgets/topics_section.dart';
import 'widgets/article_preview_card.dart';
import 'widgets/home_bottom_navigation.dart';
import 'widgets/article_loading_animation.dart';
import 'widgets/article_error_animation.dart';
import '../articles/article_reader_screen.dart';
import '../library/library_screen.dart';
import '../profile/profile_screen.dart';
class HomeScreen extends StatefulWidget {
  static const routeName = '/home';
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ArticleService _articleService = ArticleService();

  Article? _article;
  bool _isLoading = false;
  String? _errorMessage;
  String? _firstName; 

  @override
  void initState() {
    super.initState();
    _loadArticle();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await AuthService.instance.currentUser();
    if (!mounted) return;

    final fullName = user?.fullName ?? '';
    final first = fullName.trim().isEmpty
        ? null
        : fullName.trim().split(RegExp(r'\s+')).first;

    setState(() => _firstName = first);
  }

  Future<void> _loadArticle() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final article = await _articleService.fetchRandomArticleForTopic(
        'Science',
      );
      if (!mounted) return;

      setState(() {
        _article = article;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Could not load the article.';
        _isLoading = false;
      });
    }
  }

  void _showComingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('This feature will be available soon.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const HomeHeader(),
              const SizedBox(height: AppSpacing.xl),
              WelcomeSection(firstName: _firstName),
              const SizedBox(height: AppSpacing.xl),

              RandomArticleButton(
                onPressed: _loadArticle,
                isLoading: _isLoading,
              ),

              const SizedBox(height: AppSpacing.xl),

              TopicsSection(
                selectedTopics: const ['Science', 'Psychology', 'Technology'],
                onEdit: _showComingSoon,
              ),

              const SizedBox(height: AppSpacing.xl),

              if (_isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: ArticleLoadingAnimation(),
                  ),
                )
              else if (_errorMessage != null)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: ArticleErrorAnimation(onRetry: _loadArticle),
                  ),
                )
              else if (_article != null)
                ArticlePreviewCard(
                  imageUrl: _article!.imageUrl ?? '',
                  category: 'Science',
                  title: _article!.title,
                  description: _article!.summary,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ArticleReaderScreen(
                          article: _article!,
                          category: 'Science',
                        ),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: HomeBottomNavigation(
        currentIndex: 0,
        onTap: (index) {
          if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const LibraryScreen()),
            );
          } else if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfileScreen()),
            );
          } else if (index != 0) {
            _showComingSoon();
          }
        },
      ),
    );
  }
}