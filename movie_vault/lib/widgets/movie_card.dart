import 'package:flutter/material.dart';
import '../models/movie.dart';

class MovieCard extends StatelessWidget {
  final Movie movie;
  final Function(String) openImdb;
  final Function(String, String) updateCollection;

  const MovieCard({
    super.key,
    required this.movie,
    required this.openImdb,
    required this.updateCollection,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (movie.imdbUrl != null && movie.imdbUrl!.isNotEmpty) {
          openImdb(movie.imdbUrl!);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 250,
              width: double.infinity,
              child: Stack(
                children: [
                  Container(
                    height: 250,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),

                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Text(
                        '⭐ ${movie.rating}',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            Text(
              movie.title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Text(movie.genres.join(', ')),

            const SizedBox(height: 12),

            DropdownButton<String>(
              value: movie.collections.isNotEmpty
                  ? movie.collections.first
                  : 'none',
              items: const [
                DropdownMenuItem(value: 'none', child: Text('None')),
                DropdownMenuItem(value: 'my_list', child: Text('My List')),
                DropdownMenuItem(
                  value: 'most_liked',
                  child: Text('Most Liked'),
                ),
              ],
              onChanged: (value) {
                if (value == null) return;

                updateCollection(movie.id, value);
              },
            ),
          ],
        ),
      ),
    );
  }
}
