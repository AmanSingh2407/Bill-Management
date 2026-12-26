import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'api_client.dart';

enum ConnectionStatus {
  online,
  offline,
  serverUnavailable,
  syncing,
  syncError,
}

class ConnectivitySnapshot {
  const ConnectivitySnapshot({
    this.status = ConnectionStatus.serverUnavailable,
    this.hasNetworkLink = false,
    this.serverReachable = false,
    this.isSyncing = false,
    this.lastCheckedAt,
    this.lastSyncError,
  });

  final ConnectionStatus status;
  final bool hasNetworkLink;
  final bool serverReachable;
  final bool isSyncing;
  final DateTime? lastCheckedAt;
  final String? lastSyncError;

  String get label {
    switch (status) {
      case ConnectionStatus.online:
        return 'Online';
      case ConnectionStatus.offline:
        return 'Offline';
      case ConnectionStatus.serverUnavailable:
        return 'Server Down';
      case ConnectionStatus.syncing:
        return 'Syncing';
      case ConnectionStatus.syncError:
        return 'Sync Error';
    }
  }

  ConnectivitySnapshot copyWith({
    ConnectionStatus? status,
    bool? hasNetworkLink,
    bool? serverReachable,
    bool? isSyncing,
    DateTime? lastCheckedAt,
    String? lastSyncError,
    bool clearError = false,
  }) {
    return ConnectivitySnapshot(
      status: status ?? this.status,
      hasNetworkLink: hasNetworkLink ?? this.hasNetworkLink,
      serverReachable: serverReachable ?? this.serverReachable,
      isSyncing: isSyncing ?? this.isSyncing,
      lastCheckedAt: lastCheckedAt ?? this.lastCheckedAt,
      lastSyncError: clearError ? null : (lastSyncError ?? this.lastSyncError),
    );
  }
}

class ConnectivityService extends StateNotifier<ConnectivitySnapshot> {
  ConnectivityService(this._apiClient, {bool bindPlatformStream = true})
      : super(const ConnectivitySnapshot()) {
    if (bindPlatformStream) {
      _connSub = Connectivity().onConnectivityChanged.listen(_onConnectivityEvent);
      checkNow();
    }
  }

  final ApiClient _apiClient;
  StreamSubscription<List<ConnectivityResult>>? _connSub;
  Timer? _debounce;
  bool _checking = false;
  final _reconnectController = StreamController<void>.broadcast();

  Stream<void> get onBecameOnline => _reconnectController.stream;

  void _onConnectivityEvent(List<ConnectivityResult> results) {
    final hasLink = results.any((r) => r != ConnectivityResult.none);
    if (!hasLink) {
      state = state.copyWith(
        hasNetworkLink: false,
        serverReachable: false,
        status: ConnectionStatus.offline,
        lastCheckedAt: DateTime.now(),
      );
      return;
    }

    state = state.copyWith(hasNetworkLink: true);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 650), () => checkNow());
  }

  Future<bool> checkNow() async {
    if (_checking) return state.serverReachable;
    _checking = true;
    try {
      final linkResults = await Connectivity().checkConnectivity();
      final hasLink = linkResults.any((r) => r != ConnectivityResult.none);
      if (!hasLink) {
        state = state.copyWith(
          hasNetworkLink: false,
          serverReachable: false,
          status: ConnectionStatus.offline,
          lastCheckedAt: DateTime.now(),
        );
        return false;
      }

      final wasReachable = state.serverReachable;
      final reachable = await _apiClient.isServerReachable();
      final nextStatus = state.isSyncing
          ? ConnectionStatus.syncing
          : (reachable
              ? (state.lastSyncError != null ? ConnectionStatus.syncError : ConnectionStatus.online)
              : ConnectionStatus.serverUnavailable);

      state = state.copyWith(
        hasNetworkLink: true,
        serverReachable: reachable,
        status: nextStatus,
        lastCheckedAt: DateTime.now(),
      );

      if (reachable && !wasReachable) {
        _reconnectController.add(null);
      }
      return reachable;
    } catch (_) {
      state = state.copyWith(
        serverReachable: false,
        status: ConnectionStatus.serverUnavailable,
        lastCheckedAt: DateTime.now(),
      );
      return false;
    } finally {
      _checking = false;
    }
  }

  void markSyncStarted() {
    state = state.copyWith(
      isSyncing: true,
      status: ConnectionStatus.syncing,
      clearError: true,
    );
  }

  void markSyncFinished({required bool serverReachable, String? errorMessage}) {
    final nextStatus = !serverReachable
        ? (state.hasNetworkLink ? ConnectionStatus.serverUnavailable : ConnectionStatus.offline)
        : (errorMessage != null ? ConnectionStatus.syncError : ConnectionStatus.online);

    state = state.copyWith(
      isSyncing: false,
      serverReachable: serverReachable,
      status: nextStatus,
      lastSyncError: errorMessage,
      clearError: errorMessage == null,
      lastCheckedAt: DateTime.now(),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _connSub?.cancel();
    _reconnectController.close();
    super.dispose();
  }
}

final connectivityServiceProvider =
    StateNotifierProvider<ConnectivityService, ConnectivitySnapshot>((ref) {
  return ConnectivityService(ref.watch(apiClientProvider));
});
