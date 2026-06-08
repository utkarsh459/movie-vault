class Movie {
  final String id;
  final String title;
  final String description;
  final int? tmdbId;
  final String? imdbUrl;
  final String status;
  final List<String> genres;
  final List<String> collections;
  final double rating;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? posterPath;

  Movie({
    required this.id,
    required this.title,
    required this.description,
    required this.tmdbId,
    required this.imdbUrl,
    required this.status,
    required this.genres,
    required this.collections,
    required this.rating,
    required this.createdAt,
    required this.updatedAt,
    required this.posterPath,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['_id'],
      title: json['title'],
      description: json['description'],
      tmdbId: json['tmdbId'],
      imdbUrl: json['imdbUrl'],
      status: json['status'],
      genres: List<String>.from(json['genres']),
      collections: List<String>.from(json['collections']),
      rating: (json['rating'] as num).toDouble(),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : null,
      posterPath: json['posterPath'],
    );
  }
}
