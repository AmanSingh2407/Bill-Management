import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/constants/app_constants.dart';
import 'core/l10n/app_strings.dart';
import 'core/l10n/locale_controller.dart';
import 'core/entitlements/entitlement_service.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/authentication/presentation/auth_controller.dart';
import 'features/business/presentation/business_controller.dart';
import 'features/customers/presentation/customers_controller.dart';
import 'features/invoices/presentation/invoices_controller.dart';
import 'features/products/presentation/products_controller.dart';
import 'features/synchronization/presentation/sync_controller.dart';

class SmartBillingApp extends ConsumerWidget {
  const SmartBillingApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(authControllerProvider, (prev, next) {
      if (prev?.isAuthenticated != true && next.isAuthenticated) {
        ref.read(businessControllerProvider.notifier).loadBusinesses(userId: next.user?.id);
      }
    });

    ref.listen(businessControllerProvider, (prev, next) {
      final prevId = prev?.activeBusiness?.id;
      final nextId = next.activeBusiness?.id;
      if (nextId != null && nextId != prevId) {
        ref.read(syncControllerProvider.notifier).syncActiveBusiness().then((_) {
          ref.read(customersControllerProvider.notifier).load(syncRemote: false);
          ref.read(productsControllerProvider.notifier).load(syncRemote: false);
          ref.read(invoicesControllerProvider.notifier).load(syncRemote: false);
          ref.read(entitlementControllerProvider.notifier).loadAll(syncRemote: true);
        });
      }
    });

    final router = ref.watch(routerProvider);
    final locale = ref.watch(localeControllerProvider);
    final themeMode = ref.watch(themeControllerProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      locale: locale,
      supportedLocales: AppLanguages.supportedLocales,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
