import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/api_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Offset dragOffset = Offset.zero;
  double swipeThreshold = 100;
  List<Movie> movies = [];
  double get rotation => dragOffset.dx / 300;

  final ApiService apiService = ApiService();

  Future<void> updateStatus(String movieId, String status) async {
    await apiService.updateStatus(movieId, status);
  }

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadMovies();
  }

  Future<void> loadMovies() async {
    print('Loading movies...');

    try {
      final fetchedMovies = await apiService.getMovies();

      print('Movies fetched: ${fetchedMovies.length}');

      fetchedMovies.shuffle();

      setState(() {
        movies = fetchedMovies;
        isLoading = false;
      });
    } catch (e) {
      print('ERROR: $e');

      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: GestureDetector(
          onPanUpdate: (details) {
            setState(() {
              dragOffset += details.delta;
            });
          },
          onPanEnd: (details) {
            if (dragOffset.dx.abs() > swipeThreshold) {
              setState(() {
                dragOffset = Offset(
                  dragOffset.dx > 0 ? 500 : -500,
                  dragOffset.dy,
                );
                Future.delayed(const Duration(milliseconds: 300), () {
                  setState(() {
                    final movie = movies.last;

                    final status = dragOffset.dx > 0 ? 'completed' : 'watching';

                    updateStatus(movie.id, status);

                    movies.removeLast();

                    dragOffset = Offset.zero;
                  });
                });
              });
            } else {
              setState(() {
                dragOffset = Offset.zero;
              });
            }
          },
          child: SizedBox(
            width: 320,
            height: 520,

            child: Stack(
              children: [
                if (dragOffset.dx > 50)
                  const Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      "COMPLETED",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                if (dragOffset.dx < -50)
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "WATCHING",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                for (
                  int i = movies.length > 3 ? movies.length - 3 : 0;
                  i < movies.length;
                  i++
                )
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 300),

                    top: (movies.length - 1 - i) * 10,
                    left: (movies.length - 1 - i) * 10,

                    child: Transform.scale(
                      scale: 1 - ((movies.length - 1 - i) * 0.05),

                      child: i == movies.length - 1
                          ? Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.identity()
                                ..translate(dragOffset.dx, dragOffset.dy)
                                ..rotateZ(rotation),

                              child: card(movies[i].title),
                            )
                          : card(movies[i].title),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget card(String title) {
    return Container(
      alignment: Alignment.center,
      width: 300,
      height: 500,
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        title,
        style: const TextStyle(fontSize: 30, color: Colors.white),
      ),
    );
  }
}
