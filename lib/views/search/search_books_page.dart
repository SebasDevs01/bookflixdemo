import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../providers/books_provider.dart';
import '../../widgets/search_bar.dart';
import '../../widgets/secure_network_image.dart';
import 'package:go_router/go_router.dart';

class SearchBooksPage extends HookConsumerWidget {
  const SearchBooksPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = useTextEditingController();
    final state = ref.watch(booksSearchProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Buscar libros')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SearchField(
              hint: 'Buscar en Google Books',
              controller: controller,
              onSubmitted: (q) {
                ref.read(booksSearchProvider.notifier).search(q);
              },
            ),
            const SizedBox(height: 12),
            Expanded(
              child: state.when(
                data: (books) => ListView.separated(
                  itemCount: books.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final b = books[i];
                    return ListTile(
                      onTap: () => context.push('/book', extra: b),
                      leading: SecureNetworkImage(
                        url: b.thumbnail,
                        width: 48,
                        height: 64,
                        borderRadius: 8,
                        fallbackIcon: Icons.book,
                        iconColor: Colors.grey,
                      ),
                      title: Text(b.title),
                      subtitle: Text(
                        [
                          if (b.author != null) b.author,
                          if (b.year != null) b.year,
                          if (b.category != null) b.category,
                        ].whereType<String>().join(' • '),
                      ),
                      trailing: b.rating != null
                          ? _RatingChip(value: b.rating!)
                          : null,
                    );
                  },
                ),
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

// Portada gestionada con SecureNetworkImage
