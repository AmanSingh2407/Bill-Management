import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../domain/auth_models.dart';

class AuthRepository {
  AuthRepository(this._dio, this._apiClient, this._storage);

  final Dio _dio;
  final ApiClient _apiClient;
  final SecureStorageService _storage;

  Future<String> getOrCreateDeviceUuid() async {
    final existing = await _storage.getDeviceUuid();
    if (existing != null && existing.isNotEmpty) return existing;
    final generated = const Uuid().v4();
    await _storage.saveDeviceUuid(generated);
    return generated;
  }

  Future<AuthUser?> restoreCachedSession() async {
    final access = await _storage.getAccessToken();
    final userJson = await _storage.getUserJson();
    if (access == null || access.isEmpty || userJson == null || userJson.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(userJson) as Map<String, dynamic>;
      return AuthUser.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<AuthUser?> fetchCurrentUser() async {
    try {
      final resp = await _dio.get('/auth/me');
      final user = AuthUser.fromJson(resp.data['data'] as Map<String, dynamic>);
      await _storage.saveUserJson(jsonEncode(user.toJson()));
      return user;
    } on DioException catch (e) {
      throw _apiClient.mapDioError(e);
    }
  }

  Future<AuthUser> register({
    required String fullName,
    String? email,
    String? phone,
    required String password,
  }) async {
    try {
      final deviceUuid = await getOrCreateDeviceUuid();
      final resp = await _dio.post(
        '/auth/register',
        data: {
          'fullName': fullName,
          if (email != null && email.isNotEmpty) 'email': email,
          if (phone != null && phone.isNotEmpty) 'phone': phone,
          'password': password,
          'device': {
            'deviceUuid': deviceUuid,
            'platform': 'ANDROID',
          },
        },
      );
      return await _persistAuthResponse(resp.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _apiClient.mapDioError(e);
    }
  }

  Future<AuthUser> login({
    required String identifier,
    required String password,
  }) async {
    try {
      final deviceUuid = await getOrCreateDeviceUuid();
      final resp = await _dio.post(
        '/auth/login',
        data: {
          'identifier': identifier,
          'password': password,
          'device': {
            'deviceUuid': deviceUuid,
            'platform': 'ANDROID',
          },
        },
      );
      return await _persistAuthResponse(resp.data['data'] as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _apiClient.mapDioError(e);
    }
  }

  Future<String?> sendOtp({
    required String identifier,
    required String channel,
    required String purpose,
  }) async {
    try {
      final resp = await _dio.post(
        '/auth/otp/send',
        data: {
          'identifier': identifier,
          'channel': channel,
          'purpose': purpose,
        },
      );
      final data = resp.data['data'] as Map<String, dynamic>;
      return data['devOtp'] as String?;
    } on DioException catch (e) {
      throw _apiClient.mapDioError(e);
    }
  }

  Future<void> resetPassword({
    required String identifier,
    required String otp,
    required String newPassword,
  }) async {
    try {
      await _dio.post(
        '/auth/reset-password',
        data: {
          'identifier': identifier,
          'otp': otp,
          'newPassword': newPassword,
        },
      );
    } on DioException catch (e) {
      throw _apiClient.mapDioError(e);
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post('/auth/logout');
    } catch (_) {
      // Clear local credentials even if offline during logout.
    } finally {
      await _storage.clearSession();
    }
  }

  Future<AuthUser> _persistAuthResponse(Map<String, dynamic> data) async {
    final user = AuthUser.fromJson(data['user'] as Map<String, dynamic>);
    final tokens = data['tokens'] as Map<String, dynamic>;
    await _storage.saveTokens(
      accessToken: tokens['accessToken'] as String,
      refreshToken: tokens['refreshToken'] as String,
    );
    await _storage.saveUserJson(jsonEncode(user.toJson()));
    return user;
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.watch(dioProvider),
    ref.watch(apiClientProvider),
    ref.watch(secureStorageProvider),
  );
});
