import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:daily_crew/core/network/dio_client.dart';
import 'package:daily_crew/core/storage/secure_storage_service.dart';
import 'package:daily_crew/data/models/user_model.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dio = ref.watch(dioProvider);
  final storage = ref.watch(secureStorageProvider);
  return AuthRepository(dio, storage);
});

class AuthRepository {
  final Dio _dio;
  final SecureStorageService _storage;

  AuthRepository(dynamic dioOrClient, this._storage)
      : _dio = dioOrClient is DioClient ? dioOrClient.dio : dioOrClient as Dio;

  Future<UserModel> register({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final response = await _dio.post('/auth/register', data: {
      'email': email.trim(),
      'password': password,
      'displayName': displayName.trim(),
    });

    final data = response.data;
    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
    final access = data['accessToken'] as String;
    final refresh = data['refreshToken'] as String;

    await _storage.saveTokens(accessToken: access, refreshToken: refresh);
    await _storage.saveUser(user.toJson());
    return user;
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post('/auth/login', data: {
      'email': email.trim(),
      'password': password,
    });

    final data = response.data;
    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
    final access = data['accessToken'] as String;
    final refresh = data['refreshToken'] as String;

    await _storage.saveTokens(accessToken: access, refreshToken: refresh);
    await _storage.saveUser(user.toJson());
    return user;
  }

  Future<UserModel?> getCurrentUser() => restoreSession();

  Future<UserModel?> restoreSession() async {
    final token = await _storage.getAccessToken();
    if (token == null || token.isEmpty) {
      return null;
    }

    try {
      final response = await _dio.get('/me');
      final user = UserModel.fromJson(response.data as Map<String, dynamic>);
      await _storage.saveUser(user.toJson());
      return user;
    } catch (e) {
      // If network fails but local user exists, use cached
      final cached = await _storage.getUser();
      if (cached != null) {
        return UserModel.fromJson(cached);
      }
      return null;
    }
  }

  Future<UserModel> updateDisplayName(String displayName) async {
    final response = await _dio.patch('/me', data: {
      'displayName': displayName.trim(),
    });
    final user = UserModel.fromJson(response.data as Map<String, dynamic>);
    await _storage.saveUser(user.toJson());
    return user;
  }

  Future<void> logout() async {
    try {
      final refresh = await _storage.getRefreshToken();
      if (refresh != null) {
        await _dio.post('/auth/logout', data: {'refreshToken': refresh});
      }
    } catch (_) {}
    await _storage.clearAll();
  }
}
