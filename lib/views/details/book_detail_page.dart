import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../services/books_service.dart';
import '../../widgets/secure_network_image.dart';
import '../../providers/books_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_button.dart';
import '../reader/book_reader_page.dart';

class BookDetailPage extends StatefulHookConsumerWidget {
  const BookDetailPage({super.key, required this.book});
  final Book book;

  @override
  ConsumerState<BookDetailPage> createState() => _BookDetailPageState();
}

class _BookDetailPageState extends ConsumerState<BookDetailPage> {
  String? _description;
  String? _downloadUrl;
  final BooksService _svc = BooksService();

  @override
  void initState() {
    super.initState();
    _downloadUrl = _svc.buildReadOrDownloadUrl(widget.book);
    _loadDescription();
  }

  Future<void> _loadDescription() async {
    try {
      final desc = await _svc.fetchDescription(
        workKey: widget.book.workKey,
        editionKey: widget.book.editionKey,
      );
      if (!mounted) return;
      setState(() => _description = desc);
    } catch (_) {
      // Silenciar errores y dejar fallback
    }
  }

  Future<void> _launchDownload() async {
    if (_downloadUrl == null) return;
    final uri = Uri.parse(_downloadUrl!);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    // Leer del cache de Riverpod; si aún no está, fallback al estado local que cargamos en init.
    final cached = ref.watch(
      bookDescriptionProvider((book.workKey, book.editionKey)),
    );
    cached.whenData((value) {
      if (value != null &&
          value.isNotEmpty &&
          value != _description &&
          mounted) {
        setState(() => _description = value);
      }
    });
    return Scaffold(
      appBar: AppBar(title: Text(book.title, overflow: TextOverflow.ellipsis)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SecureNetworkImage(
                url: book.thumbnail,
                width: 96,
                height: 128,
                borderRadius: 12,
                fallbackIcon: Icons.menu_book_outlined,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (book.author != null) Text(book.author!),
                    const SizedBox(height: 4),
                    Text(
                      [
                        if (book.year != null) book.year!,
                        if (book.category != null) book.category!,
                      ].join(' • '),
                    ),
                    const SizedBox(height: 8),
                    if (book.rating != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.amber.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text('${book.rating!.toStringAsFixed(1)} ★'),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Descripción',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          if (_description == null &&
              (book.description == null || book.description!.trim().isEmpty))
            const LinearProgressIndicator(minHeight: 3),
          const SizedBox(height: 6),
          Text(
            _description?.trim().isNotEmpty == true
                ? _description!.trim()
                : (book.description?.trim().isNotEmpty == true
                      ? book.description!.trim()
                      : '—'),
          ),
          if (_downloadUrl != null) ...[
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    icon: Icons.menu_book,
                    label: 'Leer en la app',
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => BookReaderPage(book: book),
                        ),
                      );
                    },
                    background: Theme.of(context).primaryColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    icon: Icons.download_outlined,
                    label: 'Descargar',
                    onPressed: _launchDownload,
                    background: Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _FavoriteButton(book: book),
          ],
        ],
      ),
    );
  }
}

class _FavoriteButton extends ConsumerStatefulWidget {
  final Book book;

  const _FavoriteButton({required this.book});

  @override
  ConsumerState<_FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends ConsumerState<_FavoriteButton> {
  bool _isFavorite = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _checkIfFavorite();
  }

  Future<void> _checkIfFavorite() async {
    final authNotifier = ref.read(authProvider.notifier);
    final isFav = await authNotifier.isBookFavorite(widget.book.id);
    if (mounted) {
      setState(() => _isFavorite = isFav);
    }
  }

  Future<void> _toggleFavorite() async {
    setState(() => _isLoading = true);

    try {
      final authNotifier = ref.read(authProvider.notifier);

      if (_isFavorite) {
        await authNotifier.removeBookFromFavorites(widget.book.id);
      } else {
        await authNotifier.addBookToFavorites(widget.book.id);
      }

      setState(() => _isFavorite = !_isFavorite);

      final message = _isFavorite
          ? 'Libro agregado a favoritos'
          : 'Libro removido de favoritos';

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isGuest = ref.watch(isGuestProvider);

    if (isGuest) {
      return CustomButton(
        icon: Icons.person_add,
        label: 'Regístrate para guardar favoritos',
        onPressed: () {
          // Navegar a login
        },
        background: Colors.orange,
      );
    }

    return CustomButton(
      icon: _isFavorite ? Icons.favorite : Icons.favorite_border,
      label: _isFavorite ? 'Quitar de favoritos' : 'Agregar a favoritos',
      onPressed: _isLoading ? null : _toggleFavorite,
      background: _isFavorite ? Colors.red : Colors.grey,
    );
  }
}
