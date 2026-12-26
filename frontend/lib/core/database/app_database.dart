import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

class LocalUsers extends Table {
  TextColumn get id => text()();
  TextColumn get fullName => text()();
  TextColumn get email => text().nullable()();
  TextColumn get phone => text().nullable()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get localRevision => integer().withDefault(const Constant(1))();
  TextColumn get syncStatus => text().withDefault(const Constant('SYNCED'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalBusinesses extends Table {
  TextColumn get id => text()();
  TextColumn get ownerId => text()();
  TextColumn get name => text()();
  TextColumn get category => text().withDefault(const Constant('RETAIL'))();
  BoolColumn get isGstEnabled => boolean().withDefault(const Constant(false))();
  TextColumn get gstin => text().nullable()();
  TextColumn get stateCode => text().nullable()();
  TextColumn get invoicePrefix => text().withDefault(const Constant('INV'))();
  TextColumn get registrationType => text().withDefault(const Constant('UNREGISTERED'))();
  TextColumn get addressLine1 => text().nullable()();
  TextColumn get city => text().nullable()();
  TextColumn get stateName => text().nullable()();
  TextColumn get bankName => text().nullable()();
  TextColumn get bankAccountNumber => text().nullable()();
  TextColumn get bankIfsc => text().nullable()();
  TextColumn get upiId => text().nullable()();
  TextColumn get role => text().withDefault(const Constant('OWNER'))();
  TextColumn get permissionsJson => text().withDefault(const Constant('[]'))();
  TextColumn get reservedPrefix => text().nullable()();
  IntColumn get reservedNextSeq => integer().withDefault(const Constant(1))();
  IntColumn get reservedEndSeq => integer().withDefault(const Constant(0))();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get localRevision => integer().withDefault(const Constant(1))();
  TextColumn get syncStatus => text().withDefault(const Constant('SYNCED'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalBusinessMembers extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text().references(LocalBusinesses, #id, onDelete: KeyAction.cascade)();
  TextColumn get userId => text()();
  TextColumn get role => text().withDefault(const Constant('OWNER'))();
  TextColumn get permissionsJson => text().withDefault(const Constant('[]'))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get localRevision => integer().withDefault(const Constant(1))();
  TextColumn get syncStatus => text().withDefault(const Constant('SYNCED'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalBusinessSettings extends Table {
  TextColumn get businessId => text().references(LocalBusinesses, #id, onDelete: KeyAction.cascade)();
  TextColumn get invoicePrefix => text().withDefault(const Constant('INV'))();
  TextColumn get quotationPrefix => text().withDefault(const Constant('QTN'))();
  TextColumn get receiptPrefix => text().withDefault(const Constant('RCPT'))();
  TextColumn get financialYear => text().withDefault(const Constant('2026-27'))();
  TextColumn get defaultTemplateId => text().nullable()();
  TextColumn get currencySymbol => text().withDefault(const Constant('₹'))();
  BoolColumn get enableInventory => boolean().withDefault(const Constant(true))();
  BoolColumn get enableRoundOff => boolean().withDefault(const Constant(true))();
  TextColumn get bankName => text().nullable()();
  TextColumn get bankAccountNumber => text().nullable()();
  TextColumn get bankIfsc => text().nullable()();
  TextColumn get upiId => text().nullable()();
  TextColumn get defaultTerms => text().nullable()();
  TextColumn get defaultNotes => text().nullable()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get localRevision => integer().withDefault(const Constant(1))();
  TextColumn get syncStatus => text().withDefault(const Constant('SYNCED'))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {businessId};
}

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
  IntColumn get localRevision => integer().withDefault(const Constant(1))();
  TextColumn get syncStatus => text().withDefault(const Constant('SYNCED'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalCustomerAddresses extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text()();
  TextColumn get customerId => text().references(LocalCustomers, #id, onDelete: KeyAction.cascade)();
  TextColumn get addressType => text().withDefault(const Constant('BILLING'))();
  TextColumn get label => text().nullable()();
  TextColumn get line1 => text()();
  TextColumn get line2 => text().nullable()();
  TextColumn get city => text().nullable()();
  TextColumn get stateName => text().nullable()();
  TextColumn get stateCode => text().nullable()();
  TextColumn get pincode => text().nullable()();
  TextColumn get country => text().withDefault(const Constant('India'))();
  BoolColumn get isDefault => boolean().withDefault(const Constant(true))();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get localRevision => integer().withDefault(const Constant(1))();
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
  IntColumn get localRevision => integer().withDefault(const Constant(1))();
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
  IntColumn get localRevision => integer().withDefault(const Constant(1))();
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
  IntColumn get localRevision => integer().withDefault(const Constant(1))();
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
  TextColumn get productId => text().references(LocalProducts, #id, onDelete: KeyAction.cascade)();
  TextColumn get barcode => text()();
  TextColumn get barcodeType => text().withDefault(const Constant('CODE128'))();
  BoolColumn get isPrimary => boolean().withDefault(const Constant(false))();
  IntColumn get localRevision => integer().withDefault(const Constant(1))();
  TextColumn get syncStatus => text().withDefault(const Constant('SYNCED'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalInvoices extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text()();
  TextColumn get customerId => text().nullable()();
  TextColumn get createdBy => text().nullable()();
  TextColumn get deviceId => text().nullable()();
  TextColumn get invoiceType => text().withDefault(const Constant('GST_TAX_INVOICE'))();
  TextColumn get invoiceNumber => text().nullable()();
  TextColumn get tempLocalNumber => text()();
  TextColumn get financialYear => text().withDefault(const Constant('2026-27'))();
  TextColumn get status => text().withDefault(const Constant('DRAFT'))();
  DateTimeColumn get issueDate => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get dueDate => dateTime().nullable()();
  TextColumn get placeOfSupplyState => text().nullable()();
  BoolColumn get isInterState => boolean().withDefault(const Constant(false))();
  BoolColumn get isReverseCharge => boolean().withDefault(const Constant(false))();
  BoolColumn get isTaxInclusive => boolean().withDefault(const Constant(false))();
  IntColumn get subtotalPaise => integer().withDefault(const Constant(0))();
  IntColumn get itemDiscountPaise => integer().withDefault(const Constant(0))();
  TextColumn get discountType => text().withDefault(const Constant('AMOUNT'))();
  IntColumn get discountValue => integer().withDefault(const Constant(0))();
  IntColumn get invoiceDiscountPaise => integer().withDefault(const Constant(0))();
  IntColumn get taxablePaise => integer().withDefault(const Constant(0))();
  IntColumn get cgstPaise => integer().withDefault(const Constant(0))();
  IntColumn get sgstPaise => integer().withDefault(const Constant(0))();
  IntColumn get igstPaise => integer().withDefault(const Constant(0))();
  IntColumn get shippingPaise => integer().withDefault(const Constant(0))();
  IntColumn get otherChargesPaise => integer().withDefault(const Constant(0))();
  IntColumn get roundOffPaise => integer().withDefault(const Constant(0))();
  IntColumn get grandTotalPaise => integer().withDefault(const Constant(0))();
  IntColumn get paidPaise => integer().withDefault(const Constant(0))();
  IntColumn get balancePaise => integer().withDefault(const Constant(0))();
  TextColumn get notes => text().nullable()();
  TextColumn get terms => text().nullable()();
  DateTimeColumn get validityDate => dateTime().nullable()();
  TextColumn get referenceInvoiceId => text().nullable()();
  TextColumn get convertedFromId => text().nullable()();
  TextColumn get creditDebitReason => text().nullable()();
  TextColumn get customerSnapshotJson => text().nullable()();
  TextColumn get businessSnapshotJson => text().nullable()();
  TextColumn get templateSnapshotJson => text().nullable()();
  TextColumn get taxSummaryJson => text().nullable()();
  DateTimeColumn get finalizedAt => dateTime().nullable()();
  DateTimeColumn get cancelledAt => dateTime().nullable()();
  TextColumn get cancelReason => text().nullable()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get localRevision => integer().withDefault(const Constant(1))();
  TextColumn get syncStatus => text().withDefault(const Constant('PENDING'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalInvoiceItems extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text()();
  TextColumn get invoiceId => text().references(LocalInvoices, #id, onDelete: KeyAction.cascade)();
  TextColumn get productId => text().nullable()();
  IntColumn get lineOrder => integer().withDefault(const Constant(0))();
  TextColumn get itemName => text()();
  TextColumn get description => text().nullable()();
  TextColumn get sku => text().nullable()();
  TextColumn get hsnSac => text().nullable()();
  TextColumn get unitCode => text().nullable()();
  RealColumn get quantity => real().withDefault(const Constant(1.0))();
  IntColumn get unitPricePaise => integer().withDefault(const Constant(0))();
  TextColumn get discountType => text().withDefault(const Constant('AMOUNT'))();
  IntColumn get discountValue => integer().withDefault(const Constant(0))();
  IntColumn get discountPaise => integer().withDefault(const Constant(0))();
  BoolColumn get isTaxInclusive => boolean().withDefault(const Constant(false))();
  BoolColumn get isExempt => boolean().withDefault(const Constant(false))();
  IntColumn get gstRateBps => integer().withDefault(const Constant(0))();
  IntColumn get taxablePaise => integer().withDefault(const Constant(0))();
  IntColumn get cgstPaise => integer().withDefault(const Constant(0))();
  IntColumn get sgstPaise => integer().withDefault(const Constant(0))();
  IntColumn get igstPaise => integer().withDefault(const Constant(0))();
  IntColumn get lineTotalPaise => integer().withDefault(const Constant(0))();
  BoolColumn get isCustomItem => boolean().withDefault(const Constant(false))();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get localRevision => integer().withDefault(const Constant(1))();
  TextColumn get syncStatus => text().withDefault(const Constant('PENDING'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalInvoicePayments extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text()();
  TextColumn get invoiceId => text().references(LocalInvoices, #id, onDelete: KeyAction.cascade)();
  TextColumn get customerId => text().nullable()();
  TextColumn get recordedBy => text().nullable()();
  TextColumn get mode => text().withDefault(const Constant('CASH'))();
  IntColumn get amountPaise => integer()();
  BoolColumn get isRefund => boolean().withDefault(const Constant(false))();
  TextColumn get status => text().withDefault(const Constant('VERIFIED'))();
  TextColumn get paymentSource => text().withDefault(const Constant('LOCALLY_RECORDED'))();
  TextColumn get referenceNo => text().nullable()();
  TextColumn get idempotencyKey => text()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get paidAt => dateTime().withDefault(currentDateAndTime)();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get localRevision => integer().withDefault(const Constant(1))();
  TextColumn get syncStatus => text().withDefault(const Constant('PENDING'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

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

class SyncLogs extends Table {
  TextColumn get id => text()();
  TextColumn get operationId => text()();
  TextColumn get businessId => text()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get action => text()();
  TextColumn get status => text()();
  TextColumn get errorMessage => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class SyncConflicts extends Table {
  TextColumn get id => text()();
  TextColumn get operationId => text()();
  TextColumn get businessId => text()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get clientPayloadJson => text()();
  TextColumn get serverSnapshotJson => text()();
  TextColumn get status => text().withDefault(const Constant('OPEN'))();
  TextColumn get resolution => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get resolvedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class DeviceInformation extends Table {
  TextColumn get deviceUuid => text()();
  TextColumn get platform => text().withDefault(const Constant('ANDROID'))();
  TextColumn get appVersion => text().withDefault(const Constant('1.0.0'))();
  DateTimeColumn get lastHeartbeatAt => dateTime().nullable()();
  TextColumn get lastSyncCursor => text().nullable()();
  DateTimeColumn get registeredAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {deviceUuid};
}

class LocalInvoiceTemplates extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  TextColumn get presetKey => text().nullable()();
  TextColumn get pageSize => text().withDefault(const Constant('A4'))();
  TextColumn get orientation => text().withDefault(const Constant('PORTRAIT'))();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  TextColumn get activeVersionId => text().nullable()();
  IntColumn get activeVersionNumber => integer().withDefault(const Constant(1))();
  TextColumn get schemaJson => text()();
  TextColumn get logoLocalPath => text().nullable()();
  TextColumn get signatureLocalPath => text().nullable()();
  TextColumn get stampLocalPath => text().nullable()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get localRevision => integer().withDefault(const Constant(1))();
  TextColumn get syncStatus => text().withDefault(const Constant('PENDING'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalTemplateVersions extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text()();
  TextColumn get templateId => text().references(LocalInvoiceTemplates, #id, onDelete: KeyAction.cascade)();
  IntColumn get versionNumber => integer()();
  TextColumn get schemaJson => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalTemplateAssets extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text()();
  TextColumn get templateId => text().nullable()();
  TextColumn get assetType => text()(); // LOGO, SIGNATURE, STAMP
  TextColumn get localFilePath => text()();
  TextColumn get remoteUrl => text().nullable()();
  TextColumn get syncStatus => text().withDefault(const Constant('PENDING'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [
  LocalUsers,
  LocalBusinesses,
  LocalBusinessMembers,
  LocalBusinessSettings,
  LocalCustomers,
  LocalCustomerAddresses,
  LocalCategories,
  LocalUnits,
  LocalTaxRates,
  LocalProducts,
  LocalProductBarcodes,
  LocalInvoices,
  LocalInvoiceItems,
  LocalInvoicePayments,
  LocalInvoiceTemplates,
  LocalTemplateVersions,
  LocalTemplateAssets,
  SyncOutbox,
  SyncMeta,
  SyncLogs,
  SyncConflicts,
  DeviceInformation,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
        onCreate: (m) async {
          await m.createAll();
          await _createIndexes();
          await _seedDefaultUnitsAndTaxes();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(localUsers);
            await m.createTable(localBusinesses);
            await m.createTable(localBusinessMembers);
            await m.createTable(localBusinessSettings);
            await m.createTable(localCustomerAddresses);
            await m.createTable(localInvoices);
            await m.createTable(localInvoiceItems);
            await m.createTable(localInvoicePayments);
            await m.createTable(syncLogs);
            await m.createTable(syncConflicts);
            await m.createTable(deviceInformation);

            await m.addColumn(localCustomers, localCustomers.localRevision);
            await m.addColumn(localCategories, localCategories.localRevision);
            await m.addColumn(localUnits, localUnits.localRevision);
            await m.addColumn(localProducts, localProducts.localRevision);
            await m.addColumn(localProductBarcodes, localProductBarcodes.localRevision);
            await _createIndexes();
          }
          if (from >= 2 && from < 3) {
            await m.addColumn(localInvoices, localInvoices.discountType);
            await m.addColumn(localInvoices, localInvoices.discountValue);
            await m.addColumn(localInvoices, localInvoices.validityDate);
            await m.addColumn(localInvoices, localInvoices.referenceInvoiceId);
            await m.addColumn(localInvoices, localInvoices.convertedFromId);
            await m.addColumn(localInvoices, localInvoices.creditDebitReason);
            await m.addColumn(localInvoices, localInvoices.templateSnapshotJson);
            await m.addColumn(localInvoices, localInvoices.taxSummaryJson);
            await m.addColumn(localInvoices, localInvoices.finalizedAt);
            await m.addColumn(localInvoices, localInvoices.cancelledAt);
            await m.addColumn(localInvoices, localInvoices.cancelReason);

            await m.addColumn(localInvoiceItems, localInvoiceItems.discountType);
            await m.addColumn(localInvoiceItems, localInvoiceItems.discountValue);
            await m.addColumn(localInvoiceItems, localInvoiceItems.isExempt);
          }
          if (from < 4) {
            await m.createTable(localInvoiceTemplates);
            await m.createTable(localTemplateVersions);
            await m.createTable(localTemplateAssets);
            await customStatement(
              'CREATE INDEX IF NOT EXISTS idx_local_tpl_biz ON local_invoice_templates (business_id, is_default)',
            );
          }
        },
      );

  Future<void> _createIndexes() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_local_customers_biz_name ON local_customers (business_id, name)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_local_products_biz_name ON local_products (business_id, name)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_local_barcodes_biz_code ON local_product_barcodes (business_id, barcode)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_local_invoices_biz_status_updated ON local_invoices (business_id, status, updated_at)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_local_invoice_items_inv ON local_invoice_items (invoice_id, line_order)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_local_payments_biz_inv ON local_invoice_payments (business_id, invoice_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_sync_outbox_biz_status ON sync_outbox (business_id, status, created_at)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_sync_logs_biz_created ON sync_logs (business_id, created_at)',
    );
  }

  Future<bool> checkIntegrity() async {
    final rows = await customSelect('PRAGMA integrity_check').get();
    if (rows.isEmpty) return false;
    final firstVal = rows.first.data.values.first?.toString().toLowerCase();
    return firstVal == 'ok';
  }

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
