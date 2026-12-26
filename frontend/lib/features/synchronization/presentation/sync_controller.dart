import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../../core/network/connectivity_service.dart';
import '../../business/presentation/business_controller.dart';
import '../data/sync_repository.dart';

class SyncState {
  const SyncState({
    this.isSyncing = false,
    this.items = const [],
    this.logs = const [],
    this.lastPullAt,
    this.lastPushAt,
    this.lastSummary,
    this.integrityOk = true,
  });

  final bool isSyncing;
  final List<SyncOutboxData> items;
  final List<SyncLog> logs;
  final DateTime? lastPullAt;
  final DateTime? lastPushAt;
  final SyncSummary? lastSummary;
  final bool integrityOk;

  int get pendingCount =>
      items.where((i) => i.status == 'PENDING' || i.status == 'RETRY_SCHEDULED').length;
  int get failedCount => items.where((i) => i.status == 'RETRY_SCHEDULED').length;
  int get conflictCount => items.where((i) => i.status == 'CONFLICT').length;

  SyncState copyWith({
    bool? isSyncing,
    List<SyncOutboxData>? items,
    List<SyncLog>? logs,
    DateTime? lastPullAt,
    DateTime? lastPushAt,
    SyncSummary? lastSummary,
    bool? integrityOk,
  }) {
    return SyncState(
      isSyncing: isSyncing ?? this.isSyncing,
      items: items ?? this.items,
      logs: logs ?? this.logs,
      lastPullAt: lastPullAt ?? this.lastPullAt,
      lastPushAt: lastPushAt ?? this.lastPushAt,
      lastSummary: lastSummary ?? this.lastSummary,
      integrityOk: integrityOk ?? this.integrityOk,
    );
  }
}

class SyncController extends StateNotifier<SyncState> {
  SyncController(this._repo, this._connectivity, this._ref) : super(const SyncState()) {
    _onlineSub = _connectivity.onBecameOnline.listen((_) {
      syncActiveBusiness();
    });
  }

  final SyncRepository _repo;
  final ConnectivityService _connectivity;
  final Ref _ref;
  StreamSubscription<void>? _onlineSub;

  @override
  void dispose() {
    _onlineSub?.cancel();
    super.dispose();
  }

  Future<void> refreshQueue() async {
    final bizId = _ref.read(businessControllerProvider).activeBusiness?.id;
    if (bizId == null) return;
    final items = await _repo.getPendingAndConflictItems(bizId);
    final logs = await _repo.getRecentLogs(bizId);
    final meta = await _repo.getMeta(bizId);
    final ok = await _repo.checkLocalIntegrity();
    state = state.copyWith(
      items: items,
      logs: logs,
      lastPullAt: meta?.lastPullAt,
      lastPushAt: meta?.lastPushAt,
      integrityOk: ok,
    );
  }

  Future<SyncSummary?> syncActiveBusiness() async {
    final bizId = _ref.read(businessControllerProvider).activeBusiness?.id;
    if (bizId == null || state.isSyncing) return null;
    state = state.copyWith(isSyncing: true);
    _connectivity.markSyncStarted();
    try {
      final summary = await _repo.syncNow(bizId);
      final items = await _repo.getPendingAndConflictItems(bizId);
      final logs = await _repo.getRecentLogs(bizId);
      final meta = await _repo.getMeta(bizId);
      state = state.copyWith(
        isSyncing: false,
        items: items,
        logs: logs,
        lastPullAt: meta?.lastPullAt,
        lastPushAt: meta?.lastPushAt,
        lastSummary: summary,
      );
      _connectivity.markSyncFinished(
        serverReachable: summary.serverReachable,
        errorMessage: summary.conflictCount > 0
            ? '${summary.conflictCount} record conflict(s) need review'
            : summary.errorMessage,
      );
      return summary;
    } catch (e) {
      state = state.copyWith(isSyncing: false);
      _connectivity.markSyncFinished(
        serverReachable: false,
        errorMessage: e.toString(),
      );
      return null;
    }
  }

  Future<SyncSummary?> retryFailed() async {
    final bizId = _ref.read(businessControllerProvider).activeBusiness?.id;
    if (bizId == null) return null;
    await _repo.retryFailedOperations(bizId);
    return syncActiveBusiness();
  }

  Future<void> resolveKeepLocal(SyncOutboxData item) async {
    await _repo.resolveConflictKeepLocal(item);
    await syncActiveBusiness();
  }

  Future<void> resolveUseCloud(SyncOutboxData item) async {
    await _repo.resolveConflictUseCloud(item);
    await refreshQueue();
  }
}

final syncControllerProvider = StateNotifierProvider<SyncController, SyncState>((ref) {
  return SyncController(
    ref.watch(syncRepositoryProvider),
    ref.read(connectivityServiceProvider.notifier),
    ref,
  );
});
