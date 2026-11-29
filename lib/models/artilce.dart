


class Article {
  final String title;
  final String summary;
  final String? imageUrl;
  final String articleUrl;
  final String category;

  const Article({
    required this.title,
    required this.summary,
    this.imageUrl,
    required this.articleUrl,
    this.category = 'General',
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    final thumbnail = json['thumbnail'] as Map<String, dynamic>?;
    final contentUrls =
        json['content_urls'] as Map<String, dynamic>?;
    final desktop =
        contentUrls?['desktop'] as Map<String, dynamic>?;

    return Article(
      title: json['title'] as String? ?? 'Untitled',
      summary: json['extract'] as String? ?? '',
      imageUrl: thumbnail?['source'] as String?,
      articleUrl: desktop?['page'] as String? ?? '',
    );
  }
}
class ArticleSection {
  final String heading;
  final String content;

  const ArticleSection({
    required this.heading,
    required this.content,
  });
}
