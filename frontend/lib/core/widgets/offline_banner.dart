import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../l10n/locale_controller.dart';
import '../network/connectivity_service.dart';
import '../theme/app_theme.dart';

class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key, this.isOfflineSession = false});

  final bool isOfflineSession;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conn = ref.watch(connectivityServiceProvider);
    final s = ref.watch(stringsProvider);

    final showBanner = conn.status == ConnectionStatus.offline ||
        conn.status == ConnectionStatus.serverUnavailable ||
        conn.status == ConnectionStatus.syncError ||
        (isOfflineSession && !conn.serverReachable);

    if (!showBanner) {
      return const SizedBox.shrink();
    }

    final isError = conn.status == ConnectionStatus.syncError;
    final tint = isError ? AppColors.dangerRed : AppColors.warningOrange;
    final icon = isError
        ? Icons.sync_problem_rounded
        : (conn.status == ConnectionStatus.offline
            ? Icons.cloud_off_rounded
            : Icons.cloud_queue_rounded);

    final message = isError
        ? 'Sync paused — ${conn.lastSyncError ?? "Tap Sync Queue to review."}'
        : conn.status == ConnectionStatus.offline
            ? s.t('offlineBannerNoNet')
            : s.t('offlineBannerServerDown');

    return InkWell(
      onTap: () => context.push('/sync'),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        color: tint.withValues(alpha: 0.13),
        child: Row(
          children: [
            Icon(icon, size: 17, color: tint),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: tint,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.chevron_right_rounded, size: 18, color: tint),
          ],
        ),
      ),
    );
  }
}
