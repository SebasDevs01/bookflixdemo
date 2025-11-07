import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'config/theme.dart';
import 'providers/theme_provider.dart';
import 'providers/auth_provider.dart';
import 'views/login/login_page.dart';
import 'views/login/email_login_page.dart';
import 'views/login/email_register_page.dart';
import 'views/login/forgot_password_page.dart';
import 'views/login/genre_selection_page.dart';
import 'views/home/home_page.dart';
import 'views/library/library_page.dart';
import 'views/favorites/favorites_page.dart';
import 'views/profile/profile_page.dart';
import 'views/search/search_books_page.dart';
import 'views/search/search_movies_page.dart';
import 'views/details/book_detail_page.dart';
import 'views/details/movie_detail_page.dart';
import 'services/books_service.dart';
import 'services/movies_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const ProviderScope(child: BookFlixApp()));
}

class BookFlixApp extends ConsumerWidget {
  const BookFlixApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'BookFlix',
      theme: AppTheme.lightTheme.copyWith(
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      darkTheme: AppTheme.darkTheme.copyWith(
        textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
      ),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

// Router provider con manejo de autenticación
final routerProvider = Provider<GoRouter>((ref) {
  final isAuthenticated = ref.watch(isAuthenticatedProvider);
  final isLoading = ref.watch(isLoadingProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    redirect: (context, state) {
      if (isLoading) return null; // Permitir navegación mientras carga

      final isLoginRoute = state.fullPath == '/';

      if (!isAuthenticated && !isLoginRoute) {
        return '/';
      }

      if (isAuthenticated && isLoginRoute) {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        name: 'login',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: LoginPage()),
      ),
      GoRoute(
        path: '/email-login',
        name: 'email-login',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: EmailLoginPage()),
      ),
      GoRoute(
        path: '/email-register',
        name: 'email-register',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: EmailRegisterPage()),
      ),
      GoRoute(
        path: '/forgot-password',
        name: 'forgot-password',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: ForgotPasswordPage()),
      ),
      GoRoute(
        path: '/genre-selection',
        name: 'genre-selection',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: GenreSelectionPage()),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => HomeShell(child: child),
        routes: [
          GoRoute(
            path: '/library',
            name: 'library',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: LibraryPage()),
          ),
          GoRoute(
            path: '/home',
            name: 'home',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: HomePage()),
          ),
          GoRoute(
            path: '/favorites',
            name: 'favorites',
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: FavoritesPage()),
          ),
        ],
      ),
      GoRoute(
        path: '/search/books',
        name: 'search-books',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: SearchBooksPage()),
      ),
      GoRoute(
        path: '/search/movies',
        name: 'search-movies',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: SearchMoviesPage()),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: ProfilePage()),
      ),
      GoRoute(
        path: '/book',
        name: 'book-detail',
        pageBuilder: (context, state) {
          final extra = state.extra as Book?;
          if (extra == null) {
            return const NoTransitionPage(
              child: Scaffold(body: Center(child: Text('Libro no encontrado'))),
            );
          }
          return NoTransitionPage(child: BookDetailPage(book: extra));
        },
      ),
      GoRoute(
        path: '/movies/:id',
        name: 'movie-detail',
        pageBuilder: (context, state) {
          final extra = state.extra as Movie?;
          if (extra == null) {
            return const NoTransitionPage(
              child: Scaffold(
                body: Center(child: Text('Película no encontrada')),
              ),
            );
          }
          return NoTransitionPage(child: MovieDetailPage(movie: extra));
        },
      ),
    ],
  );
});

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int currentIndex = 1; // 0: Library, 1: Home, 2: Favorites

  void _onTabSelected(int index, BuildContext context) {
    setState(() => currentIndex = index);
    switch (index) {
      case 0:
        context.go('/library');
        break;
      case 1:
        context.go('/home');
        break;
      case 2:
        context.go('/favorites');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('BookFlix'),
        actions: [
          IconButton(
            tooltip: 'Buscar libros',
            icon: const Icon(Icons.search),
            onPressed: () => context.push('/search/books'),
          ),
          IconButton(
            tooltip: 'Perfil',
            icon: const Icon(Icons.person_outline),
            onPressed: () => context.push('/profile'),
          ),
          IconButton(
            tooltip: 'Cambiar tema',
            icon: Icon(isDark ? Icons.dark_mode : Icons.dark_mode_outlined),
            onPressed: () {
              final mode = ref.read(themeModeProvider.notifier);
              mode.update(
                (state) =>
                    state == ThemeMode.light ? ThemeMode.dark : ThemeMode.light,
              );
            },
          ),
        ],
      ),
      body: SafeArea(child: widget.child),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (i) => _onTabSelected(i, context),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.library_books_outlined),
            selectedIcon: Icon(Icons.library_books),
            label: 'Biblioteca',
          ),
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favoritos',
          ),
        ],
      ),
      floatingActionButton: currentIndex == 1 ? const _ExpandableFab() : null,
    );
  }
}

class _ExpandableFab extends StatefulWidget {
  const _ExpandableFab();

  @override
  State<_ExpandableFab> createState() => _ExpandableFabState();
}

class _ExpandableFabState extends State<_ExpandableFab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _expand;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _expand = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() =>
      _controller.isDismissed ? _controller.forward() : _controller.reverse();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      height: 180,
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          SizeTransition(
            sizeFactor: _expand,
            axisAlignment: -1,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MiniAction(
                  label: 'Película',
                  color: const Color(0xFFEF4444),
                  icon: Icons.movie_creation_outlined,
                  onTap: () => GoRouter.of(context).push('/search/movies'),
                ),
                const SizedBox(height: 12),
                _MiniAction(
                  label: 'Libro',
                  color: const Color(0xFF6366F1),
                  icon: Icons.menu_book_outlined,
                  onTap: () => GoRouter.of(context).push('/search/books'),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
          FloatingActionButton(
            onPressed: _toggle,
            child: AnimatedIcon(
              icon: AnimatedIcons.menu_close,
              progress: _expand,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniAction extends StatelessWidget {
  const _MiniAction({
    required this.label,
    required this.color,
    required this.icon,
    required this.onTap,
  });
  final String label;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 140),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
