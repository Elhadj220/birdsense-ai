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
          if (error.response?.statusCode == 401) {
            final refreshed = await _tryRefresh();
            if (refreshed) {
              final clonedRequest = await _retry(error.requestOptions);
              return handler.resolve(clonedRequest);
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
        refresh: refresh,
      );
      return true;
    } catch (_) {
      await SecureStorageService.instance.clear();
      return false;
    }
  }

  Future<Response> _retry(RequestOptions requestOptions) async {
    final options = Options(method: requestOptions.method, headers: requestOptions.headers);
    return _dio.request(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      options: options,
    );
  }
}
