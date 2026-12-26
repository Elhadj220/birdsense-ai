import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../data/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(ApiClient.instance, SecureStorageService.instance);
});

/// État d'authentification global, revérifié au démarrage de l'app pour
/// piloter la redirection GoRouter (déjà connecté -> /capture directement).
class AuthState {
  const AuthState({required this.isLoggedIn, required this.isLoading, this.error});
  final bool isLoggedIn;
  final bool isLoading;
  final String? error;

  AuthState copyWith({bool? isLoggedIn, bool? isLoading, String? error}) => AuthState(
        isLoggedIn: isLoggedIn ?? this.isLoggedIn,
        isLoading: isLoading ?? this.isLoading,
        error: error,
      );
}

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._repository) : super(const AuthState(isLoggedIn: false, isLoading: true)) {
    _checkInitialSession();
  }

  final AuthRepository _repository;

  Future<void> _checkInitialSession() async {
    final logged = await _repository.isLoggedIn;
    state = state.copyWith(isLoggedIn: logged, isLoading: false);
  }

  Future<void> login(String username, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repository.login(username: username, password: password);
      state = state.copyWith(isLoggedIn: true, isLoading: false);
    } on DioException catch (error) {
      final message = error.response?.statusCode == 401
          ? 'Identifiants incorrects'
          : 'Serveur injoignable. Vérifiez votre connexion.';
      state = state.copyWith(isLoading: false, error: message);
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    state = state.copyWith(isLoggedIn: false);
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(ref.watch(authRepositoryProvider));
});
