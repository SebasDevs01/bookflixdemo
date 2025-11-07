class Genre {
  final String id;
  final String name;
  final String icon;
  final String color;

  const Genre({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });

  factory Genre.fromMap(Map<String, dynamic> map) {
    return Genre(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      icon: map['icon'] ?? '',
      color: map['color'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'color': color,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Genre && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

class GenreData {
  static const List<Genre> movieGenres = [
    Genre(id: '28', name: 'Acción', icon: '💥', color: '#FF6B35'),
    Genre(id: '12', name: 'Aventura', icon: '🗺️', color: '#4ECDC4'),
    Genre(id: '16', name: 'Animación', icon: '🎨', color: '#45B7D1'),
    Genre(id: '35', name: 'Comedia', icon: '😂', color: '#FFA07A'),
    Genre(id: '80', name: 'Crimen', icon: '🔍', color: '#6C5CE7'),
    Genre(id: '99', name: 'Documental', icon: '📽️', color: '#A0522D'),
    Genre(id: '18', name: 'Drama', icon: '🎭', color: '#FF7675'),
    Genre(id: '10751', name: 'Familiar', icon: '👨‍👩‍👧‍👦', color: '#00B894'),
    Genre(id: '14', name: 'Fantasía', icon: '🧙‍♂️', color: '#9B59B6'),
    Genre(id: '36', name: 'Historia', icon: '📚', color: '#D63031'),
    Genre(id: '27', name: 'Terror', icon: '👻', color: '#2D3436'),
    Genre(id: '10402', name: 'Música', icon: '🎵', color: '#E17055'),
    Genre(id: '9648', name: 'Misterio', icon: '🔍', color: '#636E72'),
    Genre(id: '10749', name: 'Romance', icon: '💕', color: '#FD79A8'),
    Genre(id: '878', name: 'Ciencia Ficción', icon: '🚀', color: '#74B9FF'),
    Genre(id: '10770', name: 'Película de TV', icon: '📺', color: '#FDCB6E'),
    Genre(id: '53', name: 'Thriller', icon: '⚡', color: '#E84393'),
    Genre(id: '10752', name: 'Guerra', icon: '⚔️', color: '#636E72'),
    Genre(id: '37', name: 'Western', icon: '🤠', color: '#DDA0DD'),
  ];

  static const List<Genre> bookGenres = [
    Genre(id: 'fiction', name: 'Ficción', icon: '📖', color: '#FF6B35'),
    Genre(id: 'mystery', name: 'Misterio', icon: '🔍', color: '#6C5CE7'),
    Genre(id: 'romance', name: 'Romance', icon: '💕', color: '#FD79A8'),
    Genre(id: 'science-fiction', name: 'Ciencia Ficción', icon: '🚀', color: '#74B9FF'),
    Genre(id: 'fantasy', name: 'Fantasía', icon: '🧙‍♂️', color: '#9B59B6'),
    Genre(id: 'biography', name: 'Biografía', icon: '👤', color: '#00B894'),
    Genre(id: 'history', name: 'Historia', icon: '📚', color: '#D63031'),
    Genre(id: 'self-help', name: 'Autoayuda', icon: '💪', color: '#00CEC9'),
    Genre(id: 'business', name: 'Negocios', icon: '💼', color: '#2D3436'),
    Genre(id: 'health', name: 'Salud', icon: '🏥', color: '#00B894'),
    Genre(id: 'cooking', name: 'Cocina', icon: '🍳', color: '#E17055'),
    Genre(id: 'art', name: 'Arte', icon: '🎨', color: '#45B7D1'),
    Genre(id: 'philosophy', name: 'Filosofía', icon: '🤔', color: '#636E72'),
    Genre(id: 'psychology', name: 'Psicología', icon: '🧠', color: '#A29BFE'),
    Genre(id: 'religion', name: 'Religión', icon: '⛪', color: '#FDCB6E'),
    Genre(id: 'technology', name: 'Tecnología', icon: '💻', color: '#74B9FF'),
    Genre(id: 'travel', name: 'Viajes', icon: '✈️', color: '#4ECDC4'),
    Genre(id: 'children', name: 'Infantil', icon: '🧸', color: '#FFA07A'),
    Genre(id: 'young-adult', name: 'Juvenil', icon: '🌟', color: '#FF7675'),
    Genre(id: 'thriller', name: 'Thriller', icon: '⚡', color: '#E84393'),
  ];

  static Genre? getMovieGenreById(String id) {
    try {
      return movieGenres.firstWhere((genre) => genre.id == id);
    } catch (e) {
      return null;
    }
  }

  static Genre? getBookGenreById(String id) {
    try {
      return bookGenres.firstWhere((genre) => genre.id == id);
    } catch (e) {
      return null;
    }
  }
}