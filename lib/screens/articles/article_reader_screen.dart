import 'package:flutter/material.dart';

import '../../data/services/article_service.dart';
import 'widgets/reader_loading_animation.dart';
import '../../models/artilce.dart';
import '../../data/services/saved_articles_service.dart';

class ArticleReaderScreen extends StatefulWidget {
  final Article article;
  final String category;

  const ArticleReaderScreen({
    super.key,
    required this.article,
    required this.category,
  });

  @override
  State<ArticleReaderScreen> createState() => _ArticleReaderScreenState();
}

class _ArticleReaderScreenState extends State<ArticleReaderScreen> {
  bool _isBookmarked = false;

  final ArticleService _articleService = ArticleService();
  final SavedArticlesService _savedArticlesService = SavedArticlesService();
  List<ArticleSection> _sections = [];
  bool _isLoadingContent = true;
  String? _contentError;

  @override
  void initState() {
    super.initState();
    _loadSections();
    _loadBookmarkStatus();
  }

  Future<void> _loadSections() async {
    try {
      final sections = await _articleService.fetchArticleSections(
        widget.article.title,
      );

      if (!mounted) return;

      setState(() {
        _sections = sections;
        _isLoadingContent = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _contentError = 'Could not load the full article.';
        _isLoadingContent = false;
      });
    }
  }

  Future<void> _loadBookmarkStatus() async {
    final isSaved = await _savedArticlesService.isArticleSaved(
      widget.article.title,
    );

    if (!mounted) return;

    setState(() {
      _isBookmarked = isSaved;
    });
  }

  Future<void> _toggleBookmark() async {
    if (_isBookmarked) {
      await _savedArticlesService.removeArticle(widget.article.title);
    } else {
      await _savedArticlesService.saveArticle(
        widget.article,
        category: widget.category,
      );
    }

    if (!mounted) return;

    setState(() {
      _isBookmarked = !_isBookmarked;
    });
  }

  void _showComingSoon() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Quiz feature coming soon!')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Top bar
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back),
                        ),
                        const Expanded(
                          child: Text(
                            'A moment of discovery',
                            style: TextStyle(fontSize: 13),
                          ),
                        ),
                        IconButton(
                          onPressed: _toggleBookmark,
                          icon: Icon(
                            _isBookmarked
                                ? Icons.bookmark
                                : Icons.bookmark_border,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Article image
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: widget.article.imageUrl != null
                          ? Image.network(
                              widget.article.imageUrl!,
                              height: 190,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return _imagePlaceholder(colors);
                              },
                            )
                          : _imagePlaceholder(colors),
                    ),

                    const SizedBox(height: 18),

                    // Category
                    Text(
                      widget.category.toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.primary,
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Article title
                    Text(
                      widget.article.title,
                      style: theme.textTheme.headlineSmall,
                    ),

                    const SizedBox(height: 12),

                    // Article content
                    if (_isLoadingContent)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: ReaderLoadingAnimation(),
                        ),
                      )
                    else if (_contentError != null)
                      Center(
                        child: Column(
                          children: [
                            Text(_contentError!),
                            TextButton(
                              onPressed: () {
                                setState(() {
                                  _isLoadingContent = true;
                                  _contentError = null;
                                });
                                _loadSections();
                              },
                              child: const Text('Try again'),
                            ),
                          ],
                        ),
                      )
                    else
                      ..._sections.map(
                        (section) => Padding(
                          padding: const EdgeInsets.only(bottom: 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                section.heading,
                                style: theme.textTheme.titleLarge,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                section.content,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  height: 1.7,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // Fixed bottom button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _showComingSoon,
                  child: const Text('Take a Quiz'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePlaceholder(ColorScheme colors) {
    return Container(
      height: 190,
      width: double.infinity,
      color: colors.surfaceContainerHighest,
      child: Icon(Icons.image_outlined, size: 42, color: colors.secondary),
    );
  }
}
