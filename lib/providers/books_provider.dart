import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../services/books_service.dart';

final booksServiceProvider = Provider((ref) => BooksService());

class BooksSearchNotifier extends AsyncNotifier<List<Book>> {
  @override
  Future<List<Book>> build() async => [];

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      state = const AsyncValue.data([]);
      return;
    }
    state = const AsyncValue.loading();
    try {
      final svc = ref.read(booksServiceProvider);
      final result = await svc.searchBooks(query);
      state = AsyncValue.data(result);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final booksSearchProvider =
    AsyncNotifierProvider<BooksSearchNotifier, List<Book>>(
      () => BooksSearchNotifier(),
    );

// Recomendaciones iniciales (puedes ajustar el query base según tu Figma)
class BooksRecommendationsNotifier extends AsyncNotifier<List<Book>> {
  @override
  Future<List<Book>> build() async {
    final svc = ref.read(booksServiceProvider);
    // Consulta base: los más populares (ejemplo usando "subject:fiction")
    try {
      final recs = await svc.searchBooks('subject:fiction');
      // Limitar a 10 para carrusel
      return recs.take(10).toList();
    } catch (_) {
      return [];
    }
  }
}

final booksRecommendationsProvider = AsyncNotifierProvider<BooksRecommendationsNotifier, List<Book>>(
  () => BooksRecommendationsNotifier(),
);

/// Cache de descripciones por (workKey, editionKey) usando Riverpod family
final bookDescriptionProvider = FutureProvider.family<String?, (String?, String?)>((ref, keys) async {
  final svc = ref.read(booksServiceProvider);
  final (workKey, editionKey) = keys;
  return svc.fetchDescription(workKey: workKey, editionKey: editionKey);
});
