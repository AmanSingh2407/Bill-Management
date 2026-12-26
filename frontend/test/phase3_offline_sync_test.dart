import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:smart_billing/core/database/app_database.dart';
import 'package:smart_billing/core/network/api_client.dart';
import 'package:smart_billing/core/storage/secure_storage_service.dart';
import 'package:smart_billing/features/business/domain/business_models.dart';
import 'package:smart_billing/features/customers/data/customer_repository.dart';
import 'package:smart_billing/features/invoices/data/invoice_repository.dart';
import 'package:smart_billing/features/invoices/domain/invoice_models.dart';
import 'package:smart_billing/features/products/data/product_repository.dart';
import 'package:smart_billing/features/products/domain/product_models.dart';
import 'package:smart_billing/features/synchronization/data/sync_repository.dart';

class _InMemoryStorage extends SecureStorageService {
  _InMemoryStorage(this._deviceId);
  String? _deviceId;
  String? _bizId;

  @override
  Future<String?> getDeviceUuid() async => _deviceId;

  @override
  Future<void> saveDeviceUuid(String uuid) async => _deviceId = uuid;

  @override
  Future<String?> getActiveBusinessId() async => _bizId;

  @override
  Future<void> saveActiveBusinessId(String businessId) async => _bizId = businessId;
}

class _SwitchableApiClient extends ApiClient {
  _SwitchableApiClient(super.dio);
  bool online = false;

  @override
  Future<bool> isServerReachable() async => online;
}

class _CloudSyncMockAdapter implements HttpClientAdapter {
  bool failNextPush = false;
  bool forceNextUpdateConflict = false;

  final Map<String, Map<String, dynamic>> customers = {};
  final Map<String, Map<String, dynamic>> products = {};
  final Map<String, Map<String, dynamic>> invoices = {};
  final Map<String, Map<String, dynamic>> payments = {};
  final Set<String> appliedOps = {};

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path;
    final bizId = options.headers['X-Business-Id'] as String? ?? 'biz-1';

    if (path == '/sync/heartbeat') {
      return _json({'success': true, 'data': {'reachable': true}});
    }

    if (path == '/sync/retry') {
      return _json({'success': true, 'data': {'clearedForRetry': 1}});
    }

    if (path == '/sync/push') {
      if (failNextPush) {
        failNextPush = false;
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionTimeout,
          message: 'Simulated server outage',
        );
      }

      final body = options.data as Map<String, dynamic>;
      final ops = (body['operations'] as List<dynamic>).cast<Map<String, dynamic>>();
      final results = <Map<String, dynamic>>[];

      for (final op in ops) {
        final opId = op['operationId'] as String;
        final type = op['entityType'] as String;
        final action = op['action'] as String;
        final entityId = op['entityId'] as String;
        final payload = (op['payload'] as Map<String, dynamic>?) ?? {};

        if (appliedOps.contains(opId)) {
          results.add({'operationId': opId, 'status': 'DUPLICATE_IGNORED'});
          continue;
        }

        if (type == 'customer' && action == 'UPDATE' && forceNextUpdateConflict) {
          forceNextUpdateConflict = false;
          final serverVer = ((customers[entityId]?['version'] as int?) ?? 1) + 1;
          final serverSnap = {
            ...(customers[entityId] ?? {'id': entityId, 'business_id': bizId}),
            'name': 'Cloud Updated Name',
            'version': serverVer,
            'is_active': 1,
          };
          customers[entityId] = serverSnap;
          results.add({
            'operationId': opId,
            'status': 'CONFLICT',
            'message': 'Customer updated on another device',
            'conflict': {
              'clientPayload': payload,
              'serverSnapshot': serverSnap,
              'baseVersion': op['baseVersion'],
            },
          });
          continue;
        }

        appliedOps.add(opId);
        if (type == 'customer') {
          final prevVer = (customers[entityId]?['version'] as int?) ?? 0;
          customers[entityId] = {
            'id': entityId,
            'business_id': bizId,
            'name': payload['name'] ?? 'Customer',
            'customer_type': payload['customerType'] ?? 'INDIVIDUAL',
            'phone': payload['phone'],
            'gstin': payload['gstin'],
            'is_active': action == 'DELETE' ? 0 : 1,
            'version': prevVer + 1,
          };
          results.add({'operationId': opId, 'status': 'APPLIED', 'entity': customers[entityId]});
        } else if (type == 'product') {
          final prevVer = (products[entityId]?['version'] as int?) ?? 0;
          products[entityId] = {
            'id': entityId,
            'business_id': bizId,
            'name': payload['name'] ?? 'Product',
            'selling_price_paise': payload['sellingPricePaise'] ?? 0,
            'gst_rate_bps': payload['gstRateBps'] ?? 0,
            'is_active': action == 'DELETE' ? 0 : 1,
            'version': prevVer + 1,
          };
          results.add({'operationId': opId, 'status': 'APPLIED', 'entity': products[entityId]});
        } else if (type == 'invoice') {
          final prevVer = (invoices[entityId]?['version'] as int?) ?? 0;
          invoices[entityId] = {
            'id': entityId,
            'business_id': bizId,
            'customer_id': payload['customerId'],
            'invoice_type': payload['invoiceType'] ?? 'GST_TAX_INVOICE',
            'temp_local_number': payload['tempLocalNumber'] ?? 'DRAFT-MOCK',
            'status': 'DRAFT',
            'version': prevVer + 1,
          };
          results.add({'operationId': opId, 'status': 'APPLIED', 'entity': invoices[entityId]});
        } else if (type == 'payment') {
          payments[entityId] = {
            'id': entityId,
            'business_id': bizId,
            'invoice_id': payload['invoiceId'],
            'amount_paise': payload['amountPaise'],
            'mode': payload['mode'] ?? 'CASH',
            'payment_source': 'LOCAL_RECORDED',
            'version': 1,
          };
          results.add({'operationId': opId, 'status': 'APPLIED', 'entity': payments[entityId]});
        } else {
          results.add({'operationId': opId, 'status': 'APPLIED'});
        }
      }

      return _json({
        'success': true,
        'data': {'serverTime': DateTime.now().toUtc().toIso8601String(), 'results': results},
      });
    }

    if (path == '/sync/pull') {
      return _json({
        'success': true,
        'data': {
          'serverTime': DateTime.now().toUtc().toIso8601String(),
          'cursor': DateTime.now().toUtc().toIso8601String(),
          'customers': customers.values.where((e) => e['business_id'] == bizId).toList(),
          'products': products.values.where((e) => e['business_id'] == bizId).toList(),
          'invoices': invoices.values.where((e) => e['business_id'] == bizId).toList(),
          'invoicePayments': payments.values.where((e) => e['business_id'] == bizId).toList(),
        },
      });
    }

    if (path.contains('/conflicts/') && path.endsWith('/resolve')) {
      return _json({'success': true, 'data': {'resolved': true}});
    }

    return _json({'success': true, 'data': {}});
  }

  ResponseBody _json(Map<String, dynamic> map) {
    return ResponseBody.fromString(
      jsonEncode(map),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}

void main() {
  const biz1 = BusinessSummary(
    id: 'biz-1',
    name: 'Alpha Mart',
    category: 'RETAIL',
    role: 'OWNER',
    permissions: ['*'],
    isGstEnabled: true,
    gstin: '27AAPFU0939F1ZV',
    stateCode: '27',
    invoicePrefix: 'ALP',
  );

  test('Tests 1-4, 12-14: persistent SQLite across app restart, barcode scan, invoice snapshots, offline payment & isolation', () async {
    final tmpDir = await Directory.systemTemp.createTemp('sb_phase3_persist_');
    final dbFile = File(p.join(tmpDir.path, 'local.sqlite'));

    try {
      final storageA = _InMemoryStorage('aaaaaaaa-1111-4111-8111-aaaaaaaaaaaa');
      var db = AppDatabase(NativeDatabase(dbFile));
      final dio = Dio();
      final api = _SwitchableApiClient(dio);
      var syncRepo = SyncRepository(db, dio, api, storageA);
      var custRepo = CustomerRepository(db, dio, api, syncRepo);
      var prodRepo = ProductRepository(db, dio, api, syncRepo);
      var invRepo = InvoiceRepository(db, dio, api, storageA, syncRepo);

      // TEST 1 & 2: Offline customer & product creation
      final customer = await custRepo.saveCustomer(
        businessId: 'biz-1',
        name: 'Kiran Electronics',
        customerType: 'BUSINESS',
        phone: '+919876543210',
        gstin: '27ABCDE1234F1Z5',
      );
      final product = await prodRepo.saveProduct(
        businessId: 'biz-1',
        name: 'Smart LED Bulb 9W',
        sku: 'LED-9W',
        hsnSac: '8539',
        sellingPricePaise: 15000,
        gstRateBps: 1800,
        barcodes: const [
          ProductBarcodeModel(
            id: 'bar-led-1',
            productId: '',
            barcode: '8909876543210',
            barcodeType: 'EAN13',
            isPrimary: true,
          ),
        ],
      );

      // TEST 3 & 4: Offline barcode lookup + local invoice prep + payment
      final scanned = await prodRepo.lookupByBarcode('biz-1', '8909876543210');
      expect(scanned, isNotNull);
      expect(scanned!.id, product.id);

      final draft = await invRepo.saveDraft(
        business: biz1,
        invoiceType: 'GST_TAX_INVOICE',
        customer: customer,
        items: [
          InvoiceItemDraft(
            id: 'item-1',
            productId: scanned.id,
            itemName: scanned.name,
            sku: scanned.sku,
            hsnSac: scanned.hsnSac,
            quantity: 2,
            unitPricePaise: scanned.sellingPricePaise,
            gstRateBps: scanned.gstRateBps,
          ),
        ],
      );
      expect(draft.taxablePaise, 30000);
      expect(draft.cgstPaise, 2700);
      expect(draft.sgstPaise, 2700);
      expect(draft.grandTotalPaise, 35400);
      expect(draft.tempLocalNumber, startsWith('DRAFT-ALP-AAAA'));

      // Update catalog price after draft -> historical draft snapshot must remain untouched!
      await prodRepo.saveProduct(
        businessId: 'biz-1',
        existingId: product.id,
        name: 'Smart LED Bulb 9W',
        sellingPricePaise: 25000,
        gstRateBps: 1800,
      );

      final pay = await invRepo.recordPayment(
        businessId: 'biz-1',
        invoiceId: draft.id,
        mode: 'UPI',
        amountPaise: 15400,
        referenceNo: 'MANUAL-REF-001',
      );
      expect(pay.paymentSource, 'LOCALLY_RECORDED');

      // TEST 13 & 14: Close & reopen DB (simulate app restart while offline with pending outbox)
      await db.close();
      db = AppDatabase(NativeDatabase(dbFile));
      syncRepo = SyncRepository(db, dio, api, storageA);
      custRepo = CustomerRepository(db, dio, api, syncRepo);
      prodRepo = ProductRepository(db, dio, api, syncRepo);
      invRepo = InvoiceRepository(db, dio, api, storageA, syncRepo);

      expect(await db.checkIntegrity(), isTrue);
      final persistedCusts = await custRepo.listLocalCustomers('biz-1');
      final persistedProds = await prodRepo.listLocalProducts('biz-1');
      final persistedDraft = await invRepo.getInvoiceById('biz-1', draft.id);
      final pendingOutbox = await syncRepo.getPendingAndConflictItems('biz-1');

      expect(persistedCusts.length, 1);
      expect(persistedProds.length, 1);
      expect(persistedProds.first.sellingPricePaise, 25000);
      expect(persistedDraft, isNotNull);
      expect(persistedDraft!.items.first.unitPricePaise, 15000); // Snapshot preserved!
      expect(persistedDraft.paidPaise, 15400);
      expect(persistedDraft.balancePaise, 20000);
      expect(pendingOutbox.length, greaterThanOrEqualTo(4));

      // TEST 12: Multi-business isolation
      expect(await custRepo.listLocalCustomers('biz-2'), isEmpty);
      expect(await invRepo.listLocalInvoices('biz-2'), isEmpty);

      await db.close();
    } finally {
      await tmpDir.delete(recursive: true);
    }
  });

  test('Tests 5-11: reconnect sync, multi-device convergence, failure retry backoff, idempotency & conflicts', () async {
    final adapter = _CloudSyncMockAdapter();
    final dbA = AppDatabase(NativeDatabase.memory());
    final dbB = AppDatabase(NativeDatabase.memory());

    try {
      final storageA = _InMemoryStorage('aaaaaaaa-1111-4111-8111-aaaaaaaaaaaa');
      final storageB = _InMemoryStorage('bbbbbbbb-2222-4222-8222-bbbbbbbbbbbb');

      final dioA = Dio()..httpClientAdapter = adapter;
      final dioB = Dio()..httpClientAdapter = adapter;
      final apiA = _SwitchableApiClient(dioA);
      final apiB = _SwitchableApiClient(dioB);

      final syncA = SyncRepository(dbA, dioA, apiA, storageA);
      final syncB = SyncRepository(dbB, dioB, apiB, storageB);
      final custA = CustomerRepository(dbA, dioA, apiA, syncA);
      final custB = CustomerRepository(dbB, dioB, apiB, syncB);
      final invA = InvoiceRepository(dbA, dioA, apiA, storageA, syncA);
      final invB = InvoiceRepository(dbB, dioB, apiB, storageB, syncB);

      // Device A and B create distinct customers + invoice drafts offline
      final cA = await custA.saveCustomer(businessId: 'biz-1', name: 'Device A Customer', customerType: 'INDIVIDUAL');
      final cB = await custB.saveCustomer(businessId: 'biz-1', name: 'Device B Customer', customerType: 'INDIVIDUAL');

      final dA = await invA.saveDraft(
        business: biz1,
        invoiceType: 'NON_GST_INVOICE',
        customer: cA,
        items: const [InvoiceItemDraft(id: 'ia1', itemName: 'Tea Box', unitPricePaise: 10000, quantity: 1)],
      );
      final dB = await invB.saveDraft(
        business: biz1,
        invoiceType: 'NON_GST_INVOICE',
        customer: cB,
        items: const [InvoiceItemDraft(id: 'ib1', itemName: 'Coffee Jar', unitPricePaise: 20000, quantity: 1)],
      );
      expect(dA.tempLocalNumber, isNot(dB.tempLocalNumber));

      // TEST 7 & 8: Server failure during sync -> preserves outbox & schedules retry, then recovers!
      apiA.online = true;
      adapter.failNextPush = true;
      final failedSummary = await syncA.syncNow('biz-1');
      expect(failedSummary.failedCount, greaterThan(0));
      var queueA = await syncA.getPendingAndConflictItems('biz-1');
      expect(queueA.every((op) => op.status == 'RETRY_SCHEDULED' && op.retryCount == 1), isTrue);

      await syncA.retryFailedOperations('biz-1');
      final okSummaryA = await syncA.syncNow('biz-1');
      expect(okSummaryA.pushedCount, greaterThanOrEqualTo(2));
      expect(await syncA.getPendingAndConflictItems('biz-1'), isEmpty);

      // Device B syncs and pulls Device A's customer + draft
      apiB.online = true;
      await syncB.syncNow('biz-1');
      final custsOnB = await custB.listLocalCustomers('biz-1');
      final invsOnB = await invB.listLocalInvoices('biz-1');
      expect(custsOnB.map((c) => c.name), containsAll(['Device A Customer', 'Device B Customer']));
      expect(invsOnB.length, 2);

      // Device A pulls Device B's records too
      await syncA.syncNow('biz-1');
      final custsOnA = await custA.listLocalCustomers('biz-1');
      expect(custsOnA.map((c) => c.name), containsAll(['Device A Customer', 'Device B Customer']));

      // TEST 10 & 11: Two-device edit triggers CONFLICT, preserved without silent overwrite
      apiA.online = false;
      await custA.saveCustomer(
        businessId: 'biz-1',
        existingId: cA.id,
        baseVersion: 1,
        name: 'Device A Renamed',
        customerType: 'INDIVIDUAL',
      );
      apiA.online = true;
      adapter.forceNextUpdateConflict = true;
      final conflictSummary = await syncA.syncNow('biz-1');
      expect(conflictSummary.conflictCount, 1);
      final openConflicts = await syncA.getOpenConflicts('biz-1');
      expect(openConflicts.length, 1);

      queueA = await syncA.getPendingAndConflictItems('biz-1');
      await syncA.resolveConflictUseCloud(queueA.first);
      expect(await syncA.getOpenConflicts('biz-1'), isEmpty);
      final afterResolve = await custA.listLocalCustomers('biz-1', search: 'Cloud Updated');
      expect(afterResolve.length, 1);
    } finally {
      await dbA.close();
      await dbB.close();
    }
  });

  test('TEST 15: Schema migration from v1 preserves existing customers and products while adding v2 tables', () async {
    final tmpDir = await Directory.systemTemp.createTemp('sb_phase3_mig_');
    final dbFile = File(p.join(tmpDir.path, 'legacy_v1.sqlite'));

    try {
      // Simulate raw schemaVersion 1 SQLite database created in Phase 2
      final rawDb = NativeDatabase(dbFile);
      await rawDb.ensureOpen(_NoopUser());
      await rawDb.runCustom('''
        PRAGMA user_version = 1;
        CREATE TABLE local_customers (
          id TEXT NOT NULL PRIMARY KEY,
          business_id TEXT NOT NULL,
          name TEXT NOT NULL,
          customer_type TEXT NOT NULL DEFAULT 'INDIVIDUAL',
          company_name TEXT,
          phone TEXT,
          email TEXT,
          gstin TEXT,
          pan TEXT,
          opening_balance_paise INTEGER NOT NULL DEFAULT 0,
          current_balance_paise INTEGER NOT NULL DEFAULT 0,
          credit_limit_paise INTEGER,
          notes TEXT,
          billing_address_json TEXT,
          shipping_address_json TEXT,
          city TEXT,
          state_name TEXT,
          state_code TEXT,
          is_active INTEGER NOT NULL DEFAULT 1,
          version INTEGER NOT NULL DEFAULT 1,
          sync_status TEXT NOT NULL DEFAULT 'SYNCED',
          created_at INTEGER NOT NULL DEFAULT (strftime('%s','now')),
          updated_at INTEGER NOT NULL DEFAULT (strftime('%s','now')),
          deleted_at INTEGER
        );
        CREATE TABLE local_categories (
          id TEXT NOT NULL PRIMARY KEY, business_id TEXT NOT NULL, name TEXT NOT NULL,
          description TEXT, parent_id TEXT, is_active INTEGER NOT NULL DEFAULT 1,
          version INTEGER NOT NULL DEFAULT 1, sync_status TEXT NOT NULL DEFAULT 'SYNCED',
          created_at INTEGER NOT NULL DEFAULT 0, updated_at INTEGER NOT NULL DEFAULT 0, deleted_at INTEGER
        );
        CREATE TABLE local_units (
          id TEXT NOT NULL PRIMARY KEY, business_id TEXT, code TEXT NOT NULL, name TEXT NOT NULL,
          is_system INTEGER NOT NULL DEFAULT 0, is_active INTEGER NOT NULL DEFAULT 1,
          version INTEGER NOT NULL DEFAULT 1, sync_status TEXT NOT NULL DEFAULT 'SYNCED',
          created_at INTEGER NOT NULL DEFAULT 0, updated_at INTEGER NOT NULL DEFAULT 0, deleted_at INTEGER
        );
        CREATE TABLE local_tax_rates (
          id TEXT NOT NULL PRIMARY KEY, business_id TEXT, name TEXT NOT NULL, rate_bps INTEGER NOT NULL,
          cgst_bps INTEGER NOT NULL, sgst_bps INTEGER NOT NULL, igst_bps INTEGER NOT NULL,
          cess_bps INTEGER NOT NULL DEFAULT 0, is_exempt INTEGER NOT NULL DEFAULT 0, is_non_gst INTEGER NOT NULL DEFAULT 0
        );
        CREATE TABLE local_products (
          id TEXT NOT NULL PRIMARY KEY, business_id TEXT NOT NULL, category_id TEXT, unit_id TEXT, tax_rate_id TEXT,
          item_type TEXT NOT NULL DEFAULT 'PRODUCT', name TEXT NOT NULL, description TEXT, sku TEXT, hsn_sac TEXT,
          image_url TEXT, purchase_price_paise INTEGER NOT NULL DEFAULT 0, selling_price_paise INTEGER NOT NULL DEFAULT 0,
          mrp_paise INTEGER, discount_bps INTEGER NOT NULL DEFAULT 0, gst_rate_bps INTEGER NOT NULL DEFAULT 0,
          is_tax_inclusive INTEGER NOT NULL DEFAULT 0, track_inventory INTEGER NOT NULL DEFAULT 1,
          stock_qty REAL NOT NULL DEFAULT 0, min_stock_alert REAL NOT NULL DEFAULT 0,
          is_active INTEGER NOT NULL DEFAULT 1, version INTEGER NOT NULL DEFAULT 1,
          sync_status TEXT NOT NULL DEFAULT 'SYNCED', created_at INTEGER NOT NULL DEFAULT 0,
          updated_at INTEGER NOT NULL DEFAULT 0, deleted_at INTEGER
        );
        CREATE TABLE local_product_barcodes (
          id TEXT NOT NULL PRIMARY KEY, business_id TEXT NOT NULL, product_id TEXT NOT NULL,
          barcode TEXT NOT NULL, barcode_format TEXT NOT NULL DEFAULT 'CODE128', barcode_type TEXT NOT NULL DEFAULT 'CODE128',
          is_primary INTEGER NOT NULL DEFAULT 0, sync_status TEXT NOT NULL DEFAULT 'SYNCED',
          created_at INTEGER NOT NULL DEFAULT 0, updated_at INTEGER NOT NULL DEFAULT 0
        );
        CREATE TABLE sync_outbox (
          operation_id TEXT NOT NULL PRIMARY KEY, business_id TEXT NOT NULL, entity_type TEXT NOT NULL,
          entity_id TEXT NOT NULL, action TEXT NOT NULL, base_version INTEGER, payload_json TEXT NOT NULL,
          status TEXT NOT NULL DEFAULT 'PENDING', retry_count INTEGER NOT NULL DEFAULT 0,
          next_retry_at INTEGER, last_error TEXT, conflict_server_json TEXT, created_at INTEGER NOT NULL DEFAULT 0
        );
        CREATE TABLE sync_meta (
          business_id TEXT NOT NULL PRIMARY KEY, last_pull_at INTEGER, last_push_at INTEGER
        );
        INSERT INTO local_customers (id, business_id, name, phone) VALUES ('c-legacy-1', 'biz-1', 'Legacy Customer', '+919900112233');
        INSERT INTO local_products (id, business_id, name, selling_price_paise) VALUES ('p-legacy-1', 'biz-1', 'Legacy Soap', 4500);
      ''', const []);
      await rawDb.close();

      // Upgrade via Drift AppDatabase(schemaVersion: 2)
      final upgradedDb = AppDatabase(NativeDatabase(dbFile));
      expect(await upgradedDb.checkIntegrity(), isTrue);

      final customers = await upgradedDb.select(upgradedDb.localCustomers).get();
      final products = await upgradedDb.select(upgradedDb.localProducts).get();
      expect(customers.length, 1);
      expect(customers.first.name, 'Legacy Customer');
      expect(products.length, 1);
      expect(products.first.name, 'Legacy Soap');

      // New Phase 3 tables exist and accept writes
      final invRepo = InvoiceRepository(
        upgradedDb,
        Dio(),
        _SwitchableApiClient(Dio()),
        _InMemoryStorage('cccccccc-3333-4333-8333-cccccccccccc'),
        SyncRepository(upgradedDb, Dio(), _SwitchableApiClient(Dio())),
      );
      final draft = await invRepo.saveDraft(
        business: biz1,
        invoiceType: 'GST_TAX_INVOICE',
        items: const [InvoiceItemDraft(id: 'it-mig', itemName: 'Legacy Soap', unitPricePaise: 4500)],
      );
      expect(draft.grandTotalPaise, 4500);

      await upgradedDb.close();
    } finally {
      try {
        await tmpDir.delete(recursive: true);
      } catch (_) {}
    }
  });
}

class _NoopUser extends QueryExecutorUser {
  @override
  int get schemaVersion => 1;

  @override
  Future<void> beforeOpen(QueryExecutor executor, OpeningDetails details) async {}
}
