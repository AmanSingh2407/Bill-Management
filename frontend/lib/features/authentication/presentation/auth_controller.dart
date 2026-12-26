import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../data/auth_repository.dart';
import '../domain/auth_models.dart';

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._repo, this._apiClient) : super(const AuthState()) {
    initialize();
  }

  final AuthRepository _repo;
  final ApiClient _apiClient;

  Future<void> initialize() async {
    final cached = await _repo.restoreCachedSession();
    if (cached == null) {
      state = state.copyWith(isInitialized: true, clearUser: true);
      return;
    }

    // Offline-first session restoration: allow immediate entry with cached session.
    state = state.copyWith(
      user: cached,
      isInitialized: true,
      isOfflineSession: true,
    );

    final reachable = await _apiClient.isServerReachable();
    if (reachable) {
      try {
        final fresh = await _repo.fetchCurrentUser();
        if (fresh != null) {
          state = state.copyWith(user: fresh, isOfflineSession: false);
        }
      } on AppException catch (e) {
        if (e.statusCode == 401) {
          await _repo.logout();
          state = state.copyWith(clearUser: true, isOfflineSession: false);
        }
      }
    }
  }

  Future<bool> login(String identifier, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _repo.login(identifier: identifier, password: password);
      state = state.copyWith(
        user: user,
        isLoading: false,
        isOfflineSession: false,
        isInitialized: true,
      );
      return true;
    } on AppException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    }
  }

  Future<bool> register({
    required String fullName,
    String? email,
    String? phone,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final user = await _repo.register(
        fullName: fullName,
        email: email,
        phone: phone,
        password: password,
      );
      state = state.copyWith(
        user: user,
        isLoading: false,
        isOfflineSession: false,
        isInitialized: true,
      );
      return true;
    } on AppException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    }
  }

  Future<void> logout() async {
    await _repo.logout();
    state = state.copyWith(clearUser: true, isOfflineSession: false, clearError: true);
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController(
    ref.watch(authRepositoryProvider),
    ref.watch(apiClientProvider),
  );
});
