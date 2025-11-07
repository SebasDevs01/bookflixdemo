import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../models/genre.dart';
import '../../widgets/custom_button.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final isGuest = ref.watch(isGuestProvider);
    final authNotifier = ref.watch(authProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (user != null) ...[
            // Avatar y nombre
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundImage: user.photoURL != null
                        ? NetworkImage(user.photoURL!)
                        : null,
                    child: user.photoURL == null
                        ? Icon(
                            isGuest ? Icons.person_outline : Icons.person,
                            size: 40,
                          )
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user.displayName,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (!isGuest) ...[
                    const SizedBox(height: 4),
                    Text(
                      user.email,
                      style: TextStyle(
                        color: Theme.of(context).textTheme.bodySmall?.color,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Información de cuenta
            const _SectionTitle('Información de cuenta'),
            _LabeledText(
              label: 'Tipo de cuenta',
              value: isGuest ? 'Invitado' : 'Google',
            ),
            if (!isGuest) ...[
              _LabeledText(label: 'Email', value: user.email),
              _LabeledText(
                label: 'Miembro desde',
                value: _formatDate(user.createdAt),
              ),
            ],

            const SizedBox(height: 16),

            // Géneros favoritos
            const _SectionTitle('Géneros favoritos'),
            if (user.favoriteGenres.isNotEmpty)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: user.favoriteGenres.map((genreId) {
                  final movieGenre = GenreData.getMovieGenreById(genreId);
                  final bookGenre = GenreData.getBookGenreById(genreId);
                  final genre = movieGenre ?? bookGenre;

                  return _Chip(
                    text: genre?.name ?? genreId,
                    icon: genre?.icon,
                    color: genre?.color,
                  );
                }).toList(),
              )
            else
              const Text('No has seleccionado géneros favoritos'),

            if (!isGuest) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => context.push('/genre-selection'),
                child: const Text('Editar géneros favoritos'),
              ),
            ],

            const SizedBox(height: 16),

            // Estadísticas
            const _SectionTitle('Estadísticas'),
            _StatRow(
              label: 'Libros favoritos',
              value: user.favoriteBookIds.length.toString(),
            ),
            _StatRow(
              label: 'Películas favoritas',
              value: user.favoriteMovieIds.length.toString(),
            ),

            const SizedBox(height: 24),

            // Botones de acción
            if (!isGuest) ...[
              CustomButton(
                icon: Icons.edit,
                label: 'Editar géneros favoritos',
                onPressed: () => context.push('/genre-selection'),
                background: Theme.of(context).primaryColor,
              ),
              const SizedBox(height: 12),
            ],

            CustomButton(
              icon: Icons.logout,
              label: isGuest ? 'Cambiar a cuenta registrada' : 'Cerrar sesión',
              onPressed: () async {
                final shouldSignOut = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(isGuest ? 'Cambiar cuenta' : 'Cerrar sesión'),
                    content: Text(
                      isGuest
                          ? '¿Deseas cambiar a una cuenta registrada?'
                          : '¿Estás seguro de que deseas cerrar sesión?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text('Cancelar'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: const Text('Confirmar'),
                      ),
                    ],
                  ),
                );

                if (shouldSignOut == true) {
                  await authNotifier.signOut();
                  if (context.mounted) {
                    context.go('/');
                  }
                }
              },
              background: Colors.red,
            ),

            if (!isGuest) ...[
              const SizedBox(height: 12),
              TextButton(
                onPressed: () async {
                  final shouldDelete = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Eliminar cuenta'),
                      content: const Text(
                        '¿Estás seguro de que deseas eliminar tu cuenta? '
                        'Esta acción no se puede deshacer.',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: const Text('Cancelar'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.red,
                          ),
                          child: const Text('Eliminar'),
                        ),
                      ],
                    ),
                  );

                  if (shouldDelete == true) {
                    await authNotifier.deleteAccount();
                    if (context.mounted) {
                      context.go('/');
                    }
                  }
                },
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Eliminar cuenta'),
              ),
            ],
          ] else ...[
            const Center(child: CircularProgressIndicator()),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'enero',
      'febrero',
      'marzo',
      'abril',
      'mayo',
      'junio',
      'julio',
      'agosto',
      'septiembre',
      'octubre',
      'noviembre',
      'diciembre',
    ];

    return '${date.day} de ${months[date.month - 1]} de ${date.year}';
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        text,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _LabeledText extends StatelessWidget {
  const _LabeledText({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.all(12),
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Theme.of(context).brightness == Brightness.dark
                ? const Color(0xFF1E293B)
                : Colors.grey[100],
          ),
          child: Text(value),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text, this.icon, this.color});
  final String text;
  final String? icon;
  final String? color;

  @override
  Widget build(BuildContext context) {
    Color chipColor = Colors.grey;
    if (color != null) {
      try {
        chipColor = Color(int.parse(color!.replaceFirst('#', '0xFF')));
      } catch (e) {
        chipColor = Colors.grey;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: chipColor.withValues(alpha: 0.1),
        border: Border.all(color: chipColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Text(icon!, style: const TextStyle(fontSize: 16)),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(color: chipColor, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.label, required this.value});
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
