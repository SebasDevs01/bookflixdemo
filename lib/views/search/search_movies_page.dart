import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../providers/movies_provider.dart';
import '../../widgets/search_bar.dart';
import '../../widgets/secure_network_image.dart';
import 'package:go_router/go_router.dart';

class SearchMoviesPage extends HookConsumerWidget {
  const SearchMoviesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = useTextEditingController();
    final state = ref.watch(moviesSearchProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Buscar películas')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SearchField(
              hint: 'Buscar en OMDb',
              controller: controller,
              onSubmitted: (q) {
                ref.read(moviesSearchProvider.notifier).searchTitle(q);
              },
            ),
            const SizedBox(height: 12),
            Expanded(
              child: state.when(
                data: (movie) {
                  if (movie == null) {
                    return const Center(child: Text('Sin resultados'));
                  }
                  return ListView(
                    children: [
                      ListTile(
                        onTap: () => context.push('/movies/${movie.id}', extra: movie),
                        leading: SecureNetworkImage(
                          url: movie.poster,
                          width: 48,
                          height: 64,
                          borderRadius: 8,
                          fallbackIcon: Icons.movie_creation_outlined,
                          iconColor: Colors.grey,
                        ),
                        title: Text(movie.title),
                        subtitle: Text(
                          [
                            if (movie.year != null) movie.year,
                            if (movie.genre != null) movie.genre,
                          ].whereType<String>().join(' • '),
                        ),
                        trailing: movie.rating != null
                            ? _RatingChip(value: movie.rating!)
                            : null,
                      ),
                      if (movie.plot != null)
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Text(movie.plot!),
                        ),
                    ],
                  );
                },
                error: (e, _) => Center(child: Text('Error: $e')),
                loading: () => const Center(child: CircularProgressIndicator()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RatingChip extends StatelessWidget {
  const _RatingChip({required this.value});
  final double value;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text('${value.toStringAsFixed(1)} ★'),
    );
  }
}

// Poster gestionado con SecureNetworkImage
