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
    this.typeFilter = 'ALL',
    this.sortBy = 'UPDATED_DESC',
    this.fromDate,
    this.toDate,
    this.isLoading = false,
    this.errorMessage,
  });

  final List<InvoiceDraftModel> invoices;
  final List<InvoicePaymentRecord> payments;
  final String search;
  final String statusFilter;
  final String typeFilter;
  final String sortBy;
  final DateTime? fromDate;
  final DateTime? toDate;
  final bool isLoading;
  final String? errorMessage;

  InvoicesState copyWith({
    List<InvoiceDraftModel>? invoices,
    List<InvoicePaymentRecord>? payments,
    String? search,
    String? statusFilter,
    String? typeFilter,
    String? sortBy,
    DateTime? fromDate,
    DateTime? toDate,
    bool clearDates = false,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return InvoicesState(
      invoices: invoices ?? this.invoices,
      payments: payments ?? this.payments,
      search: search ?? this.search,
      statusFilter: statusFilter ?? this.statusFilter,
      typeFilter: typeFilter ?? this.typeFilter,
      sortBy: sortBy ?? this.sortBy,
      fromDate: clearDates ? null : (fromDate ?? this.fromDate),
      toDate: clearDates ? null : (toDate ?? this.toDate),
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
      invoiceType: state.typeFilter,
      sortBy: state.sortBy,
      fromDate: state.fromDate,
      toDate: state.toDate,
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
        invoiceType: state.typeFilter,
        sortBy: state.sortBy,
        fromDate: state.fromDate,
        toDate: state.toDate,
      );
      final refreshedPays = await _repo.listPayments(bizId);
      state = state.copyWith(invoices: refreshed, payments: refreshedPays);
    }
  }

  Future<void> setFilter({
    String? search,
    String? status,
    String? typeFilter,
    String? sortBy,
    DateTime? fromDate,
    DateTime? toDate,
    bool clearDates = false,
  }) async {
    state = state.copyWith(
      search: search ?? state.search,
      statusFilter: status ?? state.statusFilter,
      typeFilter: typeFilter ?? state.typeFilter,
      sortBy: sortBy ?? state.sortBy,
      fromDate: fromDate,
      toDate: toDate,
      clearDates: clearDates,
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
