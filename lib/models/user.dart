class AppUser {
  final String uid;
  final String email;
  final String displayName;
  final String? photoURL;
  final List<String> favoriteGenres;
  final List<String> favoriteBookIds;
  final List<String> favoriteMovieIds;
  final DateTime createdAt;
  final DateTime lastLogin;
  final bool isGuest;

  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoURL,
    this.favoriteGenres = const [],
    this.favoriteBookIds = const [],
    this.favoriteMovieIds = const [],
    required this.createdAt,
    required this.lastLogin,
    this.isGuest = false,
  });

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      displayName: map['displayName'] ?? '',
      photoURL: map['photoURL'],
      favoriteGenres: List<String>.from(map['favoriteGenres'] ?? []),
      favoriteBookIds: List<String>.from(map['favoriteBookIds'] ?? []),
      favoriteMovieIds: List<String>.from(map['favoriteMovieIds'] ?? []),
      createdAt: DateTime.parse(
        map['createdAt'] ?? DateTime.now().toIso8601String(),
      ),
      lastLogin: DateTime.parse(
        map['lastLogin'] ?? DateTime.now().toIso8601String(),
      ),
      isGuest: map['isGuest'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'photoURL': photoURL,
      'favoriteGenres': favoriteGenres,
      'favoriteBookIds': favoriteBookIds,
      'favoriteMovieIds': favoriteMovieIds,
      'createdAt': createdAt.toIso8601String(),
      'lastLogin': lastLogin.toIso8601String(),
      'isGuest': isGuest,
    };
  }

  AppUser copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? photoURL,
    List<String>? favoriteGenres,
    List<String>? favoriteBookIds,
    List<String>? favoriteMovieIds,
    DateTime? createdAt,
    DateTime? lastLogin,
    bool? isGuest,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoURL: photoURL ?? this.photoURL,
      favoriteGenres: favoriteGenres ?? this.favoriteGenres,
      favoriteBookIds: favoriteBookIds ?? this.favoriteBookIds,
      favoriteMovieIds: favoriteMovieIds ?? this.favoriteMovieIds,
      createdAt: createdAt ?? this.createdAt,
      lastLogin: lastLogin ?? this.lastLogin,
      isGuest: isGuest ?? this.isGuest,
    );
  }

  factory AppUser.guest() {
    return AppUser(
      uid: 'guest',
      email: 'guest@bookflix.com',
      displayName: 'Invitado',
      createdAt: DateTime.now(),
      lastLogin: DateTime.now(),
      isGuest: true,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppUser && other.uid == uid;
  }

  @override
  int get hashCode => uid.hashCode;
}
