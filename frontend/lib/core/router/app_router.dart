import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/authentication/presentation/auth_controller.dart';
import '../../features/authentication/presentation/login_screen.dart';
import '../../features/authentication/presentation/register_screen.dart';
import '../../features/authentication/presentation/splash_screen.dart';
import '../../features/barcode/presentation/barcode_generator_screen.dart';
import '../../features/barcode/presentation/barcode_scanner_screen.dart';
import '../../features/business/presentation/business_controller.dart';
import '../../features/business/presentation/business_setup_screen.dart';
import '../../features/business/presentation/businesses_screen.dart';
import '../../features/customers/presentation/customer_detail_screen.dart';
import '../../features/customers/presentation/customer_form_screen.dart';
import '../../features/customers/presentation/customers_screen.dart';
import '../../features/dashboard/presentation/home_screen.dart';
import '../../features/navigation/presentation/create_hub_screen.dart';
import '../../features/navigation/presentation/module_page_scaffold.dart';
import '../../features/navigation/presentation/more_screen.dart';
import '../../features/products/presentation/categories_units_screens.dart';
import '../../features/products/presentation/product_detail_screen.dart';
import '../../features/products/presentation/product_form_screen.dart';
import '../../features/products/presentation/products_screen.dart';
import '../../features/synchronization/presentation/sync_status_screen.dart';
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
          () => ref.read(businessControllerProvider.notifier).loadBusinesses(),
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
        path: '/invoices/new',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const ModuleDetailPage(
          title: 'New Invoice',
          subtitle:
              'Step-based GST & Non-GST invoice generator with live tax calculation, barcode scan, manual item entry, and PDF export.',
          icon: Icons.receipt_long_rounded,
          phaseLabel: 'PHASE 4 MODULE',
          primaryActionLabel: 'Scan Product Barcode',
          primaryActionRoute: '/barcode-scan',
        ),
      ),
      GoRoute(
        path: '/quotations/new',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const ModuleDetailPage(
          title: 'New Quotation / Proforma',
          subtitle:
              'Create estimates, proforma invoices, and delivery challans with one-click conversion to finalized Tax Invoices.',
          icon: Icons.request_quote_rounded,
          phaseLabel: 'PHASE 4 MODULE',
        ),
      ),
      GoRoute(
        path: '/payments',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const ModuleDetailPage(
          title: 'Payments & Receipts',
          subtitle:
              'View verified payments, partial settlements, refunds, and generate payment receipts across Cash, UPI, Card, and Bank Transfer.',
          icon: Icons.payments_outlined,
          phaseLabel: 'PHASE 6 MODULE',
          primaryActionLabel: 'Record Payment',
          primaryActionRoute: '/payments/new',
        ),
      ),
      GoRoute(
        path: '/payments/new',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const ModuleDetailPage(
          title: 'Record Payment',
          subtitle:
              'Record verified partial or full invoice payments with automatic customer ledger and balance updates.',
          icon: Icons.add_card_rounded,
          phaseLabel: 'PHASE 6 MODULE',
        ),
      ),
      GoRoute(
        path: '/expenses',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const ModuleDetailPage(
          title: 'Expenses & Vendors',
          subtitle:
              'Log business expenses, vendor bills, payment modes, and receipt attachments.',
          icon: Icons.receipt_outlined,
          phaseLabel: 'PHASE 6 MODULE',
          primaryActionLabel: 'Record Expense',
          primaryActionRoute: '/expenses/new',
        ),
      ),
      GoRoute(
        path: '/expenses/new',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const ModuleDetailPage(
          title: 'Add Expense',
          subtitle:
              'Categorize operating expenses, link vendors, and attach receipt images.',
          icon: Icons.note_add_outlined,
          phaseLabel: 'PHASE 6 MODULE',
        ),
      ),
      GoRoute(
        path: '/reports',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const ModuleDetailPage(
          title: 'Reports & GST Analytics',
          subtitle:
              'Daily/Monthly/Yearly sales charts, GSTR summaries, outstanding receivables, profit estimates, and CSV/Excel/PDF exports.',
          icon: Icons.bar_chart_rounded,
          phaseLabel: 'PHASE 6 MODULE',
        ),
      ),
      GoRoute(
        path: '/templates',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const ModuleDetailPage(
          title: 'Invoice Template Builder',
          subtitle:
              '3-panel visual invoice designer supporting A4, A5, and thermal receipts with custom logos, stamps, signatures, and UPI QR.',
          icon: Icons.design_services_outlined,
          phaseLabel: 'PHASE 5 MODULE',
        ),
      ),
      GoRoute(
        path: '/team',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const ModuleDetailPage(
          title: 'Team, Roles & Audit Logs',
          subtitle:
              'Manage Owner, Admin, Accountant, Salesperson, and Viewer permissions and inspect business audit trails.',
          icon: Icons.admin_panel_settings_outlined,
          phaseLabel: 'PHASE 7 MODULE',
        ),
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
                builder: (_, __) => const TabListPlaceholder(
                  title: 'Invoices & Bills',
                  subtitle: 'Create GST Tax Invoices, Bills of Supply, Quotations & PDFs.',
                  icon: Icons.receipt_long_outlined,
                  actionLabel: 'Create New Invoice',
                  actionRoute: '/invoices/new',
                ),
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
