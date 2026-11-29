
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/artilce.dart';

class SavedArticlesService {
  Future<void> saveArticle(
    Article article, {
    String? category,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final savedArticles = prefs.getStringList('saved_articles') ?? [];

    final articleJson = jsonEncode({
      'title': article.title,
      'summary': article.summary,
      'imageUrl': article.imageUrl,
      'articleUrl': article.articleUrl,
      'category': category ?? article.category,
    });

    final alreadySaved = savedArticles.any((item) {
      final decoded = jsonDecode(item);
      return decoded['title'] == article.title;
    });

    if (!alreadySaved) {
      savedArticles.add(articleJson);
      await prefs.setStringList('saved_articles', savedArticles);
    }
  }

  Future<List<Article>> getSavedArticles() async {
    final prefs = await SharedPreferences.getInstance();

    final savedArticles = prefs.getStringList('saved_articles') ?? [];

    return savedArticles.map((item) {
      final decoded = jsonDecode(item) as Map<String, dynamic>;

      return Article(
        title: decoded['title'] as String,
        summary: decoded['summary'] as String,
        imageUrl: decoded['imageUrl'] as String?,
        articleUrl: decoded['articleUrl'] as String,
        category: decoded['category'] as String? ?? 'General',
      );
    }).toList();
  }

  Future<void> removeArticle(String articleTitle) async {
    final prefs = await SharedPreferences.getInstance();

    final savedArticles = prefs.getStringList('saved_articles') ?? [];

    savedArticles.removeWhere((item) {
      final decoded = jsonDecode(item) as Map<String, dynamic>;
      return decoded['title'] == articleTitle;
    });

    await prefs.setStringList('saved_articles', savedArticles);
  }

  Future<bool> isArticleSaved(String articleTitle) async {
    final prefs = await SharedPreferences.getInstance();

    final savedArticles = prefs.getStringList('saved_articles') ?? [];

    return savedArticles.any((item) {
      final decoded = jsonDecode(item) as Map<String, dynamic>;
      return decoded['title'] == articleTitle;
    });
  }
}
