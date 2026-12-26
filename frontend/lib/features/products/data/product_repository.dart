import 'dart:async';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../synchronization/data/sync_repository.dart';
import '../domain/product_models.dart';

class ProductRepository {
  ProductRepository(this._db, this._dio, this._apiClient, this._syncRepo);

  final AppDatabase _db;
  final Dio _dio;
  final ApiClient _apiClient;
  final SyncRepository _syncRepo;

  Future<List<CategoryModel>> listCategories(String businessId, {String search = ''}) async {
    if (await _apiClient.isServerReachable()) {
      try {
        final resp = await _dio.get(
          '/categories',
          options: Options(headers: {'X-Business-Id': businessId}),
        );
        for (final raw in resp.data['data'] as List<dynamic>) {
          final c = CategoryModel.fromJson(raw as Map<String, dynamic>);
          final existing = await (_db.select(_db.localCategories)
                ..where((t) => t.id.equals(c.id)))
              .getSingleOrNull();
          if (existing != null && existing.syncStatus != 'SYNCED') continue;
          await _db.into(_db.localCategories).insertOnConflictUpdate(
                LocalCategoriesCompanion.insert(
                  id: c.id,
                  businessId: businessId,
                  name: c.name,
                  description: Value(c.description),
                  isActive: Value(c.isActive),
                  version: Value(c.version),
                  syncStatus: const Value('SYNCED'),
                ),
              );
        }
      } catch (_) {}
    }

    final rows = await (_db.select(_db.localCategories)
          ..where((t) => t.businessId.equals(businessId) & t.isActive.equals(true))
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .get();

    final products = await (_db.select(_db.localProducts)
          ..where((t) => t.businessId.equals(businessId) & t.isActive.equals(true)))
        .get();
    final counts = <String, int>{};
    for (final p in products) {
      if (p.categoryId != null) {
        counts[p.categoryId!] = (counts[p.categoryId!] ?? 0) + 1;
      }
    }

    final term = search.trim().toLowerCase();
    return rows
        .where((r) => term.isEmpty || r.name.toLowerCase().contains(term))
        .map((r) => CategoryModel(
              id: r.id,
              businessId: r.businessId,
              name: r.name,
              description: r.description,
              isActive: r.isActive,
              version: r.version,
              productCount: counts[r.id] ?? 0,
              syncStatus: r.syncStatus,
            ))
        .toList();
  }

  Future<CategoryModel> saveCategory({
    required String businessId,
    String? existingId,
    int? baseVersion,
    required String name,
    String? description,
  }) async {
    final isCreate = existingId == null;
    final id = existingId ?? const Uuid().v4();

    await _db.into(_db.localCategories).insertOnConflictUpdate(
          LocalCategoriesCompanion.insert(
            id: id,
            businessId: businessId,
            name: name,
            description: Value(description),
            isActive: const Value(true),
            version: Value(baseVersion ?? 1),
            syncStatus: const Value('PENDING'),
            updatedAt: Value(DateTime.now()),
          ),
        );

    await _syncRepo.enqueueOperation(
      businessId: businessId,
      entityType: 'category',
      entityId: id,
      action: isCreate ? 'CREATE' : 'UPDATE',
      baseVersion: isCreate ? null : baseVersion,
      payload: {'name': name, if (description != null) 'description': description},
    );
    unawaited(_syncRepo.syncNow(businessId));
    return CategoryModel(id: id, businessId: businessId, name: name, description: description);
  }

  Future<void> deactivateCategory(String businessId, String categoryId) async {
    await (_db.update(_db.localCategories)
          ..where((t) => t.id.equals(categoryId) & t.businessId.equals(businessId)))
        .write(LocalCategoriesCompanion(
      isActive: const Value(false),
      deletedAt: Value(DateTime.now()),
      syncStatus: const Value('PENDING'),
    ));
    await _syncRepo.enqueueOperation(
      businessId: businessId,
      entityType: 'category',
      entityId: categoryId,
      action: 'DELETE',
      payload: {'id': categoryId},
    );
    unawaited(_syncRepo.syncNow(businessId));
  }

  Future<List<UnitModel>> listUnits(String businessId) async {
    if (await _apiClient.isServerReachable()) {
      try {
        final resp = await _dio.get(
          '/units',
          options: Options(headers: {'X-Business-Id': businessId}),
        );
        for (final raw in resp.data['data'] as List<dynamic>) {
          final u = UnitModel.fromJson(raw as Map<String, dynamic>);
          await _db.into(_db.localUnits).insertOnConflictUpdate(
                LocalUnitsCompanion.insert(
                  id: u.id,
                  businessId: Value(u.businessId),
                  code: u.code,
                  name: u.name,
                  isSystem: Value(u.isSystem),
                  isActive: Value(u.isActive),
                  version: Value(u.version),
                  syncStatus: const Value('SYNCED'),
                ),
              );
        }
      } catch (_) {}
    }

    final rows = await (_db.select(_db.localUnits)
          ..where((t) =>
              (t.businessId.isNull() | t.businessId.equals(businessId)) &
              t.isActive.equals(true))
          ..orderBy([(t) => OrderingTerm.desc(t.isSystem), (t) => OrderingTerm.asc(t.code)]))
        .get();

    return rows
        .map((r) => UnitModel(
              id: r.id,
              businessId: r.businessId,
              code: r.code,
              name: r.name,
              isSystem: r.isSystem,
              isActive: r.isActive,
              version: r.version,
            ))
        .toList();
  }

  Future<UnitModel> createCustomUnit(String businessId, String code, String name) async {
    final normalizedCode = code.trim().toUpperCase();
    final id = const Uuid().v4();
    await _db.into(_db.localUnits).insertOnConflictUpdate(
          LocalUnitsCompanion.insert(
            id: id,
            businessId: Value(businessId),
            code: normalizedCode,
            name: name.trim(),
            isSystem: const Value(false),
            isActive: const Value(true),
            syncStatus: const Value('PENDING'),
          ),
        );
    await _syncRepo.enqueueOperation(
      businessId: businessId,
      entityType: 'unit',
      entityId: id,
      action: 'CREATE',
      payload: {'code': normalizedCode, 'name': name.trim()},
    );
    unawaited(_syncRepo.syncNow(businessId));
    return UnitModel(id: id, businessId: businessId, code: normalizedCode, name: name.trim());
  }

  Future<void> deactivateUnit(String businessId, String unitId) async {
    await (_db.update(_db.localUnits)
          ..where((t) =>
              t.id.equals(unitId) &
              t.businessId.equals(businessId) &
              t.isSystem.equals(false)))
        .write(const LocalUnitsCompanion(isActive: Value(false), syncStatus: Value('PENDING')));
    await _syncRepo.enqueueOperation(
      businessId: businessId,
      entityType: 'unit',
      entityId: unitId,
      action: 'DELETE',
      payload: {'id': unitId},
    );
    unawaited(_syncRepo.syncNow(businessId));
  }

  Future<void> refreshProductsFromRemote(String businessId) async {
    if (!await _apiClient.isServerReachable()) return;
    try {
      final resp = await _dio.get(
        '/products',
        queryParameters: {'limit': 100, 'isActive': 'all'},
        options: Options(headers: {'X-Business-Id': businessId}),
      );
      final items = resp.data['data']['items'] as List<dynamic>;
      for (final raw in items) {
        final m = ProductModel.fromJson(raw as Map<String, dynamic>);
        await _cacheRemoteProduct(businessId, m);
      }
    } catch (_) {}
  }

  Future<void> _cacheRemoteProduct(String businessId, ProductModel m) async {
    final existing = await (_db.select(_db.localProducts)
          ..where((t) => t.id.equals(m.id)))
        .getSingleOrNull();
    if (existing != null && existing.syncStatus != 'SYNCED') return;

    await _db.into(_db.localProducts).insertOnConflictUpdate(
          LocalProductsCompanion.insert(
            id: m.id,
            businessId: businessId,
            categoryId: Value(m.categoryId),
            unitId: Value(m.unitId),
            itemType: Value(m.itemType),
            name: m.name,
            description: Value(m.description),
            sku: Value(m.sku),
            hsnSac: Value(m.hsnSac),
            imageUrl: Value(m.imageUrl),
            purchasePricePaise: Value(m.purchasePricePaise),
            sellingPricePaise: Value(m.sellingPricePaise),
            mrpPaise: Value(m.mrpPaise),
            discountBps: Value(m.discountBps),
            gstRateBps: Value(m.gstRateBps),
            isTaxInclusive: Value(m.isTaxInclusive),
            trackInventory: Value(m.trackInventory),
            stockQty: Value(m.stockQty),
            minStockAlert: Value(m.minStockAlert),
            isActive: Value(m.isActive),
            version: Value(m.version),
            syncStatus: const Value('SYNCED'),
          ),
        );

    await (_db.delete(_db.localProductBarcodes)
          ..where((t) => t.businessId.equals(businessId) & t.productId.equals(m.id)))
        .go();
    for (final b in m.barcodes) {
      await _db.into(_db.localProductBarcodes).insertOnConflictUpdate(
            LocalProductBarcodesCompanion.insert(
              id: b.id,
              businessId: businessId,
              productId: m.id,
              barcode: b.barcode,
              barcodeType: Value(b.barcodeType),
              isPrimary: Value(b.isPrimary),
              syncStatus: const Value('SYNCED'),
            ),
          );
    }
  }

  Future<List<ProductModel>> listLocalProducts(
    String businessId, {
    String search = '',
    String? categoryId,
    int? gstRateBps,
    bool? isActive = true,
    String sortBy = 'name',
  }) async {
    final rows = await (_db.select(_db.localProducts)
          ..where((t) {
            Expression<bool> cond = t.businessId.equals(businessId);
            if (isActive != null) cond = cond & t.isActive.equals(isActive);
            if (categoryId != null) cond = cond & t.categoryId.equals(categoryId);
            if (gstRateBps != null) cond = cond & t.gstRateBps.equals(gstRateBps);
            return cond;
          }))
        .get();

    final cats = await (_db.select(_db.localCategories)
          ..where((t) => t.businessId.equals(businessId)))
        .get();
    final catMap = {for (final c in cats) c.id: c.name};

    final units = await (_db.select(_db.localUnits)).get();
    final unitMap = {for (final u in units) u.id: u.code};

    final bRows = await (_db.select(_db.localProductBarcodes)
          ..where((t) => t.businessId.equals(businessId)))
        .get();
    final barcodeMap = <String, List<ProductBarcodeModel>>{};
    for (final b in bRows) {
      barcodeMap.putIfAbsent(b.productId, () => []).add(
            ProductBarcodeModel(
              id: b.id,
              productId: b.productId,
              barcode: b.barcode,
              barcodeType: b.barcodeType,
              isPrimary: b.isPrimary,
            ),
          );
    }

    final term = search.trim().toLowerCase();
    final models = rows
        .map((r) => ProductModel(
              id: r.id,
              businessId: r.businessId,
              name: r.name,
              description: r.description,
              itemType: r.itemType,
              categoryId: r.categoryId,
              categoryName: r.categoryId != null ? catMap[r.categoryId!] : null,
              unitId: r.unitId,
              unitCode: r.unitId != null ? unitMap[r.unitId!] : null,
              sku: r.sku,
              hsnSac: r.hsnSac,
              imageUrl: r.imageUrl,
              purchasePricePaise: r.purchasePricePaise,
              sellingPricePaise: r.sellingPricePaise,
              mrpPaise: r.mrpPaise,
              discountBps: r.discountBps,
              gstRateBps: r.gstRateBps,
              isTaxInclusive: r.isTaxInclusive,
              trackInventory: r.trackInventory,
              stockQty: r.stockQty,
              minStockAlert: r.minStockAlert,
              barcodes: barcodeMap[r.id] ?? const [],
              isActive: r.isActive,
              version: r.version,
              syncStatus: r.syncStatus,
              createdAt: r.createdAt,
              updatedAt: r.updatedAt,
            ))
        .where((p) {
          if (term.isEmpty) return true;
          return p.name.toLowerCase().contains(term) ||
              (p.sku?.toLowerCase().contains(term) ?? false) ||
              (p.hsnSac?.toLowerCase().contains(term) ?? false) ||
              p.barcodes.any((b) => b.barcode.toLowerCase().contains(term));
        })
        .toList();

    models.sort((a, b) {
      switch (sortBy) {
        case 'price_asc':
          return a.sellingPricePaise.compareTo(b.sellingPricePaise);
        case 'price_desc':
          return b.sellingPricePaise.compareTo(a.sellingPricePaise);
        case 'stock_asc':
          return a.stockQty.compareTo(b.stockQty);
        default:
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      }
    });

    return models;
  }

  Future<ProductModel?> getLocalProductById(String businessId, String productId) async {
    final all = await listLocalProducts(businessId, isActive: null);
    return all.where((p) => p.id == productId).firstOrNull;
  }

  /// Barcode Lookup Priority:
  /// 1. Local SQLite (business-isolated)
  /// 2. Backend API if reachable (cached locally on hit)
  /// 3. null (not found -> offer Create New Product)
  Future<ProductModel?> lookupByBarcode(String businessId, String barcode) async {
    final code = barcode.trim();
    if (code.isEmpty) return null;

    final localMatch = await (_db.select(_db.localProductBarcodes)
          ..where((t) => t.businessId.equals(businessId) & t.barcode.equals(code)))
        .getSingleOrNull();
    if (localMatch != null) {
      final prod = await getLocalProductById(businessId, localMatch.productId);
      if (prod != null && prod.isActive) return prod;
    }

    if (await _apiClient.isServerReachable()) {
      try {
        final resp = await _dio.get(
          '/products/barcode/${Uri.encodeComponent(code)}',
          options: Options(headers: {'X-Business-Id': businessId}),
        );
        final remote = ProductModel.fromJson(resp.data['data'] as Map<String, dynamic>);
        await _cacheRemoteProduct(businessId, remote);
        return remote;
      } on DioException catch (e) {
        if (e.response?.statusCode == 404) return null;
      }
    }
    return null;
  }

  Future<ProductModel> saveProduct({
    required String businessId,
    String? existingId,
    int? baseVersion,
    required String name,
    String? description,
    String itemType = 'PRODUCT',
    String? categoryId,
    String? unitId,
    String? sku,
    String? hsnSac,
    int purchasePricePaise = 0,
    required int sellingPricePaise,
    int? mrpPaise,
    int discountBps = 0,
    int gstRateBps = 0,
    bool isTaxInclusive = false,
    bool trackInventory = true,
    double stockQty = 0,
    double minStockAlert = 0,
    List<ProductBarcodeModel> barcodes = const [],
  }) async {
    final isCreate = existingId == null;
    final id = existingId ?? const Uuid().v4();

    // Prevent duplicate SKU in business
    if (sku != null && sku.trim().isNotEmpty) {
      final dupSku = await (_db.select(_db.localProducts)
            ..where((t) =>
                t.businessId.equals(businessId) &
                t.sku.equals(sku.trim()) &
                t.isActive.equals(true) &
                t.id.equals(id).not()))
          .getSingleOrNull();
      if (dupSku != null) {
        throw AppException('SKU "${sku.trim()}" is already used by "${dupSku.name}"',
            code: 'DUPLICATE_SKU');
      }
    }

    // Prevent duplicate barcodes across products in same business
    for (final b in barcodes) {
      final dupBar = await (_db.select(_db.localProductBarcodes)
            ..where((t) =>
                t.businessId.equals(businessId) &
                t.barcode.equals(b.barcode.trim()) &
                t.productId.equals(id).not()))
          .getSingleOrNull();
      if (dupBar != null) {
        throw AppException('Barcode "${b.barcode}" is already assigned to another product',
            code: 'DUPLICATE_BARCODE');
      }
    }

    await _db.into(_db.localProducts).insertOnConflictUpdate(
          LocalProductsCompanion.insert(
            id: id,
            businessId: businessId,
            categoryId: Value(categoryId),
            unitId: Value(unitId),
            itemType: Value(itemType),
            name: name,
            description: Value(description),
            sku: Value(sku?.trim()),
            hsnSac: Value(hsnSac?.trim()),
            purchasePricePaise: Value(purchasePricePaise),
            sellingPricePaise: Value(sellingPricePaise),
            mrpPaise: Value(mrpPaise),
            discountBps: Value(discountBps),
            gstRateBps: Value(gstRateBps),
            isTaxInclusive: Value(isTaxInclusive),
            trackInventory: Value(itemType == 'SERVICE' ? false : trackInventory),
            stockQty: Value(itemType == 'SERVICE' ? 0 : stockQty),
            minStockAlert: Value(itemType == 'SERVICE' ? 0 : minStockAlert),
            isActive: const Value(true),
            version: Value(baseVersion ?? 1),
            syncStatus: const Value('PENDING'),
            updatedAt: Value(DateTime.now()),
          ),
        );

    await (_db.delete(_db.localProductBarcodes)
          ..where((t) => t.businessId.equals(businessId) & t.productId.equals(id)))
        .go();
    for (var i = 0; i < barcodes.length; i++) {
      final b = barcodes[i];
      await _db.into(_db.localProductBarcodes).insertOnConflictUpdate(
            LocalProductBarcodesCompanion.insert(
              id: b.id,
              businessId: businessId,
              productId: id,
              barcode: b.barcode.trim(),
              barcodeType: Value(b.barcodeType),
              isPrimary: Value(b.isPrimary || i == 0),
              syncStatus: const Value('PENDING'),
            ),
          );
    }

    final payload = <String, dynamic>{
      'id': id,
      'name': name,
      if (description != null) 'description': description,
      'itemType': itemType,
      if (categoryId != null) 'categoryId': categoryId,
      if (unitId != null) 'unitId': unitId,
      if (sku != null && sku.trim().isNotEmpty) 'sku': sku.trim(),
      if (hsnSac != null && hsnSac.trim().isNotEmpty) 'hsnSac': hsnSac.trim(),
      'purchasePricePaise': purchasePricePaise,
      'sellingPricePaise': sellingPricePaise,
      if (mrpPaise != null) 'mrpPaise': mrpPaise,
      'discountBps': discountBps,
      'gstRateBps': gstRateBps,
      'isTaxInclusive': isTaxInclusive,
      'trackInventory': itemType == 'SERVICE' ? false : trackInventory,
      'stockQty': itemType == 'SERVICE' ? 0 : stockQty,
      'minStockAlert': itemType == 'SERVICE' ? 0 : minStockAlert,
      'barcodes': barcodes.map((b) => b.toJson()).toList(),
    };

    await _syncRepo.enqueueOperation(
      businessId: businessId,
      entityType: 'product',
      entityId: id,
      action: isCreate ? 'CREATE' : 'UPDATE',
      baseVersion: isCreate ? null : baseVersion,
      payload: payload,
    );
    unawaited(_syncRepo.syncNow(businessId));
    return (await getLocalProductById(businessId, id))!;
  }

  Future<void> deactivateProduct(String businessId, String productId) async {
    await (_db.update(_db.localProducts)
          ..where((t) => t.id.equals(productId) & t.businessId.equals(businessId)))
        .write(LocalProductsCompanion(
      isActive: const Value(false),
      deletedAt: Value(DateTime.now()),
      syncStatus: const Value('PENDING'),
    ));
    await _syncRepo.enqueueOperation(
      businessId: businessId,
      entityType: 'product',
      entityId: productId,
      action: 'DELETE',
      payload: {'id': productId},
    );
    unawaited(_syncRepo.syncNow(businessId));
  }

  Future<void> restoreProduct(String businessId, String productId) async {
    if (await _apiClient.isServerReachable()) {
      await _dio.post(
        '/products/$productId/restore',
        options: Options(headers: {'X-Business-Id': businessId}),
      );
    }
    await (_db.update(_db.localProducts)
          ..where((t) => t.id.equals(productId) & t.businessId.equals(businessId)))
        .write(const LocalProductsCompanion(
      isActive: Value(true),
      deletedAt: Value(null),
      syncStatus: Value('SYNCED'),
    ));
  }

  Future<Map<String, dynamic>> bulkImportCsv(String businessId, String csvText) async {
    try {
      final resp = await _dio.post(
        '/products/bulk-import',
        options: Options(headers: {'X-Business-Id': businessId}),
        data: {'csv': csvText},
      );
      await refreshProductsFromRemote(businessId);
      return resp.data['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _apiClient.mapDioError(e);
    }
  }

  Future<String> exportCsv(String businessId) async {
    if (await _apiClient.isServerReachable()) {
      final resp = await _dio.get<String>(
        '/products/export',
        options: Options(
          headers: {'X-Business-Id': businessId},
          responseType: ResponseType.plain,
        ),
      );
      return resp.data ?? '';
    }
    final local = await listLocalProducts(businessId, isActive: null);
    final buf = StringBuffer('name,item_type,sku,barcode,selling_price_inr,gst_rate_percent,stock\n');
    for (final p in local) {
      buf.writeln(
          '"${p.name}",${p.itemType},"${p.sku ?? ''}","${p.primaryBarcode ?? ''}",${(p.sellingPricePaise / 100).toStringAsFixed(2)},${(p.gstRateBps / 100).toStringAsFixed(2)},${p.stockQty}');
    }
    return buf.toString();
  }
}

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(dioProvider),
    ref.watch(apiClientProvider),
    ref.watch(syncRepositoryProvider),
  );
});
