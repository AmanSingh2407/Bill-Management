import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_billing/core/l10n/app_strings.dart';
import 'package:smart_billing/core/l10n/language_selector_screen.dart';
import 'package:smart_billing/core/l10n/locale_controller.dart';
import 'package:smart_billing/core/network/api_client.dart';
import 'package:smart_billing/core/storage/secure_storage_service.dart';

class _FakeStorage extends SecureStorageService {
  String? savedLocale;

  @override
  Future<void> saveLocaleCode(String languageCode) async {
    savedLocale = languageCode;
  }

  @override
  Future<String?> getLocaleCode() async => savedLocale;
}

void main() {
  test('AppStrings provides translations for all 6 supported languages with English fallback', () {
    for (final lang in AppLanguages.supported) {
      final s = AppStrings(lang.code);
      expect(s.t('navHome'), isNotEmpty);
      expect(s.t('appLanguage'), isNotEmpty);
      expect(s.t('signInBtn'), isNotEmpty);
    }

    expect(const AppStrings('hi').t('navHome'), 'होम');
    expect(const AppStrings('mr').t('navCustomers'), 'ग्राहक');
    expect(const AppStrings('gu').t('navInvoices'), 'બિલ');
    expect(const AppStrings('ta').t('navHome'), 'முகப்பு');
    expect(const AppStrings('bn').t('navHome'), 'হোম');
    expect(const AppStrings('xx').t('navHome'), 'Home');
  });

  test('LocaleController persists selected language across restarts without losing preference', () async {
    final storage = _FakeStorage();
    final controller1 = LocaleController(storage);
    await controller1.setLanguage('hi');
    expect(storage.savedLocale, 'hi');

    // Recreate controller to simulate cold app restart
    final controller2 = LocaleController(storage);
    await Future<void>.delayed(Duration.zero);
    expect(controller2.state.languageCode, 'hi');
  });

  testWidgets('LanguageSelectorScreen switches app language live on tap', (tester) async {
    final storage = _FakeStorage();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          secureStorageProvider.overrideWithValue(storage),
        ],
        child: Consumer(
          builder: (context, ref, _) {
            final locale = ref.watch(localeControllerProvider);
            return MaterialApp(
              locale: locale,
              home: Scaffold(
                body: Builder(
                  builder: (ctx) => Center(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          ctx,
                          MaterialPageRoute(builder: (_) => const LanguageSelectorScreen()),
                        );
                      },
                      child: Text(ref.watch(stringsProvider).t('navHome')),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );

    expect(find.text('Home'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();

    expect(find.text('हिन्दी (Hindi)'), findsOneWidget);
    await tester.tap(find.text('हिन्दी (Hindi)'));
    await tester.pumpAndSettle();

    expect(storage.savedLocale, 'hi');
    expect(find.text('होम'), findsOneWidget);
  });
}
