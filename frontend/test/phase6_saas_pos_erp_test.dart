import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_billing/core/database/app_database.dart';
import 'package:smart_billing/core/entitlements/entitlement_service.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('Drift schema v5 stores and isolates SaaS, POS, Suppliers, Expenses, Batches & Accounts', () async {
    expect(db.schemaVersion, 5);

    await db.into(db.localSubscriptions).insert(
          LocalSubscriptionsCompanion.insert(
            userId: 'user-1',
            planCode: const Value('PRO'),
            planName: const Value('Growth Pro'),
            entitlementsJson: Value(jsonEncode({'pos.advanced': true, 'accounting.basic': true})),
          ),
        );

    await db.into(db.localExpenses).insert(
          LocalExpensesCompanion.insert(
            id: 'exp-1',
            businessId: 'biz-a',
            title: 'Office Wi-Fi',
            amountPaise: 99900,
            expenseDate: '2027-01-01',
          ),
        );

    await db.into(db.localSuppliers).insert(
          LocalSuppliersCompanion.insert(
            id: 'sup-1',
            businessId: 'biz-a',
            name: 'Metro Distributors',
            currentBalancePaise: const Value(250000),
          ),
        );

    await db.into(db.localHeldCarts).insert(
          LocalHeldCartsCompanion.insert(
            id: 'cart-1',
            businessId: 'biz-a',
            cartTitle: 'Counter Table 3',
            itemsJson: Value(jsonEncode([
              {'itemName': 'Tea', 'quantity': 2, 'unitPricePaise': 2000}
            ])),
          ),
        );

    await db.into(db.localStockBatches).insert(
          LocalStockBatchesCompanion.insert(
            id: 'bat-1',
            businessId: 'biz-a',
            productId: 'prod-1',
            productName: 'Dolo 650',
            batchNumber: 'D650-A',
            expiryDate: const Value('2027-06-30'),
            quantity: const Value(45),
          ),
        );

    await db.into(db.localAccounts).insert(
          LocalAccountsCompanion.insert(
            id: 'acc-1',
            businessId: 'biz-a',
            code: '1001',
            name: 'Cash in Hand',
            accountType: 'ASSET',
            balancePaise: const Value(150000),
          ),
        );

    // Tenant Isolation checks across biz-a vs biz-b
    final expA = await (db.select(db.localExpenses)..where((t) => t.businessId.equals('biz-a'))).get();
    final expB = await (db.select(db.localExpenses)..where((t) => t.businessId.equals('biz-b'))).get();
    final supsA = await (db.select(db.localSuppliers)..where((t) => t.businessId.equals('biz-a'))).get();
    final cartsA = await (db.select(db.localHeldCarts)..where((t) => t.businessId.equals('biz-a'))).get();
    final batchesA = await (db.select(db.localStockBatches)..where((t) => t.businessId.equals('biz-a'))).get();
    final accsA = await (db.select(db.localAccounts)..where((t) => t.businessId.equals('biz-a'))).get();

    expect(expA.length, 1);
    expect(expB, isEmpty);
    expect(supsA.first.currentBalancePaise, 250000);
    expect(cartsA.first.cartTitle, 'Counter Table 3');
    expect(batchesA.first.batchNumber, 'D650-A');
    expect(accsA.first.balancePaise, 150000);
  });

  test('EntitlementState enforces plan gates and offline grace expiration cleanly', () {
    final activePro = EntitlementState(
      planCode: 'PRO',
      status: 'ACTIVE',
      syncedAt: DateTime.now(),
      entitlements: const {'billing.basic': true, 'pos.advanced': true, 'accounting.basic': true},
    );
    expect(activePro.hasFeature('pos.advanced'), true);
    expect(activePro.hasFeature('accounting.basic'), true);

    final expiredPastGrace = EntitlementState(
      planCode: 'PRO',
      status: 'EXPIRED',
      inGracePeriod: false,
      syncedAt: DateTime.now().subtract(const Duration(hours: 96)),
      entitlements: const {'billing.basic': true, 'pos.advanced': true},
    );
    expect(expiredPastGrace.hasFeature('pos.advanced'), false);
    expect(expiredPastGrace.hasFeature('billing.basic'), true);
  });
}
