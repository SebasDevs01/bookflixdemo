import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../widgets/custom_button.dart';
import '../../providers/auth_provider.dart';

class LoginPage extends HookConsumerWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authNotifier = ref.watch(authProvider.notifier);
    final isLoading = ref.watch(isLoadingProvider);
    final errorMessage = ref.watch(authErrorProvider);

    // Escuchar cambios en el estado de autenticación
    ref.listen<AuthState>(authProvider, (previous, next) {
      if (next == AuthState.authenticated) {
        final user = ref.read(currentUserProvider);
        if (user != null && !user.isGuest && user.favoriteGenres.isEmpty) {
          // Si es un usuario registrado sin géneros favoritos, ir a selección de géneros
          context.go('/genre-selection');
        } else {
          // Ir al home
          context.go('/home');
        }
      }
    });

    // Mostrar error si existe
    if (errorMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: 'Cerrar',
              textColor: Colors.white,
              onPressed: () {
                authNotifier.clearError();
              },
            ),
          ),
        );
      });
    }

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),
              // Logo placeholder
              CircleAvatar(
                radius: 40,
                backgroundColor: isDark ? Colors.white : Colors.black,
                child: Text(
                  'B',
                  style: TextStyle(
                    fontSize: 40,
                    color: isDark ? Colors.black : Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Bienvenido a BookFlix',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Text(
                'Descubre, organiza y disfruta tu biblioteca de libros y películas en un solo lugar.',
                style: TextStyle(
                  color: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.color?.withValues(alpha: 0.8),
                ),
              ),
              const SizedBox(height: 32),
              if (isLoading)
                const Center(
                  child: Column(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Iniciando sesión...'),
                    ],
                  ),
                )
              else ...[
                CustomButton(
                  icon: Icons.login,
                  label: 'Iniciar sesión con Google',
                  onPressed: () => authNotifier.signInWithGoogle(),
                  background: const Color(0xFF6366F1),
                ),
                const SizedBox(height: 12),
                CustomButton(
                  icon: Icons.email,
                  label: 'Iniciar sesión con correo',
                  onPressed: () => context.push('/email-login'),
                  background: const Color(0xFF10B981),
                ),
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('¿No tienes cuenta? '),
                    TextButton(
                      onPressed: () => context.push('/email-register'),
                      child: const Text(
                        'Regístrate',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                CustomButton(
                  icon: Icons.arrow_forward,
                  label: 'Continuar como invitado',
                  onPressed: () => authNotifier.continueAsGuest(),
                  background: Colors.grey,
                ),
              ],
              const Spacer(),
              Align(
                alignment: Alignment.bottomCenter,
                child: Text(
                  'Al continuar aceptas nuestros Términos y Política de Privacidad',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(
                      context,
                    ).textTheme.bodySmall?.color?.withValues(alpha: 0.6),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
