import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_storage_service.dart';

class SyncSummary {
  const SyncSummary({
    required this.pushedCount,
    required this.pulledCount,
    required this.conflictCount,
    required this.failedCount,
    required this.serverReachable,
    this.errorMessage,
  });

  final int pushedCount;
  final int pulledCount;
  final int conflictCount;
  final int failedCount;
  final bool serverReachable;
  final String? errorMessage;
}

class SyncRepository {
  SyncRepository(this._db, this._dio, this._apiClient, [this._storage]);

  final AppDatabase _db;
  final Dio _dio;
  final ApiClient _apiClient;
  final SecureStorageService? _storage;

  static const Map<String, int> _entityPriority = {
    'business_settings': 1,
    'category': 2,
    'unit': 3,
    'customer': 4,
    'supplier': 5,
    'product': 6,
    'invoice': 7,
    'payment': 8,
    'expense': 9,
  };

  Future<void> enqueueOperation({
    required String businessId,
    required String entityType,
    required String entityId,
    required String action,
    required Map<String, dynamic> payload,
    int? baseVersion,
  }) async {
    if (action == 'UPDATE') {
      final pendingCreate = await (_db.select(_db.syncOutbox)
            ..where((t) =>
                t.businessId.equals(businessId) &
                t.entityType.equals(entityType) &
                t.entityId.equals(entityId) &
                t.action.equals('CREATE') &
                t.status.equals('PENDING')))
          .getSingleOrNull();
      if (pendingCreate != null) {
        await (_db.update(_db.syncOutbox)
              ..where((t) => t.operationId.equals(pendingCreate.operationId)))
            .write(SyncOutboxCompanion(payloadJson: Value(jsonEncode(payload))));
        return;
      }
    }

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

  Future<List<SyncLog>> getRecentLogs(String businessId, {int limit = 40}) {
    return (_db.select(_db.syncLogs)
          ..where((t) => t.businessId.equals(businessId))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(limit))
        .get();
  }

  Future<List<SyncConflict>> getOpenConflicts(String businessId) {
    return (_db.select(_db.syncConflicts)
          ..where((t) => t.businessId.equals(businessId) & t.status.equals('OPEN'))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
  }

  Future<SyncMetaData?> getMeta(String businessId) {
    return (_db.select(_db.syncMeta)..where((t) => t.businessId.equals(businessId)))
        .getSingleOrNull();
  }

  Future<bool> checkLocalIntegrity() => _db.checkIntegrity();

  Future<void> _writeLocalLog({
    required String operationId,
    required String businessId,
    required String entityType,
    required String entityId,
    required String action,
    required String status,
    String? errorMessage,
  }) async {
    await _db.into(_db.syncLogs).insert(
          SyncLogsCompanion.insert(
            id: const Uuid().v4(),
            operationId: operationId,
            businessId: businessId,
            entityType: entityType,
            entityId: entityId,
            action: action,
            status: status,
            errorMessage: Value(errorMessage),
          ),
        );
  }

  Future<void> retryFailedOperations(String businessId) async {
    final failedRows = await (_db.select(_db.syncOutbox)
          ..where((t) => t.businessId.equals(businessId) & t.status.equals('RETRY_SCHEDULED')))
        .get();
    if (failedRows.isEmpty) return;

    if (await _apiClient.isServerReachable()) {
      try {
        await _dio.post(
          '/sync/retry',
          options: Options(headers: {'X-Business-Id': businessId}),
          data: {'operationIds': failedRows.map((e) => e.operationId).toList()},
        );
      } catch (_) {}
    }

    await (_db.update(_db.syncOutbox)
          ..where((t) => t.businessId.equals(businessId) & t.status.equals('RETRY_SCHEDULED')))
        .write(const SyncOutboxCompanion(
      status: Value('PENDING'),
      nextRetryAt: Value(null),
    ));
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

    final deviceId = await _storage?.getDeviceUuid();
    try {
      await _dio.post(
        '/sync/heartbeat',
        options: Options(headers: {'X-Business-Id': businessId}),
        data: {if (deviceId != null) 'deviceId': deviceId},
      );
    } catch (_) {}

    final now = DateTime.now().toUtc();
    final pendingRows = await (_db.select(_db.syncOutbox)
          ..where((t) =>
              t.businessId.equals(businessId) &
              (t.status.equals('PENDING') | t.status.equals('RETRY_SCHEDULED')))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();

    final eligible = pendingRows
        .where((r) => r.nextRetryAt == null || !r.nextRetryAt!.isAfter(now))
        .toList()
      ..sort((a, b) {
        final pa = _entityPriority[a.entityType] ?? 99;
        final pb = _entityPriority[b.entityType] ?? 99;
        if (pa != pb) return pa.compareTo(pb);
        return a.createdAt.compareTo(b.createdAt);
      });

    var pushedCount = 0;
    var conflictCount = 0;
    var failedCount = 0;
    String? syncError;

    // Push in dependency-ordered batches of 50 operations
    for (var offset = 0; offset < eligible.length; offset += 50) {
      final batch = eligible.sublist(offset, (offset + 50).clamp(0, eligible.length));
      try {
        final resp = await _dio.post(
          '/sync/push',
          options: Options(headers: {'X-Business-Id': businessId}),
          data: {
            if (deviceId != null) 'deviceId': deviceId,
            'operations': batch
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
        for (final rawRes in results) {
          final res = rawRes as Map<String, dynamic>;
          final opId = res['operationId'] as String;
          final status = res['status'] as String;
          final op = batch.firstWhere((e) => e.operationId == opId);

          if (status == 'APPLIED' || status == 'DUPLICATE_IGNORED') {
            pushedCount++;
            await (_db.delete(_db.syncOutbox)..where((t) => t.operationId.equals(opId))).go();
            await _markLocalEntitySynced(op.entityType, op.entityId, res['entity']);
            await _writeLocalLog(
              operationId: opId,
              businessId: businessId,
              entityType: op.entityType,
              entityId: op.entityId,
              action: op.action,
              status: status,
            );
          } else if (status == 'CONFLICT') {
            conflictCount++;
            final conflictJson = jsonEncode(res['conflict'] ?? {});
            final msg = res['message'] as String?;
            await (_db.update(_db.syncOutbox)..where((t) => t.operationId.equals(opId))).write(
              SyncOutboxCompanion(
                status: const Value('CONFLICT'),
                lastError: Value(msg),
                conflictServerJson: Value(conflictJson),
              ),
            );
            final conflictDecoded = (res['conflict'] as Map<String, dynamic>?) ?? {};
            await _db.into(_db.syncConflicts).insertOnConflictUpdate(
                  SyncConflictsCompanion.insert(
                    id: opId,
                    operationId: opId,
                    businessId: businessId,
                    entityType: op.entityType,
                    entityId: op.entityId,
                    clientPayloadJson: op.payloadJson,
                    serverSnapshotJson: jsonEncode(conflictDecoded['serverSnapshot'] ?? {}),
                    status: const Value('OPEN'),
                  ),
                );
            await _markLocalEntityConflict(op.entityType, op.entityId);
            await _writeLocalLog(
              operationId: opId,
              businessId: businessId,
              entityType: op.entityType,
              entityId: op.entityId,
              action: op.action,
              status: 'CONFLICT',
              errorMessage: msg,
            );
          } else {
            failedCount++;
            final nextRetryCount = op.retryCount + 1;
            final delaySeconds = _backoffSeconds(nextRetryCount);
            final msg = res['message'] as String?;
            syncError ??= msg;
            await (_db.update(_db.syncOutbox)..where((t) => t.operationId.equals(opId))).write(
              SyncOutboxCompanion(
                status: const Value('RETRY_SCHEDULED'),
                retryCount: Value(nextRetryCount),
                nextRetryAt: Value(now.add(Duration(seconds: delaySeconds))),
                lastError: Value(msg),
              ),
            );
            await _writeLocalLog(
              operationId: opId,
              businessId: businessId,
              entityType: op.entityType,
              entityId: op.entityId,
              action: op.action,
              status: 'FAILED',
              errorMessage: msg,
            );
          }
        }
      } on DioException catch (e) {
        final mapped = _apiClient.mapDioError(e);
        syncError = mapped.message;
        for (final op in batch) {
          failedCount++;
          final nextRetryCount = op.retryCount + 1;
          await (_db.update(_db.syncOutbox)..where((t) => t.operationId.equals(op.operationId)))
              .write(
            SyncOutboxCompanion(
              status: const Value('RETRY_SCHEDULED'),
              retryCount: Value(nextRetryCount),
              nextRetryAt: Value(now.add(Duration(seconds: _backoffSeconds(nextRetryCount)))),
              lastError: Value(mapped.message),
            ),
          );
          await _writeLocalLog(
            operationId: op.operationId,
            businessId: businessId,
            entityType: op.entityType,
            entityId: op.entityId,
            action: op.action,
            status: 'FAILED',
            errorMessage: mapped.message,
          );
        }
      }
    }

    var pulledCount = 0;
    try {
      final meta = await getMeta(businessId);
      final sinceIso = meta?.lastPullAt?.toUtc().toIso8601String();
      final pullResp = await _dio.post(
        '/sync/pull',
        data: {if (sinceIso != null) 'since': sinceIso, 'limit': 500},
        options: Options(headers: {'X-Business-Id': businessId}),
      );
      final data = pullResp.data['data'] as Map<String, dynamic>;
      pulledCount = await _applyPulledDelta(businessId, data);

      final serverTime = DateTime.parse(data['serverTime'] as String);
      await _db.into(_db.syncMeta).insertOnConflictUpdate(
            SyncMetaCompanion.insert(
              businessId: businessId,
              lastPullAt: Value(serverTime),
              lastPushAt: Value(now),
            ),
          );
      if (deviceId != null) {
        await (_db.update(_db.deviceInformation)..where((t) => t.deviceUuid.equals(deviceId)))
            .write(DeviceInformationCompanion(
          lastHeartbeatAt: Value(now),
          lastSyncCursor: Value(data['cursor'] as String?),
        ));
      }
    } catch (e) {
      syncError ??= 'Delta pull partially failed';
    }

    return SyncSummary(
      pushedCount: pushedCount,
      pulledCount: pulledCount,
      conflictCount: conflictCount,
      failedCount: failedCount,
      serverReachable: true,
      errorMessage: syncError,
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
        ? (serverEntity['version'] as num?)?.toInt()
        : null;
    if (entityType == 'customer') {
      await (_db.update(_db.localCustomers)..where((t) => t.id.equals(entityId))).write(
        LocalCustomersCompanion(
          syncStatus: const Value('SYNCED'),
          version: version != null ? Value(version) : const Value.absent(),
        ),
      );
    } else if (entityType == 'product') {
      await (_db.update(_db.localProducts)..where((t) => t.id.equals(entityId))).write(
        LocalProductsCompanion(
          syncStatus: const Value('SYNCED'),
          version: version != null ? Value(version) : const Value.absent(),
        ),
      );
    } else if (entityType == 'category') {
      await (_db.update(_db.localCategories)..where((t) => t.id.equals(entityId)))
          .write(const LocalCategoriesCompanion(syncStatus: Value('SYNCED')));
    } else if (entityType == 'unit') {
      await (_db.update(_db.localUnits)..where((t) => t.id.equals(entityId)))
          .write(const LocalUnitsCompanion(syncStatus: Value('SYNCED')));
    } else if (entityType == 'invoice') {
      await (_db.update(_db.localInvoices)..where((t) => t.id.equals(entityId))).write(
        LocalInvoicesCompanion(
          syncStatus: const Value('SYNCED'),
          version: version != null ? Value(version) : const Value.absent(),
        ),
      );
      await (_db.update(_db.localInvoiceItems)..where((t) => t.invoiceId.equals(entityId)))
          .write(const LocalInvoiceItemsCompanion(syncStatus: Value('SYNCED')));
    } else if (entityType == 'payment') {
      await (_db.update(_db.localInvoicePayments)..where((t) => t.id.equals(entityId))).write(
        const LocalInvoicePaymentsCompanion(
          syncStatus: Value('SYNCED'),
        ),
      );
    } else if (entityType == 'template') {
      await (_db.update(_db.localInvoiceTemplates)..where((t) => t.id.equals(entityId))).write(
        LocalInvoiceTemplatesCompanion(
          syncStatus: const Value('SYNCED'),
          version: version != null ? Value(version) : const Value.absent(),
        ),
      );
    }
  }

  Future<void> _markLocalEntityConflict(String entityType, String entityId) async {
    if (entityType == 'customer') {
      await (_db.update(_db.localCustomers)..where((t) => t.id.equals(entityId)))
          .write(const LocalCustomersCompanion(syncStatus: Value('CONFLICT')));
    } else if (entityType == 'product') {
      await (_db.update(_db.localProducts)..where((t) => t.id.equals(entityId)))
          .write(const LocalProductsCompanion(syncStatus: Value('CONFLICT')));
    } else if (entityType == 'template') {
      await (_db.update(_db.localInvoiceTemplates)..where((t) => t.id.equals(entityId)))
          .write(const LocalInvoiceTemplatesCompanion(syncStatus: Value('CONFLICT')));
    } else if (entityType == 'invoice') {
      await (_db.update(_db.localInvoices)..where((t) => t.id.equals(entityId)))
          .write(const LocalInvoicesCompanion(syncStatus: Value('CONFLICT')));
    }
  }

  Future<int> _applyPulledDelta(
    String businessId,
    Map<String, dynamic> data, {
    bool overwriteConflicts = false,
  }) async {
    var count = 0;

    for (final raw in (data['businessSettings'] as List<dynamic>? ?? const [])) {
      final r = raw as Map<String, dynamic>;
      await _db.into(_db.localBusinessSettings).insertOnConflictUpdate(
            LocalBusinessSettingsCompanion.insert(
              businessId: businessId,
              invoicePrefix: Value((r['invoice_prefix'] as String?) ?? 'INV'),
              quotationPrefix: Value((r['quotation_prefix'] as String?) ?? 'QTN'),
              receiptPrefix: Value((r['receipt_prefix'] as String?) ?? 'RCPT'),
              defaultTemplateId: Value(r['default_template_id'] as String?),
              bankName: Value(r['bank_name'] as String?),
              bankAccountNumber: Value(r['bank_account_number'] as String?),
              bankIfsc: Value(r['bank_ifsc'] as String?),
              upiId: Value(r['upi_id'] as String?),
              defaultTerms: Value(r['default_terms'] as String?),
              defaultNotes: Value(r['default_notes'] as String?),
              syncStatus: const Value('SYNCED'),
            ),
          );
      count++;
    }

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
      await _db.into(_db.localCustomerAddresses).insertOnConflictUpdate(
            LocalCustomerAddressesCompanion.insert(
              id: a['id'] as String,
              businessId: businessId,
              customerId: a['customer_id'] as String,
              addressType: Value((a['address_type'] as String?) ?? 'BILLING'),
              label: Value(a['label'] as String?),
              line1: (a['line1'] as String?) ?? '',
              line2: Value(a['line2'] as String?),
              city: Value(a['city'] as String?),
              stateName: Value(a['state_name'] as String?),
              stateCode: Value(a['state_code'] as String?),
              pincode: Value(a['pincode'] as String?),
              country: Value((a['country'] as String?) ?? 'India'),
              isDefault: Value((a['is_default'] as int? ?? 0) == 1),
              syncStatus: const Value('SYNCED'),
            ),
          );
    }

    for (final raw in (data['customers'] as List<dynamic>? ?? const [])) {
      final r = raw as Map<String, dynamic>;
      final cid = r['id'] as String;
      final existing = await (_db.select(_db.localCustomers)..where((t) => t.id.equals(cid)))
          .getSingleOrNull();
      if (existing != null &&
          existing.syncStatus != 'SYNCED' &&
          !(overwriteConflicts && existing.syncStatus == 'CONFLICT')) {
        continue;
      }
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
              billingAddressJson: Value(
                  billing != null ? jsonEncode(billing) : existing?.billingAddressJson),
              shippingAddressJson: Value(
                  shipping != null ? jsonEncode(shipping) : existing?.shippingAddressJson),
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
      final existing = await (_db.select(_db.localProducts)..where((t) => t.id.equals(pid)))
          .getSingleOrNull();
      if (existing != null &&
          existing.syncStatus != 'SYNCED' &&
          !(overwriteConflicts && existing.syncStatus == 'CONFLICT')) {
        continue;
      }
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

    for (final raw in (data['invoices'] as List<dynamic>? ?? const [])) {
      final r = raw as Map<String, dynamic>;
      final invId = r['id'] as String;
      final existing = await (_db.select(_db.localInvoices)..where((t) => t.id.equals(invId)))
          .getSingleOrNull();
      if (existing != null &&
          existing.syncStatus != 'SYNCED' &&
          !(overwriteConflicts && existing.syncStatus == 'CONFLICT')) {
        continue;
      }
      await _db.into(_db.localInvoices).insertOnConflictUpdate(
            LocalInvoicesCompanion.insert(
              id: invId,
              businessId: businessId,
              customerId: Value(r['customer_id'] as String?),
              createdBy: Value(r['created_by'] as String?),
              deviceId: Value(r['device_id'] as String?),
              invoiceType: Value((r['invoice_type'] as String?) ?? 'GST_TAX_INVOICE'),
              invoiceNumber: Value(r['invoice_number'] as String?),
              tempLocalNumber: (r['temp_local_number'] as String?) ??
                  'DRAFT-${invId.substring(0, 6).toUpperCase()}',
              financialYear: Value((r['financial_year'] as String?) ?? '2026-27'),
              status: Value((r['status'] as String?) ?? 'DRAFT'),
              issueDate: Value(DateTime.tryParse('${r['issue_date']}') ?? DateTime.now()),
              dueDate: Value(
                  r['due_date'] != null ? DateTime.tryParse('${r['due_date']}') : null),
              placeOfSupplyState: Value(r['place_of_supply_state'] as String?),
              isInterState: Value((r['is_inter_state'] as int? ?? 0) == 1),
              isReverseCharge: Value((r['is_reverse_charge'] as int? ?? 0) == 1),
              isTaxInclusive: Value((r['is_tax_inclusive'] as int? ?? 0) == 1),
              subtotalPaise: Value((r['subtotal_paise'] as num?)?.toInt() ?? 0),
              itemDiscountPaise: Value((r['item_discount_paise'] as num?)?.toInt() ?? 0),
              discountType: Value((r['discount_type'] as String?) ?? 'AMOUNT'),
              discountValue: Value((r['discount_value'] as num?)?.toInt() ?? 0),
              invoiceDiscountPaise: Value((r['invoice_discount_paise'] as num?)?.toInt() ?? 0),
              taxablePaise: Value((r['taxable_paise'] as num?)?.toInt() ?? 0),
              cgstPaise: Value((r['cgst_paise'] as num?)?.toInt() ?? 0),
              sgstPaise: Value((r['sgst_paise'] as num?)?.toInt() ?? 0),
              igstPaise: Value((r['igst_paise'] as num?)?.toInt() ?? 0),
              shippingPaise: Value((r['shipping_paise'] as num?)?.toInt() ?? 0),
              otherChargesPaise: Value((r['other_charges_paise'] as num?)?.toInt() ?? 0),
              roundOffPaise: Value((r['round_off_paise'] as num?)?.toInt() ?? 0),
              grandTotalPaise: Value((r['grand_total_paise'] as num?)?.toInt() ?? 0),
              paidPaise: Value((r['paid_paise'] as num?)?.toInt() ?? 0),
              balancePaise: Value((r['balance_paise'] as num?)?.toInt() ?? 0),
              notes: Value(r['notes'] as String?),
              terms: Value(r['terms'] as String?),
              validityDate: Value(r['validity_date'] != null
                  ? DateTime.tryParse('${r['validity_date']}')
                  : null),
              referenceInvoiceId: Value(r['reference_invoice_id'] as String?),
              convertedFromId: Value(r['converted_from_id'] as String?),
              creditDebitReason: Value(r['credit_debit_reason'] as String?),
              customerSnapshotJson: Value(r['customer_snapshot_json'] is String
                  ? r['customer_snapshot_json'] as String
                  : (r['customer_snapshot_json'] != null
                      ? jsonEncode(r['customer_snapshot_json'])
                      : null)),
              businessSnapshotJson: Value(r['business_snapshot_json'] is String
                  ? r['business_snapshot_json'] as String
                  : (r['business_snapshot_json'] != null
                      ? jsonEncode(r['business_snapshot_json'])
                      : null)),
              finalizedAt: Value(r['finalized_at'] != null
                  ? DateTime.tryParse('${r['finalized_at']}')
                  : null),
              cancelledAt: Value(r['cancelled_at'] != null
                  ? DateTime.tryParse('${r['cancelled_at']}')
                  : null),
              cancelReason: Value(r['cancel_reason'] as String?),
              version: Value((r['version'] as num?)?.toInt() ?? 1),
              syncStatus: const Value('SYNCED'),
              deletedAt: Value(
                  r['deleted_at'] != null ? DateTime.tryParse('${r['deleted_at']}') : null),
            ),
          );
      count++;
    }

    for (final raw in (data['invoiceItems'] as List<dynamic>? ?? const [])) {
      final r = raw as Map<String, dynamic>;
      final invId = r['invoice_id'] as String;
      final invRow = await (_db.select(_db.localInvoices)..where((t) => t.id.equals(invId)))
          .getSingleOrNull();
      if (invRow != null && invRow.syncStatus != 'SYNCED') continue;
      await _db.into(_db.localInvoiceItems).insertOnConflictUpdate(
            LocalInvoiceItemsCompanion.insert(
              id: r['id'] as String,
              businessId: businessId,
              invoiceId: invId,
              productId: Value(r['product_id'] as String?),
              lineOrder: Value((r['line_order'] as num?)?.toInt() ?? 0),
              itemName: (r['item_name'] as String?) ?? 'Item',
              description: Value(r['description'] as String?),
              sku: Value(r['sku'] as String?),
              hsnSac: Value(r['hsn_sac'] as String?),
              unitCode: Value(r['unit_code'] as String?),
              quantity: Value(double.tryParse('${r['quantity'] ?? 1}') ?? 1.0),
              unitPricePaise: Value((r['unit_price_paise'] as num?)?.toInt() ?? 0),
              discountType: Value((r['discount_type'] as String?) ?? 'AMOUNT'),
              discountValue: Value((r['discount_value'] as num?)?.toInt() ?? 0),
              discountPaise: Value((r['discount_paise'] as num?)?.toInt() ?? 0),
              isTaxInclusive: Value((r['is_tax_inclusive'] as int? ?? 0) == 1),
              isExempt: Value((r['is_exempt'] as int? ?? 0) == 1),
              gstRateBps: Value((r['tax_rate_bps'] as num?)?.toInt() ?? 0),
              taxablePaise: Value((r['taxable_paise'] as num?)?.toInt() ?? 0),
              cgstPaise: Value((r['cgst_paise'] as num?)?.toInt() ?? 0),
              sgstPaise: Value((r['sgst_paise'] as num?)?.toInt() ?? 0),
              igstPaise: Value((r['igst_paise'] as num?)?.toInt() ?? 0),
              lineTotalPaise: Value((r['line_total_paise'] as num?)?.toInt() ?? 0),
              isCustomItem: Value((r['is_custom_item'] as int? ?? 0) == 1),
              syncStatus: const Value('SYNCED'),
            ),
          );
    }

    for (final raw in (data['invoicePayments'] as List<dynamic>? ?? const [])) {
      final r = raw as Map<String, dynamic>;
      final payId = r['id'] as String;
      final existing = await (_db.select(_db.localInvoicePayments)
            ..where((t) => t.id.equals(payId)))
          .getSingleOrNull();
      if (existing != null && existing.syncStatus != 'SYNCED') continue;
      await _db.into(_db.localInvoicePayments).insertOnConflictUpdate(
            LocalInvoicePaymentsCompanion.insert(
              id: payId,
              businessId: businessId,
              invoiceId: r['invoice_id'] as String,
              customerId: Value(r['customer_id'] as String?),
              recordedBy: Value(r['recorded_by'] as String?),
              mode: Value((r['mode'] as String?) ?? 'CASH'),
              amountPaise: (r['amount_paise'] as num).toInt(),
              isRefund: Value((r['is_refund'] as int? ?? 0) == 1),
              status: Value((r['status'] as String?) ?? 'VERIFIED'),
              paymentSource: Value((r['payment_source'] as String?) ?? 'SERVER_RECORDED'),
              referenceNo: Value(r['reference_no'] as String?),
              idempotencyKey: (r['idempotency_key'] as String?) ?? payId,
              notes: Value(r['notes'] as String?),
              paidAt: Value(DateTime.tryParse('${r['paid_at']}') ?? DateTime.now()),
              version: Value((r['version'] as num?)?.toInt() ?? 1),
              syncStatus: const Value('SYNCED'),
            ),
          );
      count++;
    }

    final versionsById = <String, Map<String, dynamic>>{};
    for (final raw in (data['templateVersions'] as List<dynamic>? ?? const [])) {
      final v = raw as Map<String, dynamic>;
      versionsById[v['id'] as String] = v;
    }

    for (final raw in (data['invoiceTemplates'] as List<dynamic>? ?? const [])) {
      final r = raw as Map<String, dynamic>;
      final tid = r['id'] as String;
      final existing = await (_db.select(_db.localInvoiceTemplates)
            ..where((t) => t.id.equals(tid)))
          .getSingleOrNull();
      if (existing != null &&
          existing.syncStatus != 'SYNCED' &&
          !(overwriteConflicts && existing.syncStatus == 'CONFLICT')) {
        continue;
      }
      final verRow = versionsById[r['active_version_id'] as String? ?? ''];
      final rawSchema = verRow?['schema_json'] ?? r['config'];
      final schemaStr = rawSchema is String
          ? rawSchema
          : (rawSchema != null ? jsonEncode(rawSchema) : existing?.schemaJson ?? '{}');
      await _db.into(_db.localInvoiceTemplates).insertOnConflictUpdate(
            LocalInvoiceTemplatesCompanion.insert(
              id: tid,
              businessId: businessId,
              name: (r['name'] as String?) ?? 'Template',
              description: Value(r['description'] as String?),
              presetKey: Value(r['preset_key'] as String?),
              pageSize: Value((r['page_size'] as String?) ?? 'A4'),
              orientation: Value((r['orientation'] as String?) ?? 'PORTRAIT'),
              isDefault: Value((r['is_default'] as int? ?? 0) == 1 || r['isDefault'] == true),
              activeVersionId: Value(r['active_version_id'] as String?),
              activeVersionNumber: Value((verRow?['version_number'] as num?)?.toInt() ?? 1),
              schemaJson: schemaStr,
              version: Value((r['version'] as num?)?.toInt() ?? 1),
              syncStatus: const Value('SYNCED'),
              deletedAt: Value(
                  r['deleted_at'] != null ? DateTime.tryParse('${r['deleted_at']}') : null),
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
    await (_db.update(_db.syncConflicts)
          ..where((t) => t.operationId.equals(conflictItem.operationId)))
        .write(SyncConflictsCompanion(
      status: const Value('RESOLVED_KEEP_LOCAL'),
      resolution: const Value('KEEP_LOCAL'),
      resolvedAt: Value(DateTime.now()),
    ));
  }

  Future<void> resolveConflictUseCloud(SyncOutboxData conflictItem) async {
    final decoded = jsonDecode(conflictItem.conflictServerJson ?? '{}') as Map<String, dynamic>;
    final serverSnapshot = decoded['serverSnapshot'] as Map<String, dynamic>?;
    if (serverSnapshot != null) {
      if (conflictItem.entityType == 'customer') {
        await _applyPulledDelta(
          conflictItem.businessId,
          {'customers': [serverSnapshot]},
          overwriteConflicts: true,
        );
      } else if (conflictItem.entityType == 'product') {
        await _applyPulledDelta(
          conflictItem.businessId,
          {'products': [serverSnapshot]},
          overwriteConflicts: true,
        );
      } else if (conflictItem.entityType == 'invoice') {
        await _applyPulledDelta(
          conflictItem.businessId,
          {'invoices': [serverSnapshot]},
          overwriteConflicts: true,
        );
      } else if (conflictItem.entityType == 'template') {
        await _applyPulledDelta(
          conflictItem.businessId,
          {'invoiceTemplates': [serverSnapshot]},
          overwriteConflicts: true,
        );
      }
    }
    if (await _apiClient.isServerReachable()) {
      try {
        await _dio.post(
          '/sync/conflicts/${conflictItem.operationId}/resolve',
          options: Options(headers: {'X-Business-Id': conflictItem.businessId}),
          data: {'resolution': 'USE_CLOUD'},
        );
      } catch (_) {}
    }
    await (_db.update(_db.syncConflicts)
          ..where((t) => t.operationId.equals(conflictItem.operationId)))
        .write(SyncConflictsCompanion(
      status: const Value('RESOLVED_USE_CLOUD'),
      resolution: const Value('USE_CLOUD'),
      resolvedAt: Value(DateTime.now()),
    ));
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
    ref.watch(secureStorageProvider),
  );
});
