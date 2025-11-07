import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream para escuchar cambios en el estado de autenticación
  Stream<AppUser?> get authStateChanges {
    return _auth.authStateChanges().asyncMap((User? user) async {
      if (user == null) return null;
      return await _getUserFromFirestore(user.uid) ??
          _createAppUserFromFirebaseUser(user);
    });
  }

  // Usuario actual
  User? get currentUser => _auth.currentUser;

  // Obtener usuario actual como AppUser
  Future<AppUser?> get currentAppUser async {
    final user = currentUser;
    if (user == null) return null;
    return await _getUserFromFirestore(user.uid) ??
        _createAppUserFromFirebaseUser(user);
  }

  // Iniciar sesión con Google
  Future<AppUser?> signInWithGoogle() async {
    try {
      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        // User canceled the sign-in
        return null;
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credentials
      final UserCredential userCredential = await _auth.signInWithCredential(
        credential,
      );
      final User? user = userCredential.user;

      if (user != null) {
        // Check if user exists in Firestore
        AppUser? appUser = await _getUserFromFirestore(user.uid);

        if (appUser == null) {
          // Create new user in Firestore
          appUser = _createAppUserFromFirebaseUser(user);
          await _saveUserToFirestore(appUser);
        } else {
          // Update last login
          appUser = appUser.copyWith(lastLogin: DateTime.now());
          await _saveUserToFirestore(appUser);
        }

        // Save login state
        await _saveLoginState(true);

        return appUser;
      }

      return null;
    } catch (e) {
      // Error al iniciar sesión con Google
      rethrow;
    }
  }

  // Registrarse con Google (mismo que iniciar sesión)
  Future<AppUser?> registerWithGoogle() async {
    return await signInWithGoogle();
  }

  // Registrarse con correo y contraseña
  Future<AppUser?> registerWithEmailPassword({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      // Crear usuario en Firebase Auth
      final UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);
      final User? user = userCredential.user;

      if (user != null) {
        // Actualizar el displayName del usuario
        await user.updateDisplayName(displayName);
        await user.reload();

        // Crear el AppUser
        final appUser = AppUser(
          uid: user.uid,
          email: user.email ?? email,
          displayName: displayName,
          photoURL: null,
          favoriteGenres: [],
          favoriteBookIds: [],
          favoriteMovieIds: [],
          createdAt: DateTime.now(),
          lastLogin: DateTime.now(),
          isGuest: false,
        );

        // Guardar en Firestore
        await _saveUserToFirestore(appUser);

        // Guardar estado de login
        await _saveLoginState(true);

        return appUser;
      }

      return null;
    } catch (e) {
      // Error al registrarse con correo
      rethrow;
    }
  }

  // Iniciar sesión con correo y contraseña
  Future<AppUser?> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      // Iniciar sesión en Firebase Auth
      final UserCredential userCredential = await _auth
          .signInWithEmailAndPassword(email: email, password: password);
      final User? user = userCredential.user;

      if (user != null) {
        // Obtener usuario de Firestore
        AppUser? appUser = await _getUserFromFirestore(user.uid);

        if (appUser == null) {
          // Si no existe en Firestore, crear uno nuevo
          appUser = _createAppUserFromFirebaseUser(user);
          await _saveUserToFirestore(appUser);
        } else {
          // Actualizar último login
          appUser = appUser.copyWith(lastLogin: DateTime.now());
          await _saveUserToFirestore(appUser);
        }

        // Guardar estado de login
        await _saveLoginState(true);

        return appUser;
      }

      return null;
    } catch (e) {
      // Error al iniciar sesión con correo
      rethrow;
    }
  }

  // Continuar como invitado
  Future<AppUser> continueAsGuest() async {
    await _saveLoginState(false);
    await _saveGuestMode(true);
    return AppUser.guest();
  }

  // Restablecer contraseña
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      // Error al enviar correo de restablecimiento
      rethrow;
    }
  }

  // Cerrar sesión
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
      await _clearLoginState();
    } catch (e) {
      // Error al cerrar sesión
    }
  }

  // Verificar si el usuario está en modo invitado
  Future<bool> isGuestMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('is_guest') ?? false;
  }

  // Verificar si el usuario está logueado
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool('is_logged_in') ?? false;
    final isGuest = await isGuestMode();
    return isLoggedIn || isGuest;
  }

  // Obtener usuario desde Firestore
  Future<AppUser?> _getUserFromFirestore(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return AppUser.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      // Error al obtener usuario de Firestore
      return null;
    }
  }

  // Guardar usuario en Firestore
  Future<void> _saveUserToFirestore(AppUser user) async {
    try {
      await _firestore.collection('users').doc(user.uid).set(user.toMap());
    } catch (e) {
      // Error al guardar usuario en Firestore
    }
  }

  // Crear AppUser desde FirebaseUser
  AppUser _createAppUserFromFirebaseUser(User user) {
    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? 'Usuario',
      photoURL: user.photoURL,
      createdAt: DateTime.now(),
      lastLogin: DateTime.now(),
    );
  }

  // Actualizar géneros favoritos del usuario
  Future<void> updateUserFavoriteGenres(List<String> genres) async {
    final user = await currentAppUser;
    if (user != null && !user.isGuest) {
      final updatedUser = user.copyWith(favoriteGenres: genres);
      await _saveUserToFirestore(updatedUser);
    }
  }

  // Agregar libro a favoritos
  Future<void> addBookToFavorites(String bookId) async {
    final user = await currentAppUser;
    if (user != null && !user.isGuest) {
      final favoriteBooks = List<String>.from(user.favoriteBookIds);
      if (!favoriteBooks.contains(bookId)) {
        favoriteBooks.add(bookId);
        final updatedUser = user.copyWith(favoriteBookIds: favoriteBooks);
        await _saveUserToFirestore(updatedUser);
      }
    }
  }

  // Remover libro de favoritos
  Future<void> removeBookFromFavorites(String bookId) async {
    final user = await currentAppUser;
    if (user != null && !user.isGuest) {
      final favoriteBooks = List<String>.from(user.favoriteBookIds);
      favoriteBooks.remove(bookId);
      final updatedUser = user.copyWith(favoriteBookIds: favoriteBooks);
      await _saveUserToFirestore(updatedUser);
    }
  }

  // Agregar película a favoritos
  Future<void> addMovieToFavorites(String movieId) async {
    final user = await currentAppUser;
    if (user != null && !user.isGuest) {
      final favoriteMovies = List<String>.from(user.favoriteMovieIds);
      if (!favoriteMovies.contains(movieId)) {
        favoriteMovies.add(movieId);
        final updatedUser = user.copyWith(favoriteMovieIds: favoriteMovies);
        await _saveUserToFirestore(updatedUser);
      }
    }
  }

  // Remover película de favoritos
  Future<void> removeMovieFromFavorites(String movieId) async {
    final user = await currentAppUser;
    if (user != null && !user.isGuest) {
      final favoriteMovies = List<String>.from(user.favoriteMovieIds);
      favoriteMovies.remove(movieId);
      final updatedUser = user.copyWith(favoriteMovieIds: favoriteMovies);
      await _saveUserToFirestore(updatedUser);
    }
  }

  // Verificar si un libro está en favoritos
  Future<bool> isBookFavorite(String bookId) async {
    final user = await currentAppUser;
    return user?.favoriteBookIds.contains(bookId) ?? false;
  }

  // Verificar si una película está en favoritos
  Future<bool> isMovieFavorite(String movieId) async {
    final user = await currentAppUser;
    return user?.favoriteMovieIds.contains(movieId) ?? false;
  }

  // Guardar estado de login
  Future<void> _saveLoginState(bool isLoggedIn) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_logged_in', isLoggedIn);
  }

  // Guardar modo invitado
  Future<void> _saveGuestMode(bool isGuest) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_guest', isGuest);
  }

  // Limpiar estado de login
  Future<void> _clearLoginState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('is_logged_in');
    await prefs.remove('is_guest');
  }

  // Eliminar cuenta de usuario
  Future<bool> deleteUser() async {
    try {
      final user = currentUser;
      if (user != null) {
        // Eliminar datos de Firestore
        await _firestore.collection('users').doc(user.uid).delete();

        // Eliminar cuenta de Firebase Auth
        await user.delete();

        // Limpiar estado local
        await _clearLoginState();

        return true;
      }
      return false;
    } catch (e) {
      // Error al eliminar usuario
      return false;
    }
  }
}
