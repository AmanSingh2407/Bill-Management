import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/authentication/presentation/auth_controller.dart';
import '../../features/authentication/presentation/login_screen.dart';
import '../../features/authentication/presentation/register_screen.dart';
import '../../features/authentication/presentation/splash_screen.dart';
import '../../features/barcode/presentation/barcode_generator_screen.dart';
import '../../features/barcode/presentation/barcode_scanner_screen.dart';
import '../../features/branches/presentation/branches_warehouses_accounting_screen.dart';
import '../../features/business/presentation/business_controller.dart';
import '../../features/business/presentation/business_setup_screen.dart';
import '../../features/business/presentation/businesses_screen.dart';
import '../../features/customers/presentation/customer_detail_screen.dart';
import '../../features/customers/presentation/customer_form_screen.dart';
import '../../features/customers/presentation/customers_screen.dart';
import '../../features/dashboard/presentation/home_screen.dart';
import '../../features/engagement/presentation/engagement_screens.dart';
import '../../features/expenses/presentation/expenses_screen.dart';
import '../../features/industry_modules/presentation/industry_modules_screen.dart';
import '../../features/inventory/presentation/inventory_hub_screen.dart';
import '../../features/invoices/presentation/invoice_detail_screen.dart';
import '../../features/invoices/presentation/invoice_prep_screen.dart';
import '../../features/invoices/presentation/invoices_list_screen.dart';
import '../../features/invoices/presentation/payments_screen.dart';
import '../../features/navigation/presentation/create_hub_screen.dart';
import '../../features/navigation/presentation/module_page_scaffold.dart';
import '../../features/navigation/presentation/more_screen.dart';
import '../../features/pos/presentation/pos_screen.dart';
import '../../features/products/presentation/categories_units_screens.dart';
import '../../features/products/presentation/product_detail_screen.dart';
import '../../features/products/presentation/product_form_screen.dart';
import '../../features/products/presentation/products_screen.dart';
import '../../features/reports/presentation/reports_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/settings/presentation/team_management_screen.dart';
import '../../features/subscriptions/presentation/subscriptions_screen.dart';
import '../../features/suppliers/presentation/suppliers_and_purchases_screen.dart';
import '../../features/synchronization/presentation/sync_status_screen.dart';
import '../../features/templates/presentation/templates_gallery_screen.dart';
import '../l10n/language_selector_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/app_shell.dart';

class TabListPlaceholder extends StatelessWidget {
  const TabListPlaceholder({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.actionLabel,
    required this.actionRoute,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String actionLabel;
  final String actionRoute;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.primaryNavy.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, size: 38, color: AppColors.primaryNavy),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton.icon(
                    onPressed: () => context.push(actionRoute),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(actionLabel),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authControllerProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    redirect: (context, state) {
      final loc = state.matchedLocation;
      if (!auth.isInitialized) {
        return loc == '/splash' ? null : '/splash';
      }
      final isAuthRoute = loc == '/login' || loc == '/register' || loc == '/splash';
      if (!auth.isAuthenticated && loc != '/login' && loc != '/register') {
        return '/login';
      }
      if (auth.isAuthenticated && isAuthRoute) {
        Future.microtask(
          () => ref.read(businessControllerProvider.notifier).loadBusinesses(userId: auth.user?.id),
        );
        return '/home';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(
        path: '/businesses',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const BusinessesScreen(),
      ),
      GoRoute(
        path: '/business-setup',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const BusinessSetupScreen(),
      ),
      GoRoute(
        path: '/create',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const CreateHubScreen(),
      ),
      GoRoute(
        path: '/profile',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/customers/new',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const CustomerFormScreen(),
      ),
      GoRoute(
        path: '/customers/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) =>
            CustomerDetailScreen(customerId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/products',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const ProductsScreen(),
      ),
      GoRoute(
        path: '/products/new',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const ProductFormScreen(),
      ),
      GoRoute(
        path: '/products/voice',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const ProductFormScreen(startVoiceImmediately: true),
      ),
      GoRoute(
        path: '/products/quick-add',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const ProductFormScreen(quickAddMode: true),
      ),
      GoRoute(
        path: '/products/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) =>
            ProductDetailScreen(productId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/categories',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const CategoriesScreen(),
      ),
      GoRoute(
        path: '/units',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const UnitsScreen(),
      ),
      GoRoute(
        path: '/barcode-scan',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const BarcodeScannerScreen(),
      ),
      GoRoute(
        path: '/barcode-generator',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const BarcodeGeneratorScreen(),
      ),
      GoRoute(
        path: '/sync',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const SyncStatusScreen(),
      ),
      GoRoute(
        path: '/language',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const LanguageSelectorScreen(),
      ),
      GoRoute(
        path: '/invoices/new',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const InvoicePrepScreen(),
      ),
      GoRoute(
        path: '/invoices/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) =>
            InvoiceDetailScreen(invoiceId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/quotations',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const InvoicesListScreen(initialTypeFilter: 'QUOTATION'),
      ),
      GoRoute(
        path: '/quotations/new',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const InvoicePrepScreen(initialType: 'QUOTATION'),
      ),
      GoRoute(
        path: '/payments',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const PaymentsListScreen(),
      ),
      GoRoute(
        path: '/payments/new',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const RecordPaymentScreen(),
      ),
      GoRoute(
        path: '/expenses',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const ExpensesScreen(),
      ),
      GoRoute(
        path: '/expenses/new',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const ExpensesScreen(openAddInitially: true),
      ),
      GoRoute(
        path: '/reports',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const ReportsScreen(),
      ),
      GoRoute(
        path: '/templates',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const TemplatesGalleryScreen(),
      ),
      GoRoute(
        path: '/team',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const TeamManagementScreen(),
      ),
      GoRoute(
        path: '/pos',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const PosScreen(),
      ),
      GoRoute(
        path: '/inventory',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const InventoryHubScreen(),
      ),
      GoRoute(
        path: '/suppliers',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const SuppliersAndPurchasesScreen(initialTab: 1),
      ),
      GoRoute(
        path: '/purchases',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const SuppliersAndPurchasesScreen(initialTab: 0),
      ),
      GoRoute(
        path: '/branches',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const BranchesWarehousesScreen(),
      ),
      GoRoute(
        path: '/warehouses',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const BranchesWarehousesScreen(),
      ),
      GoRoute(
        path: '/accounting',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const AccountingScreen(),
      ),
      GoRoute(
        path: '/subscriptions',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const SubscriptionsScreen(),
      ),
      GoRoute(
        path: '/industry-modules',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const IndustryModulesScreen(),
      ),
      GoRoute(
        path: '/notifications',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/support',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const SupportScreen(),
      ),
      GoRoute(
        path: '/settings',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const SettingsScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/invoices',
                builder: (_, __) => const InvoicesListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/create-tab',
                builder: (_, __) => const CreateHubScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/customers',
                builder: (_, __) => const CustomersScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/more',
                builder: (_, __) => const MoreScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
