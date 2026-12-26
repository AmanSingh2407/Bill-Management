import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../business/presentation/business_controller.dart';
import '../../synchronization/data/sync_repository.dart';
import '../data/invoice_repository.dart';
import '../domain/invoice_models.dart';

class InvoicesState {
  const InvoicesState({
    this.invoices = const [],
    this.payments = const [],
    this.search = '',
    this.statusFilter = 'ALL',
    this.isLoading = false,
    this.errorMessage,
  });

  final List<InvoiceDraftModel> invoices;
  final List<InvoicePaymentRecord> payments;
  final String search;
  final String statusFilter;
  final bool isLoading;
  final String? errorMessage;

  InvoicesState copyWith({
    List<InvoiceDraftModel>? invoices,
    List<InvoicePaymentRecord>? payments,
    String? search,
    String? statusFilter,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return InvoicesState(
      invoices: invoices ?? this.invoices,
      payments: payments ?? this.payments,
      search: search ?? this.search,
      statusFilter: statusFilter ?? this.statusFilter,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class InvoicesController extends StateNotifier<InvoicesState> {
  InvoicesController(this._repo, this._syncRepo, this._ref) : super(const InvoicesState());

  final InvoiceRepository _repo;
  final SyncRepository _syncRepo;
  final Ref _ref;

  String? get _activeBizId => _ref.read(businessControllerProvider).activeBusiness?.id;

  Future<void> load({bool syncRemote = true}) async {
    final bizId = _activeBizId;
    if (bizId == null) return;
    state = state.copyWith(isLoading: true, clearError: true);

    final localInvoices = await _repo.listLocalInvoices(
      bizId,
      search: state.search,
      status: state.statusFilter,
    );
    final localPayments = await _repo.listPayments(bizId);
    state = state.copyWith(
      invoices: localInvoices,
      payments: localPayments,
      isLoading: false,
    );

    if (syncRemote) {
      await _syncRepo.syncNow(bizId);
      final refreshed = await _repo.listLocalInvoices(
        bizId,
        search: state.search,
        status: state.statusFilter,
      );
      final refreshedPays = await _repo.listPayments(bizId);
      state = state.copyWith(invoices: refreshed, payments: refreshedPays);
    }
  }

  Future<void> setFilter({String? search, String? status}) async {
    state = state.copyWith(
      search: search ?? state.search,
      statusFilter: status ?? state.statusFilter,
    );
    await load(syncRemote: false);
  }
}

final invoicesControllerProvider =
    StateNotifierProvider<InvoicesController, InvoicesState>((ref) {
  ref.watch(businessControllerProvider.select((b) => b.activeBusiness?.id));
  return InvoicesController(
    ref.watch(invoiceRepositoryProvider),
    ref.watch(syncRepositoryProvider),
    ref,
  );
});
