import 'package:flutter/material.dart';

import '../../data/services/saved_articles_service.dart';
import '../../models/artilce.dart';
import '../home/widgets/home_bottom_navigation.dart';
import '../articles/article_reader_screen.dart';
import 'widgets/library_header.dart';
import 'widgets/library_topic_filters.dart';
import 'widgets/library_search_bar.dart';
import '../profile/profile_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final SavedArticlesService _savedArticlesService = SavedArticlesService();

  List<Article> _savedArticles = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedTopic = 'All';
  final List<String> _topics = [
    'All',
    'Science',
    'Psychology',
    'Technology',
    'General',
  ];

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

  List<Article> get _filteredArticles {
    return _savedArticles.where((article) {
      final matchesSearch = article.title.toLowerCase().contains(
        _searchQuery.toLowerCase(),
      );

      final matchesTopic =
          _selectedTopic == 'All' ||
          article.category.toLowerCase() == _selectedTopic.toLowerCase();

      return matchesSearch && matchesTopic;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your Library'), centerTitle: false),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const LibraryHeader(),

              const SizedBox(height: 24),

              LibrarySearchBar(
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
              ),

              LibraryTopicFilters(
                topics: _topics,
                selectedTopic: _selectedTopic,
                onSelected: (topic) {
                  setState(() {
                    _selectedTopic = topic;
                  });
                },
              ),
              const SizedBox(height: 24),

              const SizedBox(height: 24),

              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _filteredArticles.isEmpty
                    ? Center(
                        child: Text(
                          _savedArticles.isEmpty
                              ? 'No saved articles yet.'
                              : 'No articles found.',
                        ),
                      )
                    : ListView.builder(
                        itemCount: _filteredArticles.length,
                        itemBuilder: (context, index) {
                          final article = _filteredArticles[index];

                          return Card(
                            margin: const EdgeInsets.only(bottom: 16),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(12),
                              leading: article.imageUrl != null
                                  ? Image.network(
                                      article.imageUrl!,
                                      width: 65,
                                      height: 65,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                            return const Icon(
                                              Icons.image_outlined,
                                            );
                                          },
                                    )
                                  : const Icon(Icons.image_outlined),
                              title: Text(article.title),
                              subtitle: Text(
                                article.summary,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: IconButton(
                                onPressed: () {
                                  _removeArticle(article.title);
                                },
                                icon: const Icon(Icons.bookmark),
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
            ],
          ),
        ),
      ),
      bottomNavigationBar: HomeBottomNavigation(
        currentIndex: 2,
        onTap: (index) {
          if (index == 0) {
            Navigator.pop(context);
          } else if (index != 2 && index != 3) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('This feature will be available soon.'),
              ),
            );
          } else if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const ProfileScreen()),
            );
          }
        },
      ),
    );
  }
}
