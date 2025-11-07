import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/genre.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_button.dart';

class GenreSelectionPage extends ConsumerStatefulWidget {
  const GenreSelectionPage({super.key});

  @override
  ConsumerState<GenreSelectionPage> createState() => _GenreSelectionPageState();
}

class _GenreSelectionPageState extends ConsumerState<GenreSelectionPage>
    with TickerProviderStateMixin {
  Set<String> selectedGenres = {};
  late TabController _tabController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _savePreferences() async {
    if (selectedGenres.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor selecciona al menos un género'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await ref
          .read(authProvider.notifier)
          .updateFavoriteGenres(selectedGenres.toList());

      if (mounted) {
        context.go('/home');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar preferencias: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _toggleGenre(String genreId) {
    setState(() {
      if (selectedGenres.contains(genreId)) {
        selectedGenres.remove(genreId);
      } else {
        selectedGenres.add(genreId);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Selecciona tus géneros favoritos'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Películas', icon: Icon(Icons.movie_outlined)),
            Tab(text: 'Libros', icon: Icon(Icons.book_outlined)),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _GenreGrid(
                  genres: GenreData.movieGenres,
                  selectedGenres: selectedGenres,
                  onToggle: _toggleGenre,
                ),
                _GenreGrid(
                  genres: GenreData.bookGenres,
                  selectedGenres: selectedGenres,
                  onToggle: _toggleGenre,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                if (selectedGenres.isNotEmpty) ...[
                  Text(
                    '${selectedGenres.length} géneros seleccionados',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                if (_isLoading)
                  const CircularProgressIndicator()
                else
                  CustomButton(
                    icon: Icons.check,
                    label: 'Continuar',
                    onPressed: _savePreferences,
                    background: Theme.of(context).primaryColor,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GenreGrid extends StatelessWidget {
  const _GenreGrid({
    required this.genres,
    required this.selectedGenres,
    required this.onToggle,
  });

  final List<Genre> genres;
  final Set<String> selectedGenres;
  final Function(String) onToggle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 2.5,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: genres.length,
        itemBuilder: (context, index) {
          final genre = genres[index];
          final isSelected = selectedGenres.contains(genre.id);

          return _GenreCard(
            genre: genre,
            isSelected: isSelected,
            onTap: () => onToggle(genre.id),
          );
        },
      ),
    );
  }
}

class _GenreCard extends StatelessWidget {
  const _GenreCard({
    required this.genre,
    required this.isSelected,
    required this.onTap,
  });

  final Genre genre;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Color(int.parse(genre.color.replaceFirst('#', '0xFF')));

    return Material(
      color: isSelected ? color : color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? color : color.withValues(alpha: 0.3),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Text(genre.icon, style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  genre.name,
                  style: TextStyle(
                    color: isSelected ? Colors.white : color,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    fontSize: 13,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (isSelected)
                Icon(Icons.check_circle, color: Colors.white, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
