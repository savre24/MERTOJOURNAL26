class Post {
  final int id;
  final String date;
  final String title;
  final String content;
  final String excerpt;
  final String link;
  final String? featuredImageUrl;
  final String authorName;
  final String categoryName;

  Post({
    required this.id,
    required this.date,
    required this.title,
    required this.content,
    required this.excerpt,
    required this.link,
    this.featuredImageUrl,
    required this.authorName,
    this.categoryName = 'NEWS',
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    String? imageUrl;
    if (json['_embedded'] != null &&
        json['_embedded']['wp:featuredmedia'] != null &&
        (json['_embedded']['wp:featuredmedia'] as List).isNotEmpty) {
      imageUrl = json['_embedded']['wp:featuredmedia'][0]['source_url'];
    }

    String author = 'Unknown';
    if (json['_embedded'] != null &&
        json['_embedded']['author'] != null &&
        (json['_embedded']['author'] as List).isNotEmpty) {
      author = json['_embedded']['author'][0]['name'];
    }

    String category = 'News';
    if (json['_embedded'] != null &&
        json['_embedded']['wp:term'] != null) {
      final terms = json['_embedded']['wp:term'] as List;
      if (terms.isNotEmpty) {
        final firstTermList = terms[0] as List; // Taxonomy 0 is usually categories
        if (firstTermList.isNotEmpty) {
           category = firstTermList[0]['name'];
           // Uppercase for style
           category = category.toUpperCase();
        }
      }
    }

    return Post(
      id: json['id'] as int,
      date: json['date'] as String,
      title: json['title']['rendered'] as String,
      content: json['content']['rendered'] as String,
      excerpt: json['excerpt']['rendered'] as String,
      link: json['link'] as String,
      featuredImageUrl: imageUrl,
      authorName: author,
      categoryName: category,
    );
  }
}
