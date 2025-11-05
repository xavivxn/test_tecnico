import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';

// Provider para el stream de cambios de autenticación
final authStateProvider = StreamProvider<User?>((ref) {
  return AuthService.authStateChanges;
});

// Provider para verificar si el usuario está autenticado
final isAuthenticatedProvider = Provider<bool>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) => user != null,
    loading: () => false,
    error: (_, __) => false,
  );
});

// Provider para obtener información del usuario actual
final currentUserProvider = Provider<Map<String, dynamic>?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (user) => AuthService.currentUserInfo,
    loading: () => null,
    error: (_, __) => null,
  );
});

// StateNotifier para manejar el estado de carga de autenticación
class AuthLoadingNotifier extends StateNotifier<bool> {
  AuthLoadingNotifier() : super(false);

  void setLoading(bool loading) {
    state = loading;
  }
}

// Provider para el estado de carga de autenticación
final authLoadingProvider = StateNotifierProvider<AuthLoadingNotifier, bool>((ref) {
  return AuthLoadingNotifier();
});

// StateNotifier para manejar errores de autenticación
class AuthErrorNotifier extends StateNotifier<String?> {
  AuthErrorNotifier() : super(null);

  void setError(String? error) {
    state = error;
  }

  void clearError() {
    state = null;
  }
}

// Provider para errores de autenticación
final authErrorProvider = StateNotifierProvider<AuthErrorNotifier, String?>((ref) {
  return AuthErrorNotifier();
});

// Clase para manejar las acciones de autenticación
class AuthActions {
  final Ref ref;

  AuthActions(this.ref);

  // Iniciar sesión con email y contraseña
  Future<bool> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final loadingNotifier = ref.read(authLoadingProvider.notifier);
    final errorNotifier = ref.read(authErrorProvider.notifier);

    try {
      loadingNotifier.setLoading(true);
      errorNotifier.clearError();

      final result = await AuthService.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      return result != null;
    } catch (e) {
      errorNotifier.setError(e.toString());
      return false;
    } finally {
      loadingNotifier.setLoading(false);
    }
  }

  // Iniciar sesión con Google
  Future<bool> signInWithGoogle() async {
    final loadingNotifier = ref.read(authLoadingProvider.notifier);
    final errorNotifier = ref.read(authErrorProvider.notifier);

    try {
      loadingNotifier.setLoading(true);
      errorNotifier.clearError();

      final result = await AuthService.signInWithGoogle();

      return result != null;
    } catch (e) {
      errorNotifier.setError(e.toString());
      return false;
    } finally {
      loadingNotifier.setLoading(false);
    }
  }

  // Registrar usuario
  Future<bool> createUserWithEmailAndPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    final loadingNotifier = ref.read(authLoadingProvider.notifier);
    final errorNotifier = ref.read(authErrorProvider.notifier);

    try {
      loadingNotifier.setLoading(true);
      errorNotifier.clearError();

      final result = await AuthService.createUserWithEmailAndPassword(
        email: email,
        password: password,
        displayName: displayName,
      );

      return result != null;
    } catch (e) {
      errorNotifier.setError(e.toString());
      return false;
    } finally {
      loadingNotifier.setLoading(false);
    }
  }

  // Cerrar sesión
  Future<bool> signOut() async {
    final loadingNotifier = ref.read(authLoadingProvider.notifier);
    final errorNotifier = ref.read(authErrorProvider.notifier);

    try {
      loadingNotifier.setLoading(true);
      errorNotifier.clearError();

      await AuthService.signOut();

      return true;
    } catch (e) {
      errorNotifier.setError(e.toString());
      return false;
    } finally {
      loadingNotifier.setLoading(false);
    }
  }

  // Enviar email de recuperación de contraseña
  Future<bool> sendPasswordResetEmail(String email) async {
    final loadingNotifier = ref.read(authLoadingProvider.notifier);
    final errorNotifier = ref.read(authErrorProvider.notifier);

    try {
      loadingNotifier.setLoading(true);
      errorNotifier.clearError();

      await AuthService.sendPasswordResetEmail(email);

      return true;
    } catch (e) {
      errorNotifier.setError(e.toString());
      return false;
    } finally {
      loadingNotifier.setLoading(false);
    }
  }
}

// Provider para las acciones de autenticación
final authActionsProvider = Provider<AuthActions>((ref) {
  return AuthActions(ref);
});