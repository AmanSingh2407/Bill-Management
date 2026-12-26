import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../domain/auth_models.dart';

class AuthRepository {
  AuthRepository(this._db, this._dio, this._apiClient, this._storage);

  final AppDatabase _db;
  final Dio _dio;
  final ApiClient _apiClient;
  final SecureStorageService _storage;

  Future<String> getOrCreateDeviceUuid() async {
    var deviceUuid = await _storage.getDeviceUuid();
    if (deviceUuid == null || deviceUuid.isEmpty) {
      deviceUuid = const Uuid().v4();
      await _storage.saveDeviceUuid(deviceUuid);
    }
    await _db.into(_db.deviceInformation).insertOnConflictUpdate(
          DeviceInformationCompanion.insert(
            deviceUuid: deviceUuid,
            platform: const Value('ANDROID'),
            appVersion: const Value('1.0.0'),
          ),
        );
    return deviceUuid;
  }

  Future<AuthUser?> restoreCachedSession() async {
    final access = await _storage.getAccessToken();
    if (access == null || access.isEmpty) return null;

    final userJson = await _storage.getUserJson();
    if (userJson != null && userJson.isNotEmpty) {
      try {
        final decoded = jsonDecode(userJson) as Map<String, dynamic>;
        final user = AuthUser.fromJson(decoded);
        await _cacheUser(user);
        return user;
      } catch (_) {}
    }

    final localUsers = await _db.select(_db.localUsers).get();
    final first = localUsers.firstOrNull;
    if (first == null) return null;
    return AuthUser(
      id: first.id,
      fullName: first.fullName,
      email: first.email,
      phone: first.phone,
    );
  }

  Future<void> _cacheUser(AuthUser user) async {
    await _db.into(_db.localUsers).insertOnConflictUpdate(
          LocalUsersCompanion.insert(
            id: user.id,
            fullName: user.fullName,
            email: Value(user.email),
            phone: Value(user.phone),
            syncStatus: const Value('SYNCED'),
            updatedAt: Value(DateTime.now()),
          ),
        );
  }

  Future<AuthUser?> fetchCurrentUser() async {
    try {
      final resp = await _dio.get('/auth/me');
      final user = AuthUser.fromJson(resp.data['data'] as Map<String, dynamic>);
      await _storage.saveUserJson(jsonEncode(user.toJson()));
      await _cacheUser(user);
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
    await _cacheUser(user);
    return user;
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(dioProvider),
    ref.watch(apiClientProvider),
    ref.watch(secureStorageProvider),
  );
});
