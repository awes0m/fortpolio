class Article {
  final String id;
  final String title;
  final String description;
  final String content;
  final String image;
  final String category;
  final String date;
  final String author;
  final String readTime;
  final bool isLinkOnly;
  final String? sourceUrl;
  final String? sourceDomain;
  final bool isPublished;
  final List<String> tags;
  final int likes;
  final String? cveId;
  final String? severity; // Critical, High, Medium, Low, Info

  const Article({
    required this.id,
    required this.title,
    required this.description,
    this.content = '',
    required this.image,
    required this.category,
    required this.date,
    this.author = 'Threat Research Team',
    this.readTime = '4 min read',
    this.isLinkOnly = false,
    this.sourceUrl,
    this.sourceDomain,
    this.isPublished = true,
    this.tags = const [],
    this.likes = 0,
    this.cveId,
    this.severity,
  });

  Article copyWith({
    String? id,
    String? title,
    String? description,
    String? content,
    String? image,
    String? category,
    String? date,
    String? author,
    String? readTime,
    bool? isLinkOnly,
    String? sourceUrl,
    String? sourceDomain,
    bool? isPublished,
    List<String>? tags,
    int? likes,
    String? cveId,
    String? severity,
  }) {
    return Article(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      content: content ?? this.content,
      image: image ?? this.image,
      category: category ?? this.category,
      date: date ?? this.date,
      author: author ?? this.author,
      readTime: readTime ?? this.readTime,
      isLinkOnly: isLinkOnly ?? this.isLinkOnly,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      sourceDomain: sourceDomain ?? this.sourceDomain,
      isPublished: isPublished ?? this.isPublished,
      tags: tags ?? this.tags,
      likes: likes ?? this.likes,
      cveId: cveId ?? this.cveId,
      severity: severity ?? this.severity,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'content': content,
      'image': image,
      'category': category,
      'date': date,
      'author': author,
      'readTime': readTime,
      'isLinkOnly': isLinkOnly,
      'sourceUrl': sourceUrl,
      'sourceDomain': sourceDomain,
      'isPublished': isPublished,
      'tags': tags,
      'likes': likes,
      'cveId': cveId,
      'severity': severity,
    };
  }

  factory Article.fromMap(Map<dynamic, dynamic> map) {
    return Article(
      id: map['id']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      content: map['content']?.toString() ?? '',
      image: map['image']?.toString() ?? 'assets/images/0.png',
      category: map['category']?.toString() ?? 'Threat Intel',
      date: map['date']?.toString() ?? 'Recent',
      author: map['author']?.toString() ?? 'Security Team',
      readTime: map['readTime']?.toString() ?? '3 min read',
      isLinkOnly: map['isLinkOnly'] == true,
      sourceUrl: map['sourceUrl']?.toString(),
      sourceDomain: map['sourceDomain']?.toString(),
      isPublished: map['isPublished'] != false,
      tags: (map['tags'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      likes: (map['likes'] is num) ? (map['likes'] as num).toInt() : 0,
      cveId: map['cveId']?.toString(),
      severity: map['severity']?.toString(),
    );
  }
}
