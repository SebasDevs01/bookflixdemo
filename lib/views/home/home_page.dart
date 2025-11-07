import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../widgets/custom_card.dart';
import '../../widgets/secure_network_image.dart';
import '../../providers/books_provider.dart';
import '../../providers/movies_provider.dart';
import '../../providers/auth_provider.dart';

class HomePage extends HookConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recs = ref.watch(booksRecommendationsProvider);
    final movieRecs = ref.watch(moviesRecommendationsProvider);
    final currentUser = ref.watch(currentUserProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hola, ${currentUser?.displayName ?? 'Usuario'}',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            children: const [
              _StatCard(title: 'Libros leídos', value: '0'),
              _StatCard(title: 'Películas vistas', value: '0'),
              _StatCard(title: 'En progreso', value: '0'),
              _StatCard(title: 'Favoritos', value: '0'),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Recomendaciones de libros',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 160,
            child: recs.when(
              data: (books) => ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: books.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (ctx, i) => _RecommendationCard(
                  url: books[i].thumbnail,
                  onTap: () => ctx.push('/book', extra: books[i]),
                ),
              ),
              error: (e, _) => Center(child: Text('Error: $e')),
              loading: () => const Center(child: CircularProgressIndicator()),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Recomendaciones de películas',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 160,
            child: movieRecs.when(
              data: (movies) => ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: movies.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (ctx, i) => _RecommendationCard(
                  url: movies[i].poster,
                  fallbackIcon: Icons.movie_creation_outlined,
                  onTap: () =>
                      ctx.push('/movies/${movies[i].id}', extra: movies[i]),
                ),
              ),
              error: (e, _) => Center(child: Text('Error: $e')),
              loading: () => const Center(child: CircularProgressIndicator()),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.title, required this.value});
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            const Spacer(),
            Text(
              value,
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({
    this.url,
    this.fallbackIcon = Icons.menu_book_outlined,
    this.onTap,
  });
  final String? url;
  final IconData fallbackIcon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 3 / 4,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: CustomCard(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              fit: StackFit.expand,
              children: [
                SecureNetworkImage(
                  url: url,
                  fit: BoxFit.cover,
                  fallbackIcon: fallbackIcon,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
