import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/network/api_client.dart';

class SyncSummary {
  const SyncSummary({
    required this.pushedCount,
    required this.pulledCount,
    required this.conflictCount,
    required this.failedCount,
    required this.serverReachable,
  });

  final int pushedCount;
  final int pulledCount;
  final int conflictCount;
  final int failedCount;
  final bool serverReachable;
}

class SyncRepository {
  SyncRepository(this._db, this._dio, this._apiClient);

  final AppDatabase _db;
  final Dio _dio;
  final ApiClient _apiClient;

  Future<void> enqueueOperation({
    required String businessId,
    required String entityType,
    required String entityId,
    required String action,
    required Map<String, dynamic> payload,
    int? baseVersion,
  }) async {
    await _db.into(_db.syncOutbox).insert(
          SyncOutboxCompanion.insert(
            operationId: const Uuid().v4(),
            businessId: businessId,
            entityType: entityType,
            entityId: entityId,
            action: action,
            baseVersion: Value(baseVersion),
            payloadJson: jsonEncode(payload),
            status: const Value('PENDING'),
          ),
        );
  }

  Future<List<SyncOutboxData>> getPendingAndConflictItems(String businessId) {
    return (_db.select(_db.syncOutbox)
          ..where((t) => t.businessId.equals(businessId))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
  }

  Future<SyncMetaData?> getMeta(String businessId) {
    return (_db.select(_db.syncMeta)
          ..where((t) => t.businessId.equals(businessId)))
        .getSingleOrNull();
  }

  Future<SyncSummary> syncNow(String businessId) async {
    final reachable = await _apiClient.isServerReachable();
    if (!reachable) {
      return const SyncSummary(
        pushedCount: 0,
        pulledCount: 0,
        conflictCount: 0,
        failedCount: 0,
        serverReachable: false,
      );
    }

    final now = DateTime.now().toUtc();
    final pendingRows = await (_db.select(_db.syncOutbox)
          ..where((t) =>
              t.businessId.equals(businessId) &
              (t.status.equals('PENDING') | t.status.equals('RETRY_SCHEDULED')))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();

    final eligible = pendingRows
        .where((r) => r.nextRetryAt == null || !r.nextRetryAt!.isAfter(now))
        .toList();

    var pushedCount = 0;
    var conflictCount = 0;
    var failedCount = 0;

    if (eligible.isNotEmpty) {
      try {
        final resp = await _dio.post(
          '/sync/push',
          options: Options(headers: {'X-Business-Id': businessId}),
          data: {
            'operations': eligible
                .map((op) => {
                      'operationId': op.operationId,
                      'entityType': op.entityType,
                      'action': op.action,
                      'entityId': op.entityId,
                      if (op.baseVersion != null) 'baseVersion': op.baseVersion,
                      'payload': jsonDecode(op.payloadJson),
                    })
                .toList(),
          },
        );

        final results = (resp.data['data']['results'] as List<dynamic>);
        for (var i = 0; i < results.length; i++) {
          final res = results[i] as Map<String, dynamic>;
          final opId = res['operationId'] as String;
          final status = res['status'] as String;
          final op = eligible.firstWhere((e) => e.operationId == opId);

          if (status == 'APPLIED' || status == 'DUPLICATE_IGNORED') {
            pushedCount++;
            await (_db.delete(_db.syncOutbox)
                  ..where((t) => t.operationId.equals(opId)))
                .go();
            await _markLocalEntitySynced(op.entityType, op.entityId, res['entity']);
          } else if (status == 'CONFLICT') {
            conflictCount++;
            await (_db.update(_db.syncOutbox)
                  ..where((t) => t.operationId.equals(opId)))
                .write(
              SyncOutboxCompanion(
                status: const Value('CONFLICT'),
                lastError: Value(res['message'] as String?),
                conflictServerJson: Value(jsonEncode(res['conflict'])),
              ),
            );
            await _markLocalEntityConflict(op.entityType, op.entityId);
          } else {
            failedCount++;
            final nextRetryCount = op.retryCount + 1;
            final delaySeconds = _backoffSeconds(nextRetryCount);
            await (_db.update(_db.syncOutbox)
                  ..where((t) => t.operationId.equals(opId)))
                .write(
              SyncOutboxCompanion(
                status: const Value('RETRY_SCHEDULED'),
                retryCount: Value(nextRetryCount),
                nextRetryAt: Value(now.add(Duration(seconds: delaySeconds))),
                lastError: Value(res['message'] as String?),
              ),
            );
          }
        }
      } on DioException catch (e) {
        final mapped = _apiClient.mapDioError(e);
        for (final op in eligible) {
          failedCount++;
          final nextRetryCount = op.retryCount + 1;
          await (_db.update(_db.syncOutbox)
                ..where((t) => t.operationId.equals(op.operationId)))
              .write(
            SyncOutboxCompanion(
              status: const Value('RETRY_SCHEDULED'),
              retryCount: Value(nextRetryCount),
              nextRetryAt: Value(now.add(Duration(seconds: _backoffSeconds(nextRetryCount)))),
              lastError: Value(mapped.message),
            ),
          );
        }
      }
    }

    // Delta pull from server
    var pulledCount = 0;
    try {
      final meta = await getMeta(businessId);
      final sinceIso = meta?.lastPullAt?.toUtc().toIso8601String();
      final pullResp = await _dio.get(
        '/sync/pull',
        queryParameters: {if (sinceIso != null) 'since': sinceIso},
        options: Options(headers: {'X-Business-Id': businessId}),
      );
      final data = pullResp.data['data'] as Map<String, dynamic>;
      pulledCount = await _applyPulledDelta(businessId, data);

      await _db.into(_db.syncMeta).insertOnConflictUpdate(
            SyncMetaCompanion.insert(
              businessId: businessId,
              lastPullAt: Value(DateTime.parse(data['serverTime'] as String)),
              lastPushAt: Value(now),
            ),
          );
    } catch (_) {
      // Preserve existing sync metadata if pull fails.
    }

    return SyncSummary(
      pushedCount: pushedCount,
      pulledCount: pulledCount,
      conflictCount: conflictCount,
      failedCount: failedCount,
      serverReachable: true,
    );
  }

  int _backoffSeconds(int retryCount) {
    const schedule = [30, 120, 600, 1800];
    final idx = (retryCount - 1).clamp(0, schedule.length - 1);
    return schedule[idx];
  }

  Future<void> _markLocalEntitySynced(
      String entityType, String entityId, dynamic serverEntity) async {
    final version = serverEntity is Map<String, dynamic>
        ? (serverEntity['version'] as int?)
        : null;
    if (entityType == 'customer') {
      await (_db.update(_db.localCustomers)..where((t) => t.id.equals(entityId)))
          .write(LocalCustomersCompanion(
        syncStatus: const Value('SYNCED'),
        version: version != null ? Value(version) : const Value.absent(),
      ));
    } else if (entityType == 'product') {
      await (_db.update(_db.localProducts)..where((t) => t.id.equals(entityId)))
          .write(LocalProductsCompanion(
        syncStatus: const Value('SYNCED'),
        version: version != null ? Value(version) : const Value.absent(),
      ));
    } else if (entityType == 'category') {
      await (_db.update(_db.localCategories)..where((t) => t.id.equals(entityId)))
          .write(const LocalCategoriesCompanion(syncStatus: Value('SYNCED')));
    } else if (entityType == 'unit') {
      await (_db.update(_db.localUnits)..where((t) => t.id.equals(entityId)))
          .write(const LocalUnitsCompanion(syncStatus: Value('SYNCED')));
    }
  }

  Future<void> _markLocalEntityConflict(String entityType, String entityId) async {
    if (entityType == 'customer') {
      await (_db.update(_db.localCustomers)..where((t) => t.id.equals(entityId)))
          .write(const LocalCustomersCompanion(syncStatus: Value('CONFLICT')));
    } else if (entityType == 'product') {
      await (_db.update(_db.localProducts)..where((t) => t.id.equals(entityId)))
          .write(const LocalProductsCompanion(syncStatus: Value('CONFLICT')));
    }
  }

  Future<int> _applyPulledDelta(String businessId, Map<String, dynamic> data) async {
    var count = 0;

    for (final raw in (data['categories'] as List<dynamic>? ?? const [])) {
      final r = raw as Map<String, dynamic>;
      final existing = await (_db.select(_db.localCategories)
            ..where((t) => t.id.equals(r['id'] as String)))
          .getSingleOrNull();
      if (existing != null && existing.syncStatus != 'SYNCED') continue;
      await _db.into(_db.localCategories).insertOnConflictUpdate(
            LocalCategoriesCompanion.insert(
              id: r['id'] as String,
              businessId: businessId,
              name: r['name'] as String,
              description: Value(r['description'] as String?),
              parentId: Value(r['parent_id'] as String?),
              isActive: Value((r['is_active'] as int? ?? 1) == 1),
              version: Value(r['version'] as int? ?? 1),
              syncStatus: const Value('SYNCED'),
            ),
          );
      count++;
    }

    for (final raw in (data['units'] as List<dynamic>? ?? const [])) {
      final r = raw as Map<String, dynamic>;
      await _db.into(_db.localUnits).insertOnConflictUpdate(
            LocalUnitsCompanion.insert(
              id: r['id'] as String,
              businessId: Value(r['business_id'] as String?),
              code: r['code'] as String,
              name: r['name'] as String,
              isSystem: Value((r['is_system'] as int? ?? 0) == 1),
              isActive: Value((r['is_active'] as int? ?? 1) == 1),
              version: Value(r['version'] as int? ?? 1),
              syncStatus: const Value('SYNCED'),
            ),
          );
      count++;
    }

    final addrByCust = <String, List<Map<String, dynamic>>>{};
    for (final raw in (data['customerAddresses'] as List<dynamic>? ?? const [])) {
      final a = raw as Map<String, dynamic>;
      addrByCust.putIfAbsent(a['customer_id'] as String, () => []).add(a);
    }

    for (final raw in (data['customers'] as List<dynamic>? ?? const [])) {
      final r = raw as Map<String, dynamic>;
      final cid = r['id'] as String;
      final existing = await (_db.select(_db.localCustomers)
            ..where((t) => t.id.equals(cid)))
          .getSingleOrNull();
      if (existing != null && existing.syncStatus != 'SYNCED') continue;
      final addrs = addrByCust[cid] ?? const [];
      final billing = addrs.where((a) => a['address_type'] == 'BILLING').firstOrNull;
      final shipping = addrs.where((a) => a['address_type'] == 'SHIPPING').firstOrNull;
      await _db.into(_db.localCustomers).insertOnConflictUpdate(
            LocalCustomersCompanion.insert(
              id: cid,
              businessId: businessId,
              name: r['name'] as String,
              customerType: Value((r['customer_type'] as String?) ?? 'INDIVIDUAL'),
              companyName: Value(r['company_name'] as String?),
              phone: Value(r['phone'] as String?),
              email: Value(r['email'] as String?),
              gstin: Value(r['gstin'] as String?),
              pan: Value(r['pan'] as String?),
              openingBalancePaise: Value((r['opening_balance_paise'] as num?)?.toInt() ?? 0),
              currentBalancePaise: Value((r['current_balance_paise'] as num?)?.toInt() ?? 0),
              notes: Value(r['notes'] as String?),
              billingAddressJson: Value(billing != null ? jsonEncode(billing) : existing?.billingAddressJson),
              shippingAddressJson: Value(shipping != null ? jsonEncode(shipping) : existing?.shippingAddressJson),
              city: Value((billing?['city'] as String?) ?? existing?.city),
              stateName: Value((billing?['state_name'] as String?) ?? existing?.stateName),
              stateCode: Value((billing?['state_code'] as String?) ?? existing?.stateCode),
              isActive: Value((r['is_active'] as int? ?? 1) == 1),
              version: Value(r['version'] as int? ?? 1),
              syncStatus: const Value('SYNCED'),
            ),
          );
      count++;
    }

    for (final raw in (data['products'] as List<dynamic>? ?? const [])) {
      final r = raw as Map<String, dynamic>;
      final pid = r['id'] as String;
      final existing = await (_db.select(_db.localProducts)
            ..where((t) => t.id.equals(pid)))
          .getSingleOrNull();
      if (existing != null && existing.syncStatus != 'SYNCED') continue;
      await _db.into(_db.localProducts).insertOnConflictUpdate(
            LocalProductsCompanion.insert(
              id: pid,
              businessId: businessId,
              categoryId: Value(r['category_id'] as String?),
              unitId: Value(r['unit_id'] as String?),
              taxRateId: Value(r['tax_rate_id'] as String?),
              itemType: Value((r['item_type'] as String?) ?? 'PRODUCT'),
              name: r['name'] as String,
              description: Value(r['description'] as String?),
              sku: Value(r['sku'] as String?),
              hsnSac: Value(r['hsn_sac'] as String?),
              imageUrl: Value(r['image_url'] as String?),
              purchasePricePaise: Value((r['purchase_price_paise'] as num?)?.toInt() ?? 0),
              sellingPricePaise: Value((r['selling_price_paise'] as num?)?.toInt() ?? 0),
              mrpPaise: Value((r['mrp_paise'] as num?)?.toInt()),
              discountBps: Value((r['discount_bps'] as num?)?.toInt() ?? 0),
              gstRateBps: Value((r['gst_rate_bps'] as num?)?.toInt() ?? 0),
              isTaxInclusive: Value((r['is_tax_inclusive'] as int? ?? 0) == 1),
              trackInventory: Value((r['track_inventory'] as int? ?? 1) == 1),
              stockQty: Value(double.tryParse('${r['stock_qty'] ?? 0}') ?? 0.0),
              minStockAlert: Value(double.tryParse('${r['min_stock_alert'] ?? 0}') ?? 0.0),
              isActive: Value((r['is_active'] as int? ?? 1) == 1),
              version: Value(r['version'] as int? ?? 1),
              syncStatus: const Value('SYNCED'),
            ),
          );
      count++;
    }

    for (final raw in (data['productBarcodes'] as List<dynamic>? ?? const [])) {
      final r = raw as Map<String, dynamic>;
      await _db.into(_db.localProductBarcodes).insertOnConflictUpdate(
            LocalProductBarcodesCompanion.insert(
              id: r['id'] as String,
              businessId: businessId,
              productId: r['product_id'] as String,
              barcode: r['barcode'] as String,
              barcodeType: Value((r['barcode_format'] as String?) ?? 'CODE128'),
              isPrimary: Value((r['is_primary'] as int? ?? 0) == 1),
              syncStatus: const Value('SYNCED'),
            ),
          );
      count++;
    }

    return count;
  }

  Future<void> resolveConflictKeepLocal(SyncOutboxData conflictItem) async {
    final decoded = jsonDecode(conflictItem.conflictServerJson ?? '{}') as Map<String, dynamic>;
    final serverSnapshot = decoded['serverSnapshot'] as Map<String, dynamic>?;
    final serverVersion = (serverSnapshot?['version'] as num?)?.toInt();

    await (_db.update(_db.syncOutbox)
          ..where((t) => t.operationId.equals(conflictItem.operationId)))
        .write(
      SyncOutboxCompanion(
        status: const Value('PENDING'),
        baseVersion: Value(serverVersion),
        retryCount: const Value(0),
        nextRetryAt: const Value(null),
      ),
    );
  }

  Future<void> resolveConflictUseCloud(SyncOutboxData conflictItem) async {
    final decoded = jsonDecode(conflictItem.conflictServerJson ?? '{}') as Map<String, dynamic>;
    final serverSnapshot = decoded['serverSnapshot'] as Map<String, dynamic>?;
    if (serverSnapshot != null) {
      if (conflictItem.entityType == 'customer') {
        await _applyPulledDelta(conflictItem.businessId, {
          'customers': [serverSnapshot],
        });
      } else if (conflictItem.entityType == 'product') {
        await _applyPulledDelta(conflictItem.businessId, {
          'products': [serverSnapshot],
        });
      }
    }
    await (_db.delete(_db.syncOutbox)
          ..where((t) => t.operationId.equals(conflictItem.operationId)))
        .go();
  }
}

final syncRepositoryProvider = Provider<SyncRepository>((ref) {
  return SyncRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(dioProvider),
    ref.watch(apiClientProvider),
  );
});
