import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import '../../widgets/custom_button.dart';
import '../../providers/auth_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EmailLoginPage extends HookConsumerWidget {
  const EmailLoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final emailController = useTextEditingController();
    final passwordController = useTextEditingController();
    final isLoading = useState(false);
    final errorMessage = useState<String?>(null);
    final obscurePassword = useState(true);

    // Escuchar cambios en el estado de autenticación
    ref.listen<AuthState>(authProvider, (previous, next) {
      if (next == AuthState.authenticated) {
        final user = ref.read(currentUserProvider);
        if (user != null && !user.isGuest && user.favoriteGenres.isEmpty) {
          context.go('/genre-selection');
        } else {
          context.go('/home');
        }
      }
    });

    Future<void> handleLogin() async {
      if (emailController.text.isEmpty || passwordController.text.isEmpty) {
        errorMessage.value = 'Por favor completa todos los campos';
        return;
      }

      isLoading.value = true;
      errorMessage.value = null;

      try {
        await ref
            .read(authProvider.notifier)
            .signInWithEmailPassword(
              email: emailController.text.trim(),
              password: passwordController.text,
            );
      } on FirebaseAuthException catch (e) {
        switch (e.code) {
          case 'user-not-found':
            errorMessage.value = 'No existe una cuenta con este correo';
            break;
          case 'wrong-password':
            errorMessage.value = 'Contraseña incorrecta';
            break;
          case 'invalid-email':
            errorMessage.value = 'Correo electrónico inválido';
            break;
          case 'user-disabled':
            errorMessage.value = 'Esta cuenta ha sido deshabilitada';
            break;
          case 'too-many-requests':
            errorMessage.value =
                'Demasiados intentos. Intenta nuevamente más tarde';
            break;
          default:
            errorMessage.value = 'Error al iniciar sesión: ${e.message}';
        }
      } catch (e) {
        errorMessage.value = 'Error inesperado: $e';
      } finally {
        isLoading.value = false;
      }
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('Iniciar sesión'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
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
                'Inicia sesión con tu correo',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              // Email field
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: InputDecoration(
                  labelText: 'Correo electrónico',
                  prefixIcon: const Icon(Icons.email),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Password field
              TextField(
                controller: passwordController,
                obscureText: obscurePassword.value,
                autofillHints: const [AutofillHints.password],
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscurePassword.value
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () {
                      obscurePassword.value = !obscurePassword.value;
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onSubmitted: (_) => handleLogin(),
              ),
              const SizedBox(height: 8),
              // Forgot password
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => context.push('/forgot-password'),
                  child: const Text('¿Olvidaste tu contraseña?'),
                ),
              ),
              const SizedBox(height: 16),
              // Error message
              if (errorMessage.value != null)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.error, color: Colors.red, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          errorMessage.value!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ),
              if (errorMessage.value != null) const SizedBox(height: 16),
              // Login button
              if (isLoading.value)
                const Center(child: CircularProgressIndicator())
              else
                CustomButton(
                  icon: Icons.login,
                  label: 'Iniciar sesión',
                  onPressed: handleLogin,
                  background: const Color(0xFF10B981),
                ),
              const SizedBox(height: 16),
              // Register link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('¿No tienes cuenta? '),
                  TextButton(
                    onPressed: () => context.push('/email-register'),
                    child: const Text('Regístrate aquí'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
