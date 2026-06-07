class Book {
  final String id;
  final String title;
  final String author;
  final String category;
  final String imageUrl;
  final String description;
  final int stock;
  final double averageRating;
  final DateTime createdAt;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.imageUrl,
    required this.description,
    required this.stock,
    required this.averageRating,
    required this.createdAt,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      author: json['author'] ?? '',
      category: json['category'] ?? '',
      imageUrl: json['imageUrl'] ?? 'assets/images/books/placeholder.png',
      description: json['description'] ?? '',
      stock: json['stock'] is int
          ? json['stock'] as int
          : int.tryParse(json['stock']?.toString() ?? '') ?? 0,
      averageRating: json['average_rating'] is num
          ? (json['average_rating'] as num).toDouble()
          : double.tryParse(json['average_rating']?.toString() ?? '') ?? 0.0,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'author': author,
    'category': category,
    'imageUrl': imageUrl,
    'description': description,
    'stock': stock,
    'average_rating': averageRating,
    'created_at': createdAt.toIso8601String(),
  };
}
