import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';

final connectivityStreamProvider = StreamProvider<List<ConnectivityResult>>((ref) {
  return Connectivity().onConnectivityChanged;
});

class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key, this.isOfflineSession = false});

  final bool isOfflineSession;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connAsync = ref.watch(connectivityStreamProvider);
    final isDisconnected = connAsync.maybeWhen(
      data: (results) =>
          results.isEmpty || results.every((r) => r == ConnectivityResult.none),
      orElse: () => false,
    );

    if (!isDisconnected && !isOfflineSession) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      color: AppColors.warningOrange.withValues(alpha: 0.14),
      child: Row(
        children: [
          const Icon(Icons.cloud_off, size: 18, color: AppColors.warningOrange),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              isDisconnected
                  ? 'Offline Mode — Changes are saved locally and queued for sync.'
                  : 'Using cached session — verifying server connectivity.',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.warningOrange,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
