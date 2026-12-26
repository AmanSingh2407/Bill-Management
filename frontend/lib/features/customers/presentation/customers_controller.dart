import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../business/presentation/business_controller.dart';
import '../data/customer_repository.dart';
import '../domain/customer_models.dart';

class CustomersState {
  const CustomersState({
    this.customers = const [],
    this.isLoading = false,
    this.search = '',
    this.customerType = 'ALL',
    this.showInactive = false,
    this.sortBy = 'name',
    this.errorMessage,
  });

  final List<CustomerModel> customers;
  final bool isLoading;
  final String search;
  final String customerType;
  final bool showInactive;
  final String sortBy;
  final String? errorMessage;

  CustomersState copyWith({
    List<CustomerModel>? customers,
    bool? isLoading,
    String? search,
    String? customerType,
    bool? showInactive,
    String? sortBy,
    String? errorMessage,
    bool clearError = false,
  }) {
    return CustomersState(
      customers: customers ?? this.customers,
      isLoading: isLoading ?? this.isLoading,
      search: search ?? this.search,
      customerType: customerType ?? this.customerType,
      showInactive: showInactive ?? this.showInactive,
      sortBy: sortBy ?? this.sortBy,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class CustomersController extends StateNotifier<CustomersState> {
  CustomersController(this._repo, this._ref) : super(const CustomersState());

  final CustomerRepository _repo;
  final Ref _ref;

  Future<void> load({bool syncRemote = true}) async {
    final bizId = _ref.read(businessControllerProvider).activeBusiness?.id;
    if (bizId == null) return;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      if (syncRemote) {
        await _repo.refreshFromRemote(bizId);
      }
      final list = await _repo.listLocalCustomers(
        bizId,
        search: state.search,
        customerType: state.customerType,
        isActive: state.showInactive ? null : true,
        sortBy: state.sortBy,
      );
      state = state.copyWith(customers: list, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> setFilters({
    String? search,
    String? customerType,
    bool? showInactive,
    String? sortBy,
  }) async {
    state = state.copyWith(
      search: search ?? state.search,
      customerType: customerType ?? state.customerType,
      showInactive: showInactive ?? state.showInactive,
      sortBy: sortBy ?? state.sortBy,
    );
    await load(syncRemote: false);
  }
}

final customersControllerProvider =
    StateNotifierProvider<CustomersController, CustomersState>((ref) {
  return CustomersController(ref.watch(customerRepositoryProvider), ref);
});
