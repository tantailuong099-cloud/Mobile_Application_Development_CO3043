import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:daily_crew/core/config/api_config.dart';
import 'package:daily_crew/core/storage/secure_storage_service.dart';

final dioClientProvider = Provider<DioClient>((ref) {
  final storage = ref.watch(secureStorageProvider);
  return DioClient(storage);
});

final dioProvider = Provider<Dio>((ref) {
  final client = ref.watch(dioClientProvider);
  return client.dio;
});

class DioClient {
  final Dio dio;

  DioClient(SecureStorageService storage) : dio = create(storage);
  DioClient.withDio(this.dio);

  static Dio create(SecureStorageService storage) {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(seconds: 12),
        receiveTimeout: const Duration(seconds: 12),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await storage.getAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException error, handler) async {
          if (error.response?.statusCode == 401 &&
              !error.requestOptions.path.contains('/auth/')) {
            final refreshToken = await storage.getRefreshToken();
            if (refreshToken != null) {
              try {
                final refreshDio = Dio(BaseOptions(baseUrl: ApiConfig.baseUrl));
                final res = await refreshDio.post('/auth/refresh', data: {
                  'refreshToken': refreshToken,
                });

                final newAccess = res.data['accessToken'];
                final newRefresh = res.data['refreshToken'];

                if (newAccess != null && newRefresh != null) {
                  await storage.saveTokens(
                    accessToken: newAccess,
                    refreshToken: newRefresh,
                  );

                  // Retry original request with new token
                  error.requestOptions.headers['Authorization'] =
                      'Bearer $newAccess';
                  final retryRes = await dio.fetch(error.requestOptions);
                  return handler.resolve(retryRes);
                }
              } catch (_) {
                await storage.clearAll();
              }
            }
          }
          return handler.next(error);
        },
      ),
    );

    return dio;
  }
}
