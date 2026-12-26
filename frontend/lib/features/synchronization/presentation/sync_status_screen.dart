import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import 'sync_controller.dart';

class SyncStatusScreen extends ConsumerStatefulWidget {
  const SyncStatusScreen({super.key});

  @override
  ConsumerState<SyncStatusScreen> createState() => _SyncStatusScreenState();
}

class _SyncStatusScreenState extends ConsumerState<SyncStatusScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(syncControllerProvider.notifier).refreshQueue());
  }

  @override
  Widget build(BuildContext context) {
    final sync = ref.watch(syncControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(title: const Text('Offline Sync & Conflict Queue')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.sync_rounded, color: AppColors.secondaryBlue),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Cloud Synchronization Status',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                      ),
                      if (sync.isSyncing)
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text('Pending Operations: ${sync.pendingCount}'),
                  Text('Unresolved Conflicts: ${sync.conflictCount}'),
                  Text(
                    'Last Sync: ${sync.lastPullAt?.toLocal().toString().split('.').first ?? 'Not synced yet'}',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: sync.isSyncing
                        ? null
                        : () async {
                            final res = await ref
                                .read(syncControllerProvider.notifier)
                                .syncActiveBusiness();
                            if (context.mounted && res != null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    res.serverReachable
                                        ? 'Synced: ${res.pushedCount} pushed, ${res.pulledCount} pulled, ${res.conflictCount} conflicts'
                                        : 'Server unreachable. Pending changes safely kept locally.',
                                  ),
                                ),
                              );
                            }
                          },
                    icon: const Icon(Icons.cloud_sync_outlined),
                    label: const Text('Sync Now'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (sync.items.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(Icons.check_circle_outline_rounded,
                        size: 40, color: AppColors.successGreen),
                    SizedBox(height: 8),
                    Text('All local changes are synchronized.',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            )
          else
            ...sync.items.map((item) {
              final isConflict = item.status == 'CONFLICT';
              Map<String, dynamic>? conflictDetails;
              if (item.conflictServerJson != null) {
                try {
                  conflictDetails = jsonDecode(item.conflictServerJson!) as Map<String, dynamic>;
                } catch (_) {}
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${item.entityType.toUpperCase()} • ${item.action}',
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: (isConflict
                                        ? AppColors.dangerRed
                                        : AppColors.warningOrange)
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                item.status,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: isConflict
                                      ? AppColors.dangerRed
                                      : AppColors.warningOrange,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'ID: ${item.entityId}',
                          style: const TextStyle(
                              fontSize: 11.5,
                              fontFamily: 'monospace',
                              color: AppColors.textSecondary),
                        ),
                        if (item.lastError != null) ...[
                          const SizedBox(height: 4),
                          Text(item.lastError!,
                              style: const TextStyle(
                                  fontSize: 12, color: AppColors.dangerRed)),
                        ],
                        if (isConflict) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Server version: ${conflictDetails?['serverSnapshot']?['version'] ?? '?'} • Updated on another device.',
                            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () => ref
                                      .read(syncControllerProvider.notifier)
                                      .resolveUseCloud(item),
                                  child: const Text('Use Cloud'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () => ref
                                      .read(syncControllerProvider.notifier)
                                      .resolveKeepLocal(item),
                                  child: const Text('Keep Local'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
