class Article {
  final int id;
  final String title;
  final String body;
  final String category;
  final bool isHot;
  final String imageUrl; // Thêm trường ảnh

  Article({
    required this.id,
    required this.title,
    required this.body,
    this.category = 'Chung',
    this.isHot = false,
    required this.imageUrl,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      id: json['id'],
      title: json['title'],
      body: json['body'],
      category: json['category'] ?? 'Chung',
      isHot: json['isHot'] ?? false,
      imageUrl: json['imageUrl'] ?? 'https://picsum.photos/400/200',
    );
  }
}
