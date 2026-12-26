import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../../core/l10n/locale_controller.dart';
import '../../../core/network/connectivity_service.dart';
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
    Future.microtask(() async {
      await ref.read(connectivityServiceProvider.notifier).checkNow();
      await ref.read(syncControllerProvider.notifier).refreshQueue();
    });
  }

  String _humanSummary(SyncState sync) {
    if (sync.isSyncing) return 'Synchronizing pending records with cloud...';
    if (sync.conflictCount > 0 || sync.failedCount > 0) {
      final totalAttention = sync.conflictCount + sync.failedCount;
      return '$totalAttention record(s) need attention.';
    }
    if (sync.pendingCount > 0) {
      return '${sync.pendingCount} record(s) waiting to sync.';
    }
    return 'Synchronization completed. All local records are up to date.';
  }

  @override
  Widget build(BuildContext context) {
    final sync = ref.watch(syncControllerProvider);
    final conn = ref.watch(connectivityServiceProvider);
    final s = ref.watch(stringsProvider);
    final appliedLogs = sync.logs.where((l) => l.status == 'APPLIED' || l.status == 'DUPLICATE_IGNORED').length;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(
        title: Text(s.t('syncEngineTitle')),
        actions: [
          IconButton(
            tooltip: 'Check Connectivity',
            icon: const Icon(Icons.network_check_rounded),
            onPressed: () async {
              await ref.read(connectivityServiceProvider.notifier).checkNow();
              await ref.read(syncControllerProvider.notifier).refreshQueue();
            },
          ),
        ],
      ),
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
                      Icon(
                        conn.serverReachable ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
                        color: conn.serverReachable ? AppColors.successGreen : AppColors.warningOrange,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _humanSummary(sync),
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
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
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _MetricPill(
                        label: conn.hasNetworkLink ? 'Network: Up' : 'Network: Off',
                        color: conn.hasNetworkLink ? AppColors.successGreen : AppColors.dangerRed,
                      ),
                      _MetricPill(
                        label: conn.serverReachable ? 'Backend: Reachable' : 'Backend: Unreachable',
                        color: conn.serverReachable ? AppColors.successGreen : AppColors.warningOrange,
                      ),
                      _MetricPill(
                        label: 'SQLite: ${sync.integrityOk ? "Healthy" : "Check"}',
                        color: sync.integrityOk ? AppColors.secondaryBlue : AppColors.dangerRed,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(child: _CountTile(label: 'Pending', count: sync.pendingCount, color: AppColors.warningOrange)),
                      const SizedBox(width: 8),
                      Expanded(child: _CountTile(label: 'Completed', count: appliedLogs, color: AppColors.successGreen)),
                      const SizedBox(width: 8),
                      Expanded(child: _CountTile(label: 'Failed', count: sync.failedCount, color: AppColors.dangerRed)),
                      const SizedBox(width: 8),
                      Expanded(child: _CountTile(label: 'Conflicts', count: sync.conflictCount, color: AppColors.dangerRed)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Last Successful Sync: ${sync.lastPullAt?.toLocal().toString().split('.').first ?? 'Not synced yet'}',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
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
                          label: Text(s.t('syncNow')),
                        ),
                      ),
                      if (sync.failedCount > 0) ...[
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                            onPressed: sync.isSyncing
                                ? null
                                : () => ref.read(syncControllerProvider.notifier).retryFailed(),
                            icon: const Icon(Icons.refresh_rounded),
                            label: Text(s.t('retryFailed')),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Pending Queue & Conflicts',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (sync.items.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(Icons.check_circle_outline_rounded,
                        size: 36, color: AppColors.successGreen),
                    SizedBox(height: 6),
                    Text('No pending operations in the local outbox.',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            )
          else
            ...sync.items.map((item) => _OutboxCard(item: item)),
          const SizedBox(height: 18),
          const Text(
            'Recent Sync History',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (sync.logs.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Sync activity logs will appear after your first push or pull.',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
              ),
            )
          else
            ...sync.logs.take(15).map(
                  (log) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        dense: true,
                        leading: Icon(
                          log.status == 'APPLIED' || log.status == 'DUPLICATE_IGNORED'
                              ? Icons.check_circle_outline_rounded
                              : (log.status == 'CONFLICT'
                                  ? Icons.warning_amber_rounded
                                  : Icons.error_outline_rounded),
                          color: log.status == 'APPLIED' || log.status == 'DUPLICATE_IGNORED'
                              ? AppColors.successGreen
                              : AppColors.dangerRed,
                        ),
                        title: Text(
                          '${log.entityType.toUpperCase()} • ${log.action} (${log.status})',
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                        subtitle: Text(
                          log.errorMessage ?? log.createdAt.toLocal().toString().split('.').first,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11.5),
                        ),
                      ),
                    ),
                  ),
                ),
        ],
      ),
    );
  }
}

class _OutboxCard extends ConsumerWidget {
  const _OutboxCard({required this.item});

  final SyncOutboxData item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                  _MetricPill(
                    label: item.status,
                    color: isConflict ? AppColors.dangerRed : AppColors.warningOrange,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Entity ID: ${item.entityId} • Retries: ${item.retryCount}',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontFamily: 'monospace',
                  color: AppColors.textSecondary,
                ),
              ),
              if (item.lastError != null) ...[
                const SizedBox(height: 4),
                Text(
                  item.lastError!,
                  style: const TextStyle(fontSize: 12, color: AppColors.dangerRed),
                ),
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
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => ConflictReviewScreen(item: item)),
                          );
                        },
                        child: const Text('Review Both'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () =>
                            ref.read(syncControllerProvider.notifier).resolveUseCloud(item),
                        child: const Text('Use Cloud'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () =>
                            ref.read(syncControllerProvider.notifier).resolveKeepLocal(item),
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
  }
}

class ConflictReviewScreen extends ConsumerWidget {
  const ConflictReviewScreen({super.key, required this.item});

  final SyncOutboxData item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localMap = _safeDecode(item.payloadJson);
    final serverDecoded = _safeDecode(item.conflictServerJson ?? '{}');
    final serverMap = (serverDecoded['serverSnapshot'] as Map<String, dynamic>?) ?? {};
    final allKeys = <String>{...localMap.keys, ...serverMap.keys}.toList()..sort();

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      appBar: AppBar(title: Text('Resolve ${item.entityType.toUpperCase()} Conflict')),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppColors.warningOrange.withValues(alpha: 0.12),
            padding: const EdgeInsets.all(14),
            child: const Text(
              'Compare your local offline changes against the latest cloud version before deciding.',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.warningOrange),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: allKeys.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, idx) {
                final key = allKeys[idx];
                final lv = localMap[key]?.toString() ?? '—';
                final sv = serverMap[key]?.toString() ?? '—';
                final differs = lv != sv;
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                key,
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                              ),
                            ),
                            if (differs)
                              const Text(
                                'CHANGED',
                                style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.dangerRed),
                              ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text('Local: $lv', style: const TextStyle(fontSize: 12.5)),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Cloud: $sv',
                                style: const TextStyle(fontSize: 12.5, color: AppColors.secondaryBlue),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                      onPressed: () async {
                        await ref.read(syncControllerProvider.notifier).resolveUseCloud(item);
                        if (context.mounted) Navigator.pop(context);
                      },
                      child: const Text('Use Cloud Version'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        await ref.read(syncControllerProvider.notifier).resolveKeepLocal(item);
                        if (context.mounted) Navigator.pop(context);
                      },
                      child: const Text('Keep Local Changes'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _safeDecode(String jsonStr) {
    try {
      final res = jsonDecode(jsonStr);
      return res is Map<String, dynamic> ? res : {};
    } catch (_) {
      return {};
    }
  }
}

class _MetricPill extends StatelessWidget {
  const _MetricPill({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: color),
      ),
    );
  }
}

class _CountTile extends StatelessWidget {
  const _CountTile({required this.label, required this.count, required this.color});

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.borderSlate),
      ),
      child: Column(
        children: [
          Text(
            '$count',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: color),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
