import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_storage_service.dart';

class AuthRepository {
  AuthRepository(this._client, this._storage);

  final ApiClient _client;
  final SecureStorageService _storage;

  Future<void> login({required String username, required String password}) async {
    final response = await _client.dio.post(
      '/auth/login/',
      data: {'username': username, 'password': password},
    );
    await _storage.saveTokens(
      access: response.data['access'],
      refresh: response.data['refresh'],
    );
  }

  Future<void> register({
    required String username,
    required String email,
    required String password,
  }) async {
    await _client.dio.post(
      '/auth/register/',
      data: {'username': username, 'email': email, 'password': password},
    );
  }

  Future<void> logout() => _storage.clear();

  Future<bool> get isLoggedIn => _storage.isLoggedIn;
}
