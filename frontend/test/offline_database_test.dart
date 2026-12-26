import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_billing/core/database/app_database.dart';
import 'package:smart_billing/core/errors/app_exception.dart';
import 'package:smart_billing/core/network/api_client.dart';
import 'package:smart_billing/features/customers/data/customer_repository.dart';
import 'package:smart_billing/features/products/data/product_repository.dart';
import 'package:smart_billing/features/products/domain/product_models.dart';
import 'package:smart_billing/features/synchronization/data/sync_repository.dart';

class _OfflineApiClient extends ApiClient {
  _OfflineApiClient(super.dio);

  @override
  Future<bool> isServerReachable() async => false;
}

void main() {
  late AppDatabase db;
  late CustomerRepository customerRepo;
  late ProductRepository productRepo;
  late SyncRepository syncRepo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    final dio = Dio();
    final api = _OfflineApiClient(dio);
    syncRepo = SyncRepository(db, dio, api);
    customerRepo = CustomerRepository(db, dio, api, syncRepo);
    productRepo = ProductRepository(db, dio, api, syncRepo);
  });

  tearDown(() async {
    await db.close();
  });

  test('creates and searches customers offline and queues sync outbox', () async {
    final saved = await customerRepo.saveCustomer(
      businessId: 'biz-1',
      name: 'Meera Stores',
      customerType: 'BUSINESS',
      phone: '+919988776655',
      gstin: '27AAPFU0939F1ZV',
    );
    expect(saved.syncStatus, 'PENDING');

    final found = await customerRepo.listLocalCustomers('biz-1', search: 'Meera');
    expect(found.length, 1);
    expect(found.first.gstin, '27AAPFU0939F1ZV');

    // Business isolation check
    final otherBiz = await customerRepo.listLocalCustomers('biz-2', search: 'Meera');
    expect(otherBiz, isEmpty);

    final outbox = await syncRepo.getPendingAndConflictItems('biz-1');
    expect(outbox.length, 1);
    expect(outbox.first.entityType, 'customer');
    expect(outbox.first.action, 'CREATE');
  });

  test('creates products offline, looks up barcode locally, and prevents duplicate barcodes',
      () async {
    final prod = await productRepo.saveProduct(
      businessId: 'biz-1',
      name: 'Thermal Paper Roll',
      sku: 'TPR-80',
      sellingPricePaise: 12000,
      gstRateBps: 1800,
      barcodes: const [
        ProductBarcodeModel(
          id: 'bar-1',
          productId: '',
          barcode: '8901234567893',
          barcodeType: 'EAN13',
          isPrimary: true,
        ),
      ],
    );
    expect(prod.syncStatus, 'PENDING');

    final hit = await productRepo.lookupByBarcode('biz-1', '8901234567893');
    expect(hit, isNotNull);
    expect(hit!.name, 'Thermal Paper Roll');

    // Isolation in other business
    final miss = await productRepo.lookupByBarcode('biz-2', '8901234567893');
    expect(miss, isNull);

    // Duplicate barcode in same business must throw
    await expectLater(
      () => productRepo.saveProduct(
        businessId: 'biz-1',
        name: 'Duplicate Item',
        sellingPricePaise: 5000,
        barcodes: const [
          ProductBarcodeModel(
            id: 'bar-2',
            productId: '',
            barcode: '8901234567893',
            barcodeType: 'EAN13',
            isPrimary: true,
          ),
        ],
      ),
      throwsA(isA<AppException>()),
    );
  });
}
