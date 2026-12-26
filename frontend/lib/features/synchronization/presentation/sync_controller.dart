import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/app_database.dart';
import '../../business/presentation/business_controller.dart';
import '../data/sync_repository.dart';

class SyncState {
  const SyncState({
    this.isSyncing = false,
    this.items = const [],
    this.lastPullAt,
    this.lastPushAt,
    this.lastSummary,
  });

  final bool isSyncing;
  final List<SyncOutboxData> items;
  final DateTime? lastPullAt;
  final DateTime? lastPushAt;
  final SyncSummary? lastSummary;

  int get pendingCount =>
      items.where((i) => i.status == 'PENDING' || i.status == 'RETRY_SCHEDULED').length;
  int get conflictCount => items.where((i) => i.status == 'CONFLICT').length;

  SyncState copyWith({
    bool? isSyncing,
    List<SyncOutboxData>? items,
    DateTime? lastPullAt,
    DateTime? lastPushAt,
    SyncSummary? lastSummary,
  }) {
    return SyncState(
      isSyncing: isSyncing ?? this.isSyncing,
      items: items ?? this.items,
      lastPullAt: lastPullAt ?? this.lastPullAt,
      lastPushAt: lastPushAt ?? this.lastPushAt,
      lastSummary: lastSummary ?? this.lastSummary,
    );
  }
}

class SyncController extends StateNotifier<SyncState> {
  SyncController(this._repo, this._ref) : super(const SyncState()) {
    _connSub = Connectivity().onConnectivityChanged.listen((results) {
      final hasLink = results.any((r) => r != ConnectivityResult.none);
      if (hasLink) {
        syncActiveBusiness();
      }
    });
  }

  final SyncRepository _repo;
  final Ref _ref;
  StreamSubscription<List<ConnectivityResult>>? _connSub;

  @override
  void dispose() {
    _connSub?.cancel();
    super.dispose();
  }

  Future<void> refreshQueue() async {
    final bizId = _ref.read(businessControllerProvider).activeBusiness?.id;
    if (bizId == null) return;
    final items = await _repo.getPendingAndConflictItems(bizId);
    final meta = await _repo.getMeta(bizId);
    state = state.copyWith(
      items: items,
      lastPullAt: meta?.lastPullAt,
      lastPushAt: meta?.lastPushAt,
    );
  }

  Future<SyncSummary?> syncActiveBusiness() async {
    final bizId = _ref.read(businessControllerProvider).activeBusiness?.id;
    if (bizId == null || state.isSyncing) return null;
    state = state.copyWith(isSyncing: true);
    try {
      final summary = await _repo.syncNow(bizId);
      final items = await _repo.getPendingAndConflictItems(bizId);
      final meta = await _repo.getMeta(bizId);
      state = state.copyWith(
        isSyncing: false,
        items: items,
        lastPullAt: meta?.lastPullAt,
        lastPushAt: meta?.lastPushAt,
        lastSummary: summary,
      );
      return summary;
    } catch (_) {
      state = state.copyWith(isSyncing: false);
      return null;
    }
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
  return SyncController(ref.watch(syncRepositoryProvider), ref);
});
