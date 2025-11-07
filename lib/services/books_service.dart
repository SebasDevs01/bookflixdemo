import 'dart:convert';

import 'package:http/http.dart' as http;

class Book {
  final String id;
  final String title;
  final String? author;
  final String? year;
  final String? category;
  final String? description;
  final String? thumbnail;
  final double? rating;
  final String? workKey; // e.g., /works/OL12345W
  final String? editionKey; // e.g., OL12345M
  final bool? hasFulltext;
  final bool? publicScan;
  final String? iaId; // archive.org identifier

  Book({
    required this.id,
    required this.title,
    this.author,
    this.year,
    this.category,
    this.description,
    this.thumbnail,
    this.rating,
    this.workKey,
    this.editionKey,
    this.hasFulltext,
    this.publicScan,
    this.iaId,
  });

  factory Book.fromOpenLibraryDoc(Map<String, dynamic> json) {
    // Campos típicos de Open Library search.json
    final authors = (json['author_name'] as List?)?.cast<dynamic>().map((e) => e.toString()).toList();
    final subjects = (json['subject'] as List?)?.cast<dynamic>().map((e) => e.toString()).toList();
    final coverId = json['cover_i'];
    String? thumb;
    if (coverId != null) {
      thumb = 'https://covers.openlibrary.org/b/id/$coverId-M.jpg';
    }

    final editionKeys = (json['edition_key'] as List?)?.cast<dynamic>().map((e) => e.toString()).toList();
    final workKey = json['key']?.toString();
    final editionKey = json['cover_edition_key']?.toString() ?? (editionKeys != null && editionKeys.isNotEmpty ? editionKeys.first : null);
    final hasFulltext = (json['has_fulltext'] as bool?) ?? false;
    final publicScan = (json['public_scan_b'] as bool?) ?? false;
    final iaList = (json['ia'] as List?)?.cast<dynamic>().map((e) => e.toString()).toList();
    final iaId = iaList != null && iaList.isNotEmpty ? iaList.first : null;

    return Book(
      id: (workKey ?? editionKey ?? '').toString(),
      title: json['title']?.toString() ?? 'Sin título',
      author: authors == null || authors.isEmpty ? null : authors.join(', '),
      year: (json['first_publish_year']?.toString() ?? json['publish_year']?.toString()),
      category: subjects == null || subjects.isEmpty ? null : subjects.first,
      description: json['subtitle']?.toString(),
      thumbnail: thumb,
      rating: null, // Open Library no expone rating en search
      workKey: workKey,
      editionKey: editionKey,
      hasFulltext: hasFulltext,
      publicScan: publicScan,
      iaId: iaId,
    );
  }
}

class BooksService {
  // Open Library search API (no requiere API key)
  static const _base = 'https://openlibrary.org/search.json';

  Future<List<Book>> searchBooks(String query) async {
    final uri = Uri.parse('$_base?q=${Uri.encodeQueryComponent(query)}');
    final resp = await http.get(uri, headers: {
      'Accept': 'application/json',
    });
    if (resp.statusCode != 200) {
      throw Exception('Error ${resp.statusCode} al consultar Open Library');
    }
    final data = json.decode(resp.body) as Map<String, dynamic>;
    final docs = (data['docs'] as List?) ?? [];
    return docs
        .cast<Map<String, dynamic>>()
        .map(Book.fromOpenLibraryDoc)
        .toList();
  }

  /// Obtiene detalles adicionales (como descripción) desde la API de Works o Editions.
  Future<String?> fetchDescription({String? workKey, String? editionKey}) async {
    // Preferir Work description; si no, intentar edición
    String? desc;
    if (workKey != null && workKey.isNotEmpty) {
      desc = await _fetchDescriptionFrom('https://openlibrary.org$workKey.json');
      if (desc != null && desc.isNotEmpty) return desc;
    }
    if (editionKey != null && editionKey.isNotEmpty) {
      desc = await _fetchDescriptionFrom('https://openlibrary.org/books/$editionKey.json');
    }
    return desc;
  }

  Future<String?> _fetchDescriptionFrom(String url) async {
    final resp = await http.get(Uri.parse(url), headers: {'Accept': 'application/json'});
    if (resp.statusCode != 200) return null;
    final data = json.decode(resp.body);
    if (data is Map<String, dynamic>) {
      final d = data['description'];
      if (d == null) return null;
      if (d is String) return d;
      if (d is Map && d['value'] is String) return d['value'] as String;
    }
    return null;
  }

  /// Construye una URL para leer/descargar según disponibilidad
  String? buildReadOrDownloadUrl(Book b) {
    // Si hay ID de Internet Archive, ir a su página de detalles (ofrece leer/descargar si es público)
    if ((b.publicScan ?? false) && b.iaId != null && b.iaId!.isNotEmpty) {
      return 'https://archive.org/details/${b.iaId}';
    }
    // Fallback: página de edición o de obra en Open Library
    if (b.editionKey != null && b.editionKey!.isNotEmpty) {
      return 'https://openlibrary.org/books/${b.editionKey}';
    }
    if (b.workKey != null && b.workKey!.isNotEmpty) {
      return 'https://openlibrary.org${b.workKey}';
    }
    return null;
  }
}
