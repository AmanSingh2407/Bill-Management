import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/network/connectivity_service.dart';
import '../../features/authentication/presentation/auth_controller.dart';
import '../../features/business/presentation/business_controller.dart';
import '../../features/synchronization/presentation/sync_controller.dart';
import '../theme/app_theme.dart';
import 'offline_banner.dart';

class AppShell extends ConsumerWidget {
  const AppShell({
    super.key,
    required this.navigationShell,
  });

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final biz = ref.watch(businessControllerProvider);
    final activeBiz = biz.activeBusiness;
    final initials = (activeBiz?.name.isNotEmpty == true)
        ? activeBiz!.name.trim().substring(0, 1).toUpperCase()
        : 'S';

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: InkWell(
          onTap: () => context.push('/businesses'),
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primaryNavy,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              activeBiz?.name ?? 'Select Business',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 2),
                          const Icon(Icons.keyboard_arrow_down_rounded,
                              size: 18, color: AppColors.textSecondary),
                        ],
                      ),
                      if (activeBiz != null)
                        Text(
                          '${activeBiz.role} • ${activeBiz.isGstEnabled ? 'GST Enabled' : 'Non-GST'}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          Consumer(
            builder: (context, ref, _) {
              final conn = ref.watch(connectivityServiceProvider);
              final sync = ref.watch(syncControllerProvider);
              final hasAttention = sync.conflictCount > 0 || sync.failedCount > 0;
              final Color badgeColor;
              final IconData badgeIcon;
              final String badgeText;

              if (sync.isSyncing || conn.status == ConnectionStatus.syncing) {
                badgeColor = AppColors.secondaryBlue;
                badgeIcon = Icons.sync_rounded;
                badgeText = 'Syncing';
              } else if (hasAttention) {
                badgeColor = AppColors.dangerRed;
                badgeIcon = Icons.sync_problem_rounded;
                badgeText = '${sync.conflictCount + sync.failedCount} Issue';
              } else if (sync.pendingCount > 0) {
                badgeColor = AppColors.warningOrange;
                badgeIcon = Icons.cloud_upload_outlined;
                badgeText = '${sync.pendingCount} Pending';
              } else if (!conn.serverReachable) {
                badgeColor = AppColors.warningOrange;
                badgeIcon = Icons.cloud_off_rounded;
                badgeText = 'Offline';
              } else {
                badgeColor = AppColors.successGreen;
                badgeIcon = Icons.cloud_done_rounded;
                badgeText = 'Online';
              }

              return InkWell(
                onTap: () => context.push('/sync'),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(badgeIcon, size: 13, color: badgeColor),
                      const SizedBox(width: 4),
                      Text(
                        badgeText,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: badgeColor,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Businesses',
            icon: const Icon(Icons.swap_horiz_rounded),
            onPressed: () => context.push('/businesses'),
          ),
          IconButton(
            tooltip: 'Account & Profile',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => context.push('/profile'),
          ),
        ],
      ),
      body: Column(
        children: [
          OfflineBanner(isOfflineSession: auth.isOfflineSession),
          Expanded(child: navigationShell),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.borderSlate)),
        ),
        child: NavigationBar(
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: (index) {
            if (index == 2) {
              context.push('/create');
              return;
            }
            navigationShell.goBranch(
              index,
              initialLocation: index == navigationShell.currentIndex,
            );
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long_rounded),
              label: 'Invoices',
            ),
            NavigationDestination(
              icon: Icon(Icons.add_circle_outline),
              selectedIcon: Icon(Icons.add_circle),
              label: 'Create',
            ),
            NavigationDestination(
              icon: Icon(Icons.people_outline),
              selectedIcon: Icon(Icons.people_rounded),
              label: 'Customers',
            ),
            NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view_rounded),
              label: 'More',
            ),
          ],
        ),
      ),
    );
  }
}
