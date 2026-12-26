import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../business/presentation/business_controller.dart';
import '../data/product_repository.dart';
import '../domain/product_models.dart';

class ProductsState {
  const ProductsState({
    this.products = const [],
    this.categories = const [],
    this.units = const [],
    this.isLoading = false,
    this.search = '',
    this.selectedCategoryId,
    this.selectedGstBps,
    this.showInactive = false,
    this.sortBy = 'name',
    this.isGridView = false,
    this.errorMessage,
  });

  final List<ProductModel> products;
  final List<CategoryModel> categories;
  final List<UnitModel> units;
  final bool isLoading;
  final String search;
  final String? selectedCategoryId;
  final int? selectedGstBps;
  final bool showInactive;
  final String sortBy;
  final bool isGridView;
  final String? errorMessage;

  ProductsState copyWith({
    List<ProductModel>? products,
    List<CategoryModel>? categories,
    List<UnitModel>? units,
    bool? isLoading,
    String? search,
    String? selectedCategoryId,
    bool clearCategory = false,
    int? selectedGstBps,
    bool clearGst = false,
    bool? showInactive,
    String? sortBy,
    bool? isGridView,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProductsState(
      products: products ?? this.products,
      categories: categories ?? this.categories,
      units: units ?? this.units,
      isLoading: isLoading ?? this.isLoading,
      search: search ?? this.search,
      selectedCategoryId: clearCategory ? null : (selectedCategoryId ?? this.selectedCategoryId),
      selectedGstBps: clearGst ? null : (selectedGstBps ?? this.selectedGstBps),
      showInactive: showInactive ?? this.showInactive,
      sortBy: sortBy ?? this.sortBy,
      isGridView: isGridView ?? this.isGridView,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class ProductsController extends StateNotifier<ProductsState> {
  ProductsController(this._repo, this._ref) : super(const ProductsState());

  final ProductRepository _repo;
  final Ref _ref;

  Future<void> load({bool syncRemote = true}) async {
    final bizId = _ref.read(businessControllerProvider).activeBusiness?.id;
    if (bizId == null) return;
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      if (syncRemote) {
        await _repo.refreshProductsFromRemote(bizId);
      }
      final results = await Future.wait([
        _repo.listLocalProducts(
          bizId,
          search: state.search,
          categoryId: state.selectedCategoryId,
          gstRateBps: state.selectedGstBps,
          isActive: state.showInactive ? null : true,
          sortBy: state.sortBy,
        ),
        _repo.listCategories(bizId),
        _repo.listUnits(bizId),
      ]);
      state = state.copyWith(
        products: results[0] as List<ProductModel>,
        categories: results[1] as List<CategoryModel>,
        units: results[2] as List<UnitModel>,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> setFilters({
    String? search,
    String? categoryId,
    bool clearCategory = false,
    int? gstBps,
    bool clearGst = false,
    bool? showInactive,
    String? sortBy,
    bool? isGridView,
  }) async {
    state = state.copyWith(
      search: search ?? state.search,
      selectedCategoryId: categoryId,
      clearCategory: clearCategory,
      selectedGstBps: gstBps,
      clearGst: clearGst,
      showInactive: showInactive ?? state.showInactive,
      sortBy: sortBy ?? state.sortBy,
      isGridView: isGridView ?? state.isGridView,
    );
    await load(syncRemote: false);
  }
}

final productsControllerProvider =
    StateNotifierProvider<ProductsController, ProductsState>((ref) {
  return ProductsController(ref.watch(productRepositoryProvider), ref);
});
