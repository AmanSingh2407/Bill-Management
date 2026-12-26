import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class LocalCustomers extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text()();
  TextColumn get name => text()();
  TextColumn get customerType => text().withDefault(const Constant('INDIVIDUAL'))();
  TextColumn get companyName => text().nullable()();
  TextColumn get phone => text().nullable()();
  TextColumn get email => text().nullable()();
  TextColumn get gstin => text().nullable()();
  TextColumn get pan => text().nullable()();
  IntColumn get openingBalancePaise => integer().withDefault(const Constant(0))();
  IntColumn get currentBalancePaise => integer().withDefault(const Constant(0))();
  IntColumn get creditLimitPaise => integer().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get billingAddressJson => text().nullable()();
  TextColumn get shippingAddressJson => text().nullable()();
  TextColumn get city => text().nullable()();
  TextColumn get stateName => text().nullable()();
  TextColumn get stateCode => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  IntColumn get version => integer().withDefault(const Constant(1))();
  TextColumn get syncStatus => text().withDefault(const Constant('SYNCED'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalCategories extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  TextColumn get parentId => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  IntColumn get version => integer().withDefault(const Constant(1))();
  TextColumn get syncStatus => text().withDefault(const Constant('SYNCED'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalUnits extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text().nullable()();
  TextColumn get code => text()();
  TextColumn get name => text()();
  BoolColumn get isSystem => boolean().withDefault(const Constant(false))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  IntColumn get version => integer().withDefault(const Constant(1))();
  TextColumn get syncStatus => text().withDefault(const Constant('SYNCED'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalTaxRates extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text().nullable()();
  TextColumn get name => text()();
  IntColumn get rateBps => integer()();
  IntColumn get cgstBps => integer()();
  IntColumn get sgstBps => integer()();
  IntColumn get igstBps => integer()();
  IntColumn get cessBps => integer().withDefault(const Constant(0))();
  BoolColumn get isExempt => boolean().withDefault(const Constant(false))();
  BoolColumn get isNonGst => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalProducts extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text()();
  TextColumn get categoryId => text().nullable()();
  TextColumn get unitId => text().nullable()();
  TextColumn get taxRateId => text().nullable()();
  TextColumn get itemType => text().withDefault(const Constant('PRODUCT'))();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  TextColumn get sku => text().nullable()();
  TextColumn get hsnSac => text().nullable()();
  TextColumn get imageUrl => text().nullable()();
  IntColumn get purchasePricePaise => integer().withDefault(const Constant(0))();
  IntColumn get sellingPricePaise => integer().withDefault(const Constant(0))();
  IntColumn get mrpPaise => integer().nullable()();
  IntColumn get discountBps => integer().withDefault(const Constant(0))();
  IntColumn get gstRateBps => integer().withDefault(const Constant(0))();
  BoolColumn get isTaxInclusive => boolean().withDefault(const Constant(false))();
  BoolColumn get trackInventory => boolean().withDefault(const Constant(true))();
  RealColumn get stockQty => real().withDefault(const Constant(0.0))();
  RealColumn get minStockAlert => real().withDefault(const Constant(0.0))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  IntColumn get version => integer().withDefault(const Constant(1))();
  TextColumn get syncStatus => text().withDefault(const Constant('SYNCED'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalProductBarcodes extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text()();
  TextColumn get productId => text()();
  TextColumn get barcode => text()();
  TextColumn get barcodeType => text().withDefault(const Constant('CODE128'))();
  BoolColumn get isPrimary => boolean().withDefault(const Constant(false))();
  TextColumn get syncStatus => text().withDefault(const Constant('SYNCED'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class SyncOutbox extends Table {
  TextColumn get operationId => text()();
  TextColumn get businessId => text()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get action => text()();
  IntColumn get baseVersion => integer().nullable()();
  TextColumn get payloadJson => text()();
  TextColumn get status => text().withDefault(const Constant('PENDING'))();
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextRetryAt => dateTime().nullable()();
  TextColumn get lastError => text().nullable()();
  TextColumn get conflictServerJson => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {operationId};
}

class SyncMeta extends Table {
  TextColumn get businessId => text()();
  DateTimeColumn get lastPullAt => dateTime().nullable()();
  DateTimeColumn get lastPushAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {businessId};
}

@DriftDatabase(tables: [
  LocalCustomers,
  LocalCategories,
  LocalUnits,
  LocalTaxRates,
  LocalProducts,
  LocalProductBarcodes,
  SyncOutbox,
  SyncMeta,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _seedDefaultUnitsAndTaxes();
        },
      );

  Future<void> _seedDefaultUnitsAndTaxes() async {
    final defaultUnits = [
      ('20000000-0000-0000-0000-000000000001', 'PCS', 'Pieces'),
      ('20000000-0000-0000-0000-000000000002', 'NOS', 'Numbers'),
      ('20000000-0000-0000-0000-000000000003', 'KG', 'Kilograms'),
      ('20000000-0000-0000-0000-000000000004', 'GM', 'Grams'),
      ('20000000-0000-0000-0000-000000000005', 'LTR', 'Litres'),
      ('20000000-0000-0000-0000-000000000006', 'BOX', 'Box'),
      ('20000000-0000-0000-0000-000000000007', 'HRS', 'Hours'),
      ('20000000-0000-0000-0000-000000000008', 'SRV', 'Service'),
      ('20000000-0000-0000-0000-000000000009', 'ML', 'Millilitres'),
      ('20000000-0000-0000-0000-000000000010', 'MTR', 'Metres'),
      ('20000000-0000-0000-0000-000000000011', 'PACKET', 'Packet'),
      ('20000000-0000-0000-0000-000000000012', 'DOZEN', 'Dozen'),
      ('20000000-0000-0000-0000-000000000013', 'SET', 'Set'),
      ('20000000-0000-0000-0000-000000000014', 'DAY', 'Days'),
      ('20000000-0000-0000-0000-000000000015', 'CUSTOM', 'Custom'),
    ];
    for (final u in defaultUnits) {
      await into(localUnits).insertOnConflictUpdate(
        LocalUnitsCompanion.insert(
          id: u.$1,
          code: u.$2,
          name: u.$3,
          isSystem: const Value(true),
          isActive: const Value(true),
          syncStatus: const Value('SYNCED'),
        ),
      );
    }

    final defaultTaxes = [
      ('30000000-0000-0000-0000-000000000001', 'GST 0%', 0, 0, 0, 0),
      ('30000000-0000-0000-0000-000000000004', 'GST 5%', 500, 250, 250, 500),
      ('30000000-0000-0000-0000-000000000005', 'GST 12%', 1200, 600, 600, 1200),
      ('30000000-0000-0000-0000-000000000006', 'GST 18%', 1800, 900, 900, 1800),
      ('30000000-0000-0000-0000-000000000007', 'GST 28%', 2800, 1400, 1400, 2800),
    ];
    for (final t in defaultTaxes) {
      await into(localTaxRates).insertOnConflictUpdate(
        LocalTaxRatesCompanion.insert(
          id: t.$1,
          name: t.$2,
          rateBps: t.$3,
          cgstBps: t.$4,
          sgstBps: t.$5,
          igstBps: t.$6,
        ),
      );
    }
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'smart_billing_local.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});
