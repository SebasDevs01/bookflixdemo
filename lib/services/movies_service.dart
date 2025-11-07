import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_keys.dart';

class Movie {
  final String id;
  final String title;
  final String? year;
  final String? genre;
  final String? plot;
  final String? poster;
  final double? rating; // IMDB rating
  final String? imdbId;
  final String? website;

  Movie({
    required this.id,
    required this.title,
    this.year,
    this.genre,
    this.plot,
    this.poster,
    this.rating,
    this.imdbId,
    this.website,
  });

  factory Movie.fromOmdb(Map<String, dynamic> json) {
    final rating = double.tryParse((json['imdbRating'] ?? '').toString());
    return Movie(
      id: json['imdbID']?.toString() ?? json['Title']?.toString() ?? '',
      title: json['Title']?.toString() ?? 'Sin título',
      year: json['Year']?.toString(),
      genre: json['Genre']?.toString(),
      plot: json['Plot']?.toString(),
      poster: json['Poster']?.toString(),
      rating: rating,
      imdbId: json['imdbID']?.toString(),
      website: json['Website']?.toString(),
    );
  }
}

class MoviesService {
  static const _base = 'https://www.omdbapi.com/';

  Future<Movie?> searchByTitle(String title) async {
    final uri = Uri.parse(
      '$_base?apikey=${ApiKeys.omdb}&t=${Uri.encodeQueryComponent(title)}&plot=full',
    );
    final resp = await http.get(uri);
    if (resp.statusCode != 200) {
      throw Exception('Error ${resp.statusCode} al consultar OMDb');
    }
    final data = json.decode(resp.body) as Map<String, dynamic>;
    if (data['Response'] == 'False') return null;
    return Movie.fromOmdb(data);
  }

  Future<Movie?> searchById(String imdbId) async {
    final uri = Uri.parse(
      '$_base?apikey=${ApiKeys.omdb}&i=${Uri.encodeQueryComponent(imdbId)}&plot=full',
    );
    final resp = await http.get(uri);
    if (resp.statusCode != 200) {
      throw Exception('Error ${resp.statusCode} al consultar OMDb');
    }
    final data = json.decode(resp.body) as Map<String, dynamic>;
    if (data['Response'] == 'False') return null;
    return Movie.fromOmdb(data);
  }

  /// Construye una URL externa útil para ver más información.
  /// Preferimos Website si está disponible, si no, la página de IMDb.
  String? buildExternalUrl(Movie m) {
    if (m.website != null && m.website!.isNotEmpty && m.website != 'N/A') {
      final site = m.website!;
      // Asegurar https
      return site.startsWith('http') ? site.replaceFirst('http://', 'https://') : 'https://$site';
    }
    if (m.imdbId != null && m.imdbId!.isNotEmpty) {
      return 'https://www.imdb.com/title/${m.imdbId}/';
    }
    return null;
  }
}
