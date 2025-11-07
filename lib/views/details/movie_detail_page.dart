import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../services/movies_service.dart';
import '../../widgets/secure_network_image.dart';

class MovieDetailPage extends StatelessWidget {
  const MovieDetailPage({super.key, required this.movie});
  final Movie movie;

  @override
  Widget build(BuildContext context) {
    final svc = MoviesService();
    final external = svc.buildExternalUrl(movie);
    return Scaffold(
      appBar: AppBar(title: Text(movie.title, overflow: TextOverflow.ellipsis)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SecureNetworkImage(
                url: movie.poster,
                width: 96,
                height: 128,
                borderRadius: 12,
                fallbackIcon: Icons.movie_creation_outlined,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(movie.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text([
                      if (movie.year != null) movie.year!,
                      if (movie.genre != null) movie.genre!,
                    ].join(' • ')),
                    const SizedBox(height: 8),
                    if (movie.rating != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.amber.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text('${movie.rating!.toStringAsFixed(1)} ★'),
                      ),
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 16),
          const Text('Sinopsis', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(movie.plot ?? '—'),
          if (external != null) ...[
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () async {
                await launchUrl(Uri.parse(external), mode: LaunchMode.externalApplication);
              },
              icon: const Icon(Icons.open_in_new),
              label: const Text('Más información'),
            ),
          ],
        ],
      ),
    );
  }
}
