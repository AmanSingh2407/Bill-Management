import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_constants.dart';
import '../errors/app_exception.dart';
import '../storage/secure_storage_service.dart';

final secureStorageProvider = Provider<SecureStorageService>(
  (ref) => SecureStorageService(),
);

final dioProvider = Provider<Dio>((ref) {
  final storage = ref.watch(secureStorageProvider);
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConstants.apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
      headers: const {'Content-Type': 'application/json'},
    ),
  );

  dio.interceptors.add(
    QueuedInterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await storage.getAccessToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        final activeBusinessId = await storage.getActiveBusinessId();
        if (activeBusinessId != null && activeBusinessId.isNotEmpty) {
          options.headers['X-Business-Id'] = activeBusinessId;
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        final status = error.response?.statusCode;
        final isRefreshCall = error.requestOptions.path.contains('/auth/refresh');
        if (status == 401 && !isRefreshCall) {
          final refreshToken = await storage.getRefreshToken();
          if (refreshToken != null && refreshToken.isNotEmpty) {
            try {
              final refreshDio = Dio(BaseOptions(baseUrl: AppConstants.apiBaseUrl));
              final resp = await refreshDio.post(
                '/auth/refresh',
                data: {'refreshToken': refreshToken},
              );
              final tokens = resp.data['data']['tokens'] as Map<String, dynamic>;
              final newAccess = tokens['accessToken'] as String;
              final newRefresh = tokens['refreshToken'] as String;
              await storage.saveTokens(accessToken: newAccess, refreshToken: newRefresh);

              final retryOpts = error.requestOptions;
              retryOpts.headers['Authorization'] = 'Bearer $newAccess';
              final retried = await dio.fetch(retryOpts);
              return handler.resolve(retried);
            } catch (_) {
              await storage.clearSession();
            }
          }
        }
        handler.next(error);
      },
    ),
  );

  return dio;
});

class ApiClient {
  ApiClient(this._dio);

  final Dio _dio;

  Future<bool> isServerReachable() async {
    try {
      final resp = await _dio.get(
        '/sync/health',
        options: Options(
          sendTimeout: const Duration(seconds: 3),
          receiveTimeout: const Duration(seconds: 3),
        ),
      );
      return resp.statusCode == 200 && resp.data?['data']?['reachable'] == true;
    } catch (_) {
      return false;
    }
  }

  AppException mapDioError(DioException e) {
    final data = e.response?.data;
    if (data is Map<String, dynamic> && data['error'] is Map<String, dynamic>) {
      final err = data['error'] as Map<String, dynamic>;
      return AppException(
        (err['message'] as String?) ?? 'Request failed',
        code: (err['code'] as String?) ?? 'API_ERROR',
        statusCode: e.response?.statusCode,
      );
    }
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout) {
      return const AppException(
        'No connection to server. Working in offline mode.',
        code: 'NETWORK_UNREACHABLE',
      );
    }
    return AppException(
      e.message ?? 'Unexpected network error',
      statusCode: e.response?.statusCode,
    );
  }
}

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(ref.watch(dioProvider));
});
