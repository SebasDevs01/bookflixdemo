import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../services/movies_service.dart';

final moviesServiceProvider = Provider((ref) => MoviesService());

class MoviesSearchNotifier extends AsyncNotifier<Movie?> {
  @override
  Future<Movie?> build() async => null;

  Future<void> searchTitle(String query) async {
    if (query.trim().isEmpty) {
      state = const AsyncValue.data(null);
      return;
    }
    state = const AsyncValue.loading();
    try {
      final svc = ref.read(moviesServiceProvider);
      final result = await svc.searchByTitle(query);
      state = AsyncValue.data(result);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final moviesSearchProvider =
    AsyncNotifierProvider<MoviesSearchNotifier, Movie?>(
      () => MoviesSearchNotifier(),
    );

// Recomendaciones de películas (semilla de títulos populares)
class MoviesRecommendationsNotifier extends AsyncNotifier<List<Movie>> {
  @override
  Future<List<Movie>> build() async {
    final seeds = <String>[
      'Inception',
      'The Matrix',
      'Interstellar',
      'Fight Club',
      'The Godfather',
      'Pulp Fiction',
      'The Dark Knight',
      'Forrest Gump',
      'The Shawshank Redemption',
      'The Lord of the Rings',
    ];
    final svc = ref.read(moviesServiceProvider);
    final List<Movie> out = [];
    for (final t in seeds) {
      try {
        final m = await svc.searchByTitle(t);
        if (m != null) out.add(m);
      } catch (_) {
        // ignorar título fallido
      }
    }
    return out.take(10).toList();
  }
}

final moviesRecommendationsProvider =
    AsyncNotifierProvider<MoviesRecommendationsNotifier, List<Movie>>(
  () => MoviesRecommendationsNotifier(),
);

/// Cache de detalles de película por imdbId (o título si no existe)
final movieDetailsProvider = FutureProvider.family<Movie?, String>((ref, key) async {
  final svc = ref.read(moviesServiceProvider);
  if (key.startsWith('tt')) {
    // imdb id típico: tt1234567
    return svc.searchById(key);
  } else {
    return svc.searchByTitle(key);
  }
});
