import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import '../../widgets/custom_button.dart';
import '../../providers/auth_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

class EmailRegisterPage extends HookConsumerWidget {
  const EmailRegisterPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final nameController = useTextEditingController();
    final emailController = useTextEditingController();
    final passwordController = useTextEditingController();
    final confirmPasswordController = useTextEditingController();
    final isLoading = useState(false);
    final errorMessage = useState<String?>(null);
    final obscurePassword = useState(true);
    final obscureConfirmPassword = useState(true);

    // Escuchar cambios en el estado de autenticación
    ref.listen<AuthState>(authProvider, (previous, next) {
      if (next == AuthState.authenticated) {
        // Mostrar mensaje de éxito
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('¡Cuenta creada exitosamente!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );

        final user = ref.read(currentUserProvider);
        if (user != null && !user.isGuest && user.favoriteGenres.isEmpty) {
          context.go('/genre-selection');
        } else {
          context.go('/home');
        }
      }
    });

    Future<void> handleRegister() async {
      if (nameController.text.isEmpty ||
          emailController.text.isEmpty ||
          passwordController.text.isEmpty ||
          confirmPasswordController.text.isEmpty) {
        errorMessage.value = 'Por favor completa todos los campos';
        return;
      }

      if (passwordController.text != confirmPasswordController.text) {
        errorMessage.value = 'Las contraseñas no coinciden';
        return;
      }

      if (passwordController.text.length < 6) {
        errorMessage.value = 'La contraseña debe tener al menos 6 caracteres';
        return;
      }

      isLoading.value = true;
      errorMessage.value = null;

      try {
        await ref
            .read(authProvider.notifier)
            .registerWithEmailPassword(
              email: emailController.text.trim(),
              password: passwordController.text,
              displayName: nameController.text.trim(),
            );
      } on FirebaseAuthException catch (e) {
        switch (e.code) {
          case 'email-already-in-use':
            errorMessage.value = 'Este correo ya está registrado';
            break;
          case 'invalid-email':
            errorMessage.value = 'Correo electrónico inválido';
            break;
          case 'operation-not-allowed':
            errorMessage.value = 'Operación no permitida';
            break;
          case 'weak-password':
            errorMessage.value = 'La contraseña es muy débil';
            break;
          default:
            errorMessage.value = 'Error al registrarse: ${e.message}';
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
        title: const Text('Crear cuenta'),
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
                'Crea tu cuenta',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              // Name field
              TextField(
                controller: nameController,
                keyboardType: TextInputType.name,
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.name],
                decoration: InputDecoration(
                  labelText: 'Nombre completo',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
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
                autofillHints: const [AutofillHints.newPassword],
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
                  helperText: 'Mínimo 6 caracteres',
                ),
              ),
              const SizedBox(height: 16),
              // Confirm password field
              TextField(
                controller: confirmPasswordController,
                obscureText: obscureConfirmPassword.value,
                autofillHints: const [AutofillHints.newPassword],
                decoration: InputDecoration(
                  labelText: 'Confirmar contraseña',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      obscureConfirmPassword.value
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () {
                      obscureConfirmPassword.value =
                          !obscureConfirmPassword.value;
                    },
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onSubmitted: (_) => handleRegister(),
              ),
              const SizedBox(height: 24),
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
              // Register button
              if (isLoading.value)
                const Center(child: CircularProgressIndicator())
              else
                CustomButton(
                  icon: Icons.person_add,
                  label: 'Crear cuenta',
                  onPressed: handleRegister,
                  background: const Color(0xFF8B5CF6),
                ),
              const SizedBox(height: 16),
              // Login link
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('¿Ya tienes cuenta? '),
                  TextButton(
                    onPressed: () => context.pop(),
                    child: const Text('Inicia sesión'),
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
