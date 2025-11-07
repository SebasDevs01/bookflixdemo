import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

// Provider del servicio de autenticación
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

// Estado de autenticación
enum AuthState { initial, loading, authenticated, unauthenticated, error }

// Clase para manejar el estado de autenticación
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._authService) : super(AuthState.initial) {
    _init();
  }

  final AuthService _authService;
  AppUser? _currentUser;
  String? _errorMessage;

  AppUser? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;

  Future<void> _init() async {
    state = AuthState.loading;

    try {
      final isLoggedIn = await _authService.isLoggedIn();
      final isGuest = await _authService.isGuestMode();

      if (isLoggedIn) {
        if (isGuest) {
          _currentUser = AppUser.guest();
          state = AuthState.authenticated;
        } else {
          _currentUser = await _authService.currentAppUser;
          if (_currentUser != null) {
            state = AuthState.authenticated;
          } else {
            state = AuthState.unauthenticated;
          }
        }
      } else {
        state = AuthState.unauthenticated;
      }
    } catch (e) {
      _errorMessage = e.toString();
      state = AuthState.error;
    }
  }

  Future<void> signInWithGoogle() async {
    state = AuthState.loading;
    _errorMessage = null;

    try {
      final user = await _authService.signInWithGoogle();
      if (user != null) {
        _currentUser = user;
        state = AuthState.authenticated;
      } else {
        // Usuario canceló el inicio de sesión
        state = AuthState.unauthenticated;
      }
    } catch (e) {
      _errorMessage = 'Error al iniciar sesión con Google: ${e.toString()}';
      state = AuthState.error;
    }
  }

  Future<void> registerWithGoogle() async {
    state = AuthState.loading;
    _errorMessage = null;

    try {
      final user = await _authService.registerWithGoogle();
      if (user != null) {
        _currentUser = user;
        state = AuthState.authenticated;
      } else {
        _errorMessage = 'Error al registrarse con Google';
        state = AuthState.error;
      }
    } catch (e) {
      _errorMessage = e.toString();
      state = AuthState.error;
    }
  }

  Future<void> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    state = AuthState.loading;
    _errorMessage = null;

    try {
      final user = await _authService.signInWithEmailPassword(
        email: email,
        password: password,
      );
      if (user != null) {
        _currentUser = user;
        state = AuthState.authenticated;
      } else {
        _errorMessage = 'Error al iniciar sesión';
        state = AuthState.error;
      }
    } catch (e) {
      _errorMessage = e.toString();
      state = AuthState.error;
      rethrow;
    }
  }

  Future<void> registerWithEmailPassword({
    required String email,
    required String password,
    required String displayName,
  }) async {
    state = AuthState.loading;
    _errorMessage = null;

    try {
      final user = await _authService.registerWithEmailPassword(
        email: email,
        password: password,
        displayName: displayName,
      );
      if (user != null) {
        _currentUser = user;
        state = AuthState.authenticated;
      } else {
        _errorMessage = 'Error al registrarse';
        state = AuthState.error;
      }
    } catch (e) {
      _errorMessage = e.toString();
      state = AuthState.error;
      rethrow;
    }
  }

  Future<void> continueAsGuest() async {
    state = AuthState.loading;
    _errorMessage = null;

    try {
      _currentUser = await _authService.continueAsGuest();
      state = AuthState.authenticated;
    } catch (e) {
      _errorMessage = e.toString();
      state = AuthState.error;
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await _authService.resetPassword(email);
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    }
  }

  Future<void> signOut() async {
    state = AuthState.loading;

    try {
      await _authService.signOut();
      _currentUser = null;
      state = AuthState.unauthenticated;
    } catch (e) {
      _errorMessage = e.toString();
      state = AuthState.error;
    }
  }

  Future<void> updateFavoriteGenres(List<String> genres) async {
    try {
      await _authService.updateUserFavoriteGenres(genres);
      if (_currentUser != null && !_currentUser!.isGuest) {
        _currentUser = _currentUser!.copyWith(favoriteGenres: genres);
      }
    } catch (e) {
      _errorMessage = e.toString();
    }
  }

  Future<void> addBookToFavorites(String bookId) async {
    try {
      await _authService.addBookToFavorites(bookId);
      if (_currentUser != null && !_currentUser!.isGuest) {
        final favoriteBooks = List<String>.from(_currentUser!.favoriteBookIds);
        if (!favoriteBooks.contains(bookId)) {
          favoriteBooks.add(bookId);
          _currentUser = _currentUser!.copyWith(favoriteBookIds: favoriteBooks);
        }
      }
    } catch (e) {
      _errorMessage = e.toString();
    }
  }

  Future<void> removeBookFromFavorites(String bookId) async {
    try {
      await _authService.removeBookFromFavorites(bookId);
      if (_currentUser != null && !_currentUser!.isGuest) {
        final favoriteBooks = List<String>.from(_currentUser!.favoriteBookIds);
        favoriteBooks.remove(bookId);
        _currentUser = _currentUser!.copyWith(favoriteBookIds: favoriteBooks);
      }
    } catch (e) {
      _errorMessage = e.toString();
    }
  }

  Future<void> addMovieToFavorites(String movieId) async {
    try {
      await _authService.addMovieToFavorites(movieId);
      if (_currentUser != null && !_currentUser!.isGuest) {
        final favoriteMovies = List<String>.from(
          _currentUser!.favoriteMovieIds,
        );
        if (!favoriteMovies.contains(movieId)) {
          favoriteMovies.add(movieId);
          _currentUser = _currentUser!.copyWith(
            favoriteMovieIds: favoriteMovies,
          );
        }
      }
    } catch (e) {
      _errorMessage = e.toString();
    }
  }

  Future<void> removeMovieFromFavorites(String movieId) async {
    try {
      await _authService.removeMovieFromFavorites(movieId);
      if (_currentUser != null && !_currentUser!.isGuest) {
        final favoriteMovies = List<String>.from(
          _currentUser!.favoriteMovieIds,
        );
        favoriteMovies.remove(movieId);
        _currentUser = _currentUser!.copyWith(favoriteMovieIds: favoriteMovies);
      }
    } catch (e) {
      _errorMessage = e.toString();
    }
  }

  Future<bool> isBookFavorite(String bookId) async {
    return await _authService.isBookFavorite(bookId);
  }

  Future<bool> isMovieFavorite(String movieId) async {
    return await _authService.isMovieFavorite(movieId);
  }

  Future<void> deleteAccount() async {
    state = AuthState.loading;

    try {
      final success = await _authService.deleteUser();
      if (success) {
        _currentUser = null;
        state = AuthState.unauthenticated;
      } else {
        _errorMessage = 'Error al eliminar la cuenta';
        state = AuthState.error;
      }
    } catch (e) {
      _errorMessage = e.toString();
      state = AuthState.error;
    }
  }

  void clearError() {
    _errorMessage = null;
    if (state == AuthState.error) {
      if (_currentUser != null) {
        state = AuthState.authenticated;
      } else {
        state = AuthState.unauthenticated;
      }
    }
  }
}

// Provider del estado de autenticación
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final authService = ref.watch(authServiceProvider);
  return AuthNotifier(authService);
});

// Provider para obtener el usuario actual
final currentUserProvider = Provider<AppUser?>((ref) {
  final authNotifier = ref.watch(authProvider.notifier);
  return authNotifier.currentUser;
});

// Provider para verificar si el usuario está autenticado
final isAuthenticatedProvider = Provider<bool>((ref) {
  final authState = ref.watch(authProvider);
  return authState == AuthState.authenticated;
});

// Provider para verificar si está cargando
final isLoadingProvider = Provider<bool>((ref) {
  final authState = ref.watch(authProvider);
  return authState == AuthState.loading;
});

// Provider para obtener el mensaje de error
final authErrorProvider = Provider<String?>((ref) {
  final authNotifier = ref.watch(authProvider.notifier);
  return authNotifier.errorMessage;
});

// Provider para verificar si el usuario es invitado
final isGuestProvider = Provider<bool>((ref) {
  final user = ref.watch(currentUserProvider);
  return user?.isGuest ?? false;
});
