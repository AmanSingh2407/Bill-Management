import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../data/business_repository.dart';
import '../domain/business_models.dart';

class BusinessController extends StateNotifier<BusinessState> {
  BusinessController(this._repo, this._storage) : super(const BusinessState());

  final BusinessRepository _repo;
  final SecureStorageService _storage;

  Future<void> loadBusinesses({String? userId}) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final list = await _repo.listBusinesses(currentUserId: userId);
      final savedId = await _storage.getActiveBusinessId();
      BusinessSummary? active;
      if (list.isNotEmpty) {
        active = list.firstWhere(
          (b) => b.id == savedId,
          orElse: () => list.first,
        );
        await _storage.saveActiveBusinessId(active.id);
      }
      state = state.copyWith(
        businesses: list,
        activeBusiness: active,
        clearActive: active == null,
        isLoading: false,
      );
    } on AppException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
    }
  }

  Future<bool> createBusiness({
    required String name,
    required String category,
    required bool isGstEnabled,
    String? gstin,
    String? stateCode,
    String invoicePrefix = 'INV',
    String? addressLine1,
    String? city,
    String? bankName,
    String? bankAccountNumber,
    String? bankIfsc,
    String? upiId,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final created = await _repo.createBusiness(
        name: name,
        category: category,
        isGstEnabled: isGstEnabled,
        gstin: gstin,
        stateCode: stateCode,
        invoicePrefix: invoicePrefix,
        addressLine1: addressLine1,
        city: city,
        bankName: bankName,
        bankAccountNumber: bankAccountNumber,
        bankIfsc: bankIfsc,
        upiId: upiId,
      );
      final updatedList = [...state.businesses, created];
      state = state.copyWith(
        businesses: updatedList,
        activeBusiness: created,
        isLoading: false,
      );
      return true;
    } on AppException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
      return false;
    }
  }

  Future<void> switchBusiness(String businessId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final active = await _repo.switchBusiness(businessId);
      state = state.copyWith(activeBusiness: active, isLoading: false);
    } on AppException catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.message);
    }
  }
}

final businessControllerProvider =
    StateNotifierProvider<BusinessController, BusinessState>((ref) {
  return BusinessController(
    ref.watch(businessRepositoryProvider),
    ref.watch(secureStorageProvider),
  );
});
