class Book {
  final int id;
  final String title;
  final String author;
  final String description;
  final String coverImage;
  final String genre;
  final double rating;
  final int totalPages;
  bool isFavorite;

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.description,
    required this.coverImage,
    required this.genre,
    required this.rating,
    required this.totalPages,
    required this.isFavorite,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'],
      title: json['title'] ?? '',
      author: json['author'] ?? '',
      description: json['description'] ?? '',
      coverImage: json['coverImage'] ?? '',
      genre: json['genre'] ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
      totalPages: json['totalPages'] ?? 0,
      isFavorite: json['isFavorite'] ?? false,
    );
  }
}