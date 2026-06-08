import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/api_service.dart';
import 'package:url_launcher/url_launcher.dart';
import '../widgets/movie_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  final ApiService apiService = ApiService();

  List<Movie> movies = [];

  bool isLoading = true;

  // Swipe state
  Offset _dragOffset = Offset.zero;
  bool _isDragging = false;
  bool _isAnimating = false;
  late AnimationController _animController;
  Offset _animStart = Offset.zero;
  Offset _animEnd = Offset.zero;

  static const double _swipeThreshold = 100.0;
  static const double _maxRotation = 0.08;

  double get _rotation =>
      (_dragOffset.dx / 300).clamp(-_maxRotation, _maxRotation);

  Future<void> openImdb(String url) async {
    await launchUrl(Uri.parse(url));
  }

  Future<void> updateStatus(String movieId, String status) async {
    await apiService.updateStatus(movieId, status);
  }

  @override
  void initState() {
    super.initState();

    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _animController.addListener(_onAnimUpdate);

    loadMovies();
  }

  @override
  void dispose() {
    _animController.removeListener(_onAnimUpdate);
    _animController.dispose();
    super.dispose();
  }

  void _onAnimUpdate() {
    if (!_isAnimating) return;
    setState(() {
      _dragOffset = Offset.lerp(_animStart, _animEnd, _animController.value)!;
    });
  }

  Future<void> loadMovies() async {
    print('Loading movies...');

    final fetchedMovies = await apiService.getMovies();

    fetchedMovies.shuffle();

    print('Movies fetched: ${fetchedMovies.length}');

    setState(() {
      movies = fetchedMovies;
      isLoading = false;
    });
  }

  void _onPanStart(DragStartDetails details) {
    if (_isAnimating) return;
    _isDragging = true;
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (!_isDragging) return;
    setState(() {
      _dragOffset += details.delta;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (!_isDragging) return;
    _isDragging = false;

    if (_dragOffset.dx.abs() > _swipeThreshold) {
      _animateCardOffScreen();
    } else {
      _animateCardBack();
    }
  }

  void _animateCardBack() {
    _isAnimating = true;
    _animStart = _dragOffset;
    _animEnd = Offset.zero;
    _animController.duration = const Duration(milliseconds: 350);
    _animController
      ..reset()
      ..forward().then((_) {
        if (!mounted) return;
        setState(() {
          _dragOffset = Offset.zero;
          _isAnimating = false;
        });
      });
  }

  void _animateCardOffScreen() {
    _isAnimating = true;
    _animStart = _dragOffset;
    final dir = _dragOffset.dx.sign;
    _animEnd = Offset(dir * 600, _dragOffset.dy * 2 + 100);
    _animController.duration = const Duration(milliseconds: 300);
    _animController
      ..reset()
      ..forward().then((_) {
        if (!mounted) return;
        _onCardDismissed();
      });
  }

  void _onCardDismissed() {
    final dir = _dragOffset.dx.sign;
    final status = dir >= 0 ? 'completed' : 'watching';
    final movie = movies.last;

    updateStatus(movie.id, status);

    setState(() {
      movies.removeLast();
      _dragOffset = Offset.zero;
      _isAnimating = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Padding(
        padding: const EdgeInsets.all(48),
        child: Center(
          child: Stack(
            children: [
              // Bottom cards (non-interactive, stacked)
              for (
                int i = movies.length - 2;
                i >= 0 && i >= movies.length - 3;
                i--
              )
                Positioned(
                  top: (movies.length - 1 - i) * 12,
                  left: (movies.length - 1 - i) * 12,
                  right: (movies.length - 1 - i) * 12,
                  child: MovieCard(
                    movie: movies[i],
                    openImdb: (url) => openImdb(url),
                    updateCollection: (movieId, collection) async {
                      await apiService.updateCollection(movieId, collection);
                    },
                  ),
                ),
              // Top card (interactive, swipeable)
              if (movies.isNotEmpty)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Transform(
                    transform: Matrix4.identity()
                      ..setTranslationRaw(_dragOffset.dx, _dragOffset.dy, 0)
                      ..rotateZ(_rotation),
                    alignment: Alignment.center,
                    child: GestureDetector(
                      onPanStart: _onPanStart,
                      onPanUpdate: _onPanUpdate,
                      onPanEnd: _onPanEnd,
                      child: MovieCard(
                        movie: movies.last,
                        openImdb: (url) => openImdb(url),
                        updateCollection: (movieId, collection) async {
                          await apiService.updateCollection(
                            movieId,
                            collection,
                          );
                          setState(() {
                            final movie = movies.firstWhere(
                              (m) => m.id == movieId,
                            );
                            movie.collections.clear();
                            if (collection != 'none') {
                              movie.collections.add(collection);
                            }
                          });
                        },
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
