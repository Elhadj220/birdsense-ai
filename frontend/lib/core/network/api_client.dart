import 'package:dio/dio.dart';

import '../storage/secure_storage_service.dart';

/// Client HTTP unique vers l'API Django. Base URL configurable par variable
/// d'environnement --dart-define pour basculer facilement entre l'émulateur
/// local (10.0.2.2) et un déploiement de démo.
class ApiClient {
  ApiClient._internal() {
    _dio = Dio(BaseOptions(baseUrl: baseUrl, connectTimeout: const Duration(seconds: 10)));
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await SecureStorageService.instance.accessToken;
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final alreadyRetried = error.requestOptions.extra['retried'] == true;
          if (error.response?.statusCode == 401 && !alreadyRetried) {
            final refreshed = await _tryRefresh();
            if (refreshed) {
              try {
                return handler.resolve(await _retry(error.requestOptions));
              } on DioException catch (retryError) {
                return handler.next(retryError);
              }
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  static final instance = ApiClient._internal();
  late final Dio _dio;

  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api/v1',
  );

  Dio get dio => _dio;

  Future<bool> _tryRefresh() async {
    final refresh = await SecureStorageService.instance.refreshToken;
    if (refresh == null) return false;
    try {
      final response = await Dio(BaseOptions(baseUrl: baseUrl)).post(
        '/auth/refresh/',
        data: {'refresh': refresh},
      );
      await SecureStorageService.instance.saveTokens(
        access: response.data['access'],
        // Le serveur renouvelle aussi le jeton de rafraîchissement.
        refresh: response.data['refresh'] ?? refresh,
      );
      return true;
    } on DioException catch (error) {
      // Hors connexion, on garde la session : seul un refus du serveur la ferme.
      if (error.response != null) await SecureStorageService.instance.clear();
      return false;
    }
  }

  Future<Response> _retry(RequestOptions requestOptions) async {
    final options = Options(
      method: requestOptions.method,
      headers: requestOptions.headers,
      extra: {...requestOptions.extra, 'retried': true},
    );
    return _dio.request(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      options: options,
    );
  }
}
