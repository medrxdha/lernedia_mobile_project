import 'package:flutter/material.dart';

import '../../data/services/saved_articles_service.dart';
import '../../models/artilce.dart';
import '../home/widgets/home_bottom_navigation.dart';
import '../articles/article_reader_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final SavedArticlesService _savedArticlesService = SavedArticlesService();

  List<Article> _savedArticles = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSavedArticles();
  }

  Future<void> _loadSavedArticles() async {
    final articles = await _savedArticlesService.getSavedArticles();

    if (!mounted) return;

    setState(() {
      _savedArticles = articles;
      _isLoading = false;
    });
  }

  Future<void> _removeArticle(String title) async {
    await _savedArticlesService.removeArticle(title);
    await _loadSavedArticles();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Your Library'), centerTitle: false),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _savedArticles.isEmpty
            ? const Center(child: Text('No saved articles yet.'))
            : ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: _savedArticles.length,
                itemBuilder: (context, index) {
                  final article = _savedArticles[index];

                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(12),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: article.imageUrl != null
                            ? Image.network(
                                article.imageUrl!,
                                width: 65,
                                height: 65,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const SizedBox(
                                    width: 65,
                                    height: 65,
                                    child: Icon(Icons.image_outlined),
                                  );
                                },
                              )
                            : const SizedBox(
                                width: 65,
                                height: 65,
                                child: Icon(Icons.image_outlined),
                              ),
                      ),
                      title: Text(
                        article.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          article.summary,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      trailing: IconButton(
                        onPressed: () {
                          _removeArticle(article.title);
                        },
                        icon: const Icon(Icons.bookmark),
                        tooltip: 'Remove from library',
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ArticleReaderScreen(
                              article: article,
                              category: 'Saved',
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
      ),
      bottomNavigationBar: HomeBottomNavigation(
        currentIndex: 2,
        onTap: (index) {
          if (index == 0) {
            Navigator.pop(context);
          } else if (index != 2) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('This feature will be available soon.'),
              ),
            );
          }
        },
      ),
    );
  }
}
