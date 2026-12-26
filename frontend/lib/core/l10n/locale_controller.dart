import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../network/api_client.dart';
import '../storage/secure_storage_service.dart';
import 'app_strings.dart';

class LocaleController extends StateNotifier<Locale> {
  LocaleController(this._storage) : super(const Locale('en')) {
    _loadSaved();
  }

  final SecureStorageService _storage;

  Future<void> _loadSaved() async {
    final code = await _storage.getLocaleCode();
    if (code != null && AppLanguages.supported.any((l) => l.code == code)) {
      state = Locale(code);
    }
  }

  Future<void> setLanguage(String languageCode) async {
    final valid = AppLanguages.byCode(languageCode);
    state = Locale(valid.code);
    await _storage.saveLocaleCode(valid.code);
  }
}

final localeControllerProvider = StateNotifierProvider<LocaleController, Locale>((ref) {
  return LocaleController(ref.watch(secureStorageProvider));
});

final activeLanguageProvider = Provider<SupportedLanguage>((ref) {
  final locale = ref.watch(localeControllerProvider);
  return AppLanguages.byCode(locale.languageCode);
});

final stringsProvider = Provider<AppStrings>((ref) {
  final locale = ref.watch(localeControllerProvider);
  return AppStrings.ofLocale(locale);
});
