import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  SecureStorageService([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _keyAccessToken = 'auth_access_token';
  static const _keyRefreshToken = 'auth_refresh_token';
  static const _keyUserJson = 'auth_user_json';
  static const _keyActiveBusinessId = 'active_business_id';
  static const _keyDeviceUuid = 'device_uuid';
  static const _keyLocaleCode = 'app_locale_code';
  static const _keyThemeMode = 'app_theme_mode';
  static const _keyAppPrefsJson = 'app_prefs_json';

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.write(key: _keyAccessToken, value: accessToken);
    await _storage.write(key: _keyRefreshToken, value: refreshToken);
  }

  Future<String?> getAccessToken() => _storage.read(key: _keyAccessToken);
  Future<String?> getRefreshToken() => _storage.read(key: _keyRefreshToken);

  Future<void> saveUserJson(String userJson) =>
      _storage.write(key: _keyUserJson, value: userJson);
  Future<String?> getUserJson() => _storage.read(key: _keyUserJson);

  Future<void> saveActiveBusinessId(String businessId) =>
      _storage.write(key: _keyActiveBusinessId, value: businessId);
  Future<String?> getActiveBusinessId() => _storage.read(key: _keyActiveBusinessId);

  Future<void> saveDeviceUuid(String uuid) =>
      _storage.write(key: _keyDeviceUuid, value: uuid);
  Future<String?> getDeviceUuid() => _storage.read(key: _keyDeviceUuid);

  Future<void> saveLocaleCode(String languageCode) =>
      _storage.write(key: _keyLocaleCode, value: languageCode);
  Future<String?> getLocaleCode() => _storage.read(key: _keyLocaleCode);

  Future<void> saveThemeMode(String mode) =>
      _storage.write(key: _keyThemeMode, value: mode);
  Future<String?> getThemeMode() => _storage.read(key: _keyThemeMode);

  Future<void> saveAppPrefsJson(String jsonStr) =>
      _storage.write(key: _keyAppPrefsJson, value: jsonStr);
  Future<String?> getAppPrefsJson() => _storage.read(key: _keyAppPrefsJson);

  Future<void> clearSession() async {
    await _storage.delete(key: _keyAccessToken);
    await _storage.delete(key: _keyRefreshToken);
    await _storage.delete(key: _keyUserJson);
    await _storage.delete(key: _keyActiveBusinessId);
  }
}
