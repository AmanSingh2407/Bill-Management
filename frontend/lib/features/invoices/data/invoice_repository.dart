import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../../business/domain/business_models.dart';
import '../../customers/domain/customer_models.dart';
import '../../synchronization/data/sync_repository.dart';
import '../domain/invoice_models.dart';

class InvoiceRepository {
  InvoiceRepository(
    this._db,
    this._dio,
    this._apiClient,
    this._storage,
    this._syncRepo,
  );

  final AppDatabase _db;
  final Dio _dio;
  final ApiClient _apiClient;
  final SecureStorageService _storage;
  final SyncRepository _syncRepo;

  Future<List<InvoiceDraftModel>> listLocalInvoices(
    String businessId, {
    String search = '',
    String status = 'ALL',
  }) async {
    final query = _db.select(_db.localInvoices)
      ..where((t) {
        Expression<bool> cond = t.businessId.equals(businessId) & t.deletedAt.isNull();
        if (status != 'ALL') {
          cond = cond & t.status.equals(status);
        }
        return cond;
      })
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);

    final rows = await query.get();
    final items = await (_db.select(_db.localInvoiceItems)
          ..where((t) => t.businessId.equals(businessId))
          ..orderBy([(t) => OrderingTerm.asc(t.lineOrder)]))
        .get();
    final payments = await (_db.select(_db.localInvoicePayments)
          ..where((t) => t.businessId.equals(businessId) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.paidAt)]))
        .get();

    final itemsByInv = <String, List<InvoiceItemDraft>>{};
    for (final it in items) {
      itemsByInv.putIfAbsent(it.invoiceId, () => []).add(
            InvoiceItemDraft(
              id: it.id,
              productId: it.productId,
              lineOrder: it.lineOrder,
              itemName: it.itemName,
              description: it.description,
              sku: it.sku,
              hsnSac: it.hsnSac,
              unitCode: it.unitCode,
              quantity: it.quantity,
              unitPricePaise: it.unitPricePaise,
              discountPaise: it.discountPaise,
              isTaxInclusive: it.isTaxInclusive,
              gstRateBps: it.gstRateBps,
              taxablePaise: it.taxablePaise,
              cgstPaise: it.cgstPaise,
              sgstPaise: it.sgstPaise,
              igstPaise: it.igstPaise,
              lineTotalPaise: it.lineTotalPaise,
              isCustomItem: it.isCustomItem,
            ),
          );
    }

    final paysByInv = <String, List<InvoicePaymentRecord>>{};
    for (final p in payments) {
      paysByInv.putIfAbsent(p.invoiceId, () => []).add(
            InvoicePaymentRecord(
              id: p.id,
              businessId: p.businessId,
              invoiceId: p.invoiceId,
              customerId: p.customerId,
              mode: p.mode,
              amountPaise: p.amountPaise,
              isRefund: p.isRefund,
              status: p.status,
              paymentSource: p.paymentSource,
              referenceNo: p.referenceNo,
              idempotencyKey: p.idempotencyKey,
              notes: p.notes,
              paidAt: p.paidAt,
              syncStatus: p.syncStatus,
            ),
          );
    }

    final term = search.trim().toLowerCase();
    return rows
        .map((r) {
          Map<String, dynamic>? custSnap;
          Map<String, dynamic>? bizSnap;
          try {
            if (r.customerSnapshotJson != null) {
              custSnap = jsonDecode(r.customerSnapshotJson!) as Map<String, dynamic>;
            }
            if (r.businessSnapshotJson != null) {
              bizSnap = jsonDecode(r.businessSnapshotJson!) as Map<String, dynamic>;
            }
          } catch (_) {}
          return InvoiceDraftModel(
            id: r.id,
            businessId: r.businessId,
            customerId: r.customerId,
            customerName: custSnap?['name'] as String?,
            invoiceType: r.invoiceType,
            invoiceNumber: r.invoiceNumber,
            tempLocalNumber: r.tempLocalNumber,
            financialYear: r.financialYear,
            status: r.status,
            issueDate: r.issueDate,
            dueDate: r.dueDate,
            placeOfSupplyState: r.placeOfSupplyState,
            isInterState: r.isInterState,
            isReverseCharge: r.isReverseCharge,
            isTaxInclusive: r.isTaxInclusive,
            subtotalPaise: r.subtotalPaise,
            itemDiscountPaise: r.itemDiscountPaise,
            invoiceDiscountPaise: r.invoiceDiscountPaise,
            taxablePaise: r.taxablePaise,
            cgstPaise: r.cgstPaise,
            sgstPaise: r.sgstPaise,
            igstPaise: r.igstPaise,
            shippingPaise: r.shippingPaise,
            otherChargesPaise: r.otherChargesPaise,
            roundOffPaise: r.roundOffPaise,
            grandTotalPaise: r.grandTotalPaise,
            paidPaise: r.paidPaise,
            balancePaise: r.balancePaise,
            notes: r.notes,
            terms: r.terms,
            customerSnapshot: custSnap,
            businessSnapshot: bizSnap,
            items: itemsByInv[r.id] ?? const [],
            payments: paysByInv[r.id] ?? const [],
            version: r.version,
            syncStatus: r.syncStatus,
            updatedAt: r.updatedAt,
          );
        })
        .where((inv) {
          if (term.isEmpty) return true;
          return inv.displayNumber.toLowerCase().contains(term) ||
              (inv.customerName?.toLowerCase().contains(term) ?? false) ||
              inv.items.any((it) => it.itemName.toLowerCase().contains(term));
        })
        .toList();
  }

  Future<InvoiceDraftModel?> getInvoiceById(String businessId, String invoiceId) async {
    final all = await listLocalInvoices(businessId);
    return all.where((i) => i.id == invoiceId).firstOrNull;
  }

  Future<void> reserveSequenceRange(String businessId, {String invoiceType = 'GST_TAX_INVOICE'}) async {
    if (!await _apiClient.isServerReachable()) return;
    try {
      final deviceId = await _storage.getDeviceUuid();
      final resp = await _dio.post(
        '/invoices/reserve-sequence',
        options: Options(headers: {'X-Business-Id': businessId}),
        data: {if (deviceId != null) 'deviceId': deviceId, 'invoiceType': invoiceType, 'blockSize': 25},
      );
      final data = resp.data['data'] as Map<String, dynamic>;
      await (_db.update(_db.localBusinesses)..where((t) => t.id.equals(businessId))).write(
        LocalBusinessesCompanion(
          reservedPrefix: Value(data['prefix'] as String?),
          reservedNextSeq: Value((data['start'] as num).toInt()),
          reservedEndSeq: Value((data['end'] as num).toInt()),
        ),
      );
    } catch (_) {}
  }

  Future<String> _allocateLocalIdentifier(String businessId, String prefixFallback) async {
    final deviceId = (await _storage.getDeviceUuid()) ?? const Uuid().v4();
    final shortDev = deviceId.replaceAll('-', '').substring(0, 4).toUpperCase();
    final biz = await (_db.select(_db.localBusinesses)..where((t) => t.id.equals(businessId)))
        .getSingleOrNull();

    if (biz != null && biz.reservedNextSeq <= biz.reservedEndSeq && biz.reservedEndSeq > 0) {
      final seq = biz.reservedNextSeq;
      await (_db.update(_db.localBusinesses)..where((t) => t.id.equals(businessId))).write(
        LocalBusinessesCompanion(reservedNextSeq: Value(seq + 1)),
      );
      final pfx = biz.reservedPrefix ?? prefixFallback;
      return 'DRAFT-$pfx-${seq.toString().padLeft(4, '0')}';
    }

    final existingCount = await (_db.select(_db.localInvoices)
          ..where((t) => t.businessId.equals(businessId)))
        .get();
    final nextNum = existingCount.length + 1;
    return 'DRAFT-$prefixFallback-$shortDev-${nextNum.toString().padLeft(3, '0')}';
  }

  Future<InvoiceDraftModel> saveDraft({
    required BusinessSummary business,
    String? existingId,
    int? baseVersion,
    required String invoiceType,
    CustomerModel? customer,
    required List<InvoiceItemDraft> items,
    bool isInterState = false,
    bool isReverseCharge = false,
    int invoiceDiscountPaise = 0,
    int shippingPaise = 0,
    int otherChargesPaise = 0,
    String? notes,
    String? terms,
  }) async {
    if (items.isEmpty) {
      throw const AppException('Add at least one item before saving an invoice draft.');
    }

    final isCreate = existingId == null;
    final id = existingId ?? const Uuid().v4();
    final deviceId = await _storage.getDeviceUuid();
    final existingRow = existingId != null
        ? await (_db.select(_db.localInvoices)..where((t) => t.id.equals(existingId)))
            .getSingleOrNull()
        : null;

    if (existingRow != null && existingRow.status != 'DRAFT') {
      throw const AppException('Finalized or cancelled invoices cannot be edited.');
    }

    final applyGst = invoiceType != 'NON_GST_INVOICE' && invoiceType != 'BILL_OF_SUPPLY';
    final calc = InvoiceCalculator.compute(
      items: items,
      isInterState: isInterState,
      applyGst: applyGst,
      invoiceDiscountPaise: invoiceDiscountPaise,
      shippingPaise: shippingPaise,
      otherChargesPaise: otherChargesPaise,
    );

    final tempNumber = existingRow?.tempLocalNumber ??
        await _allocateLocalIdentifier(business.id, business.invoicePrefix);

    final customerSnap = customer != null
        ? {
            'id': customer.id,
            'name': customer.name,
            'gstin': customer.gstin,
            'phone': customer.phone,
            'email': customer.email,
            'stateCode': customer.stateCode,
            'stateName': customer.stateName,
            'city': customer.city,
          }
        : null;

    final businessSnap = {
      'id': business.id,
      'name': business.name,
      'gstin': business.gstin,
      'stateCode': business.stateCode,
      'city': business.city,
      'invoicePrefix': business.invoicePrefix,
      'isGstEnabled': business.isGstEnabled,
    };

    final paidPaise = existingRow?.paidPaise ?? 0;
    final balancePaise = (calc.grandTotalPaise - paidPaise).clamp(0, 1 << 60);

    await _db.transaction(() async {
      await _db.into(_db.localInvoices).insertOnConflictUpdate(
            LocalInvoicesCompanion.insert(
              id: id,
              businessId: business.id,
              customerId: Value(customer?.id),
              deviceId: Value(deviceId),
              invoiceType: Value(invoiceType),
              tempLocalNumber: tempNumber,
              status: const Value('DRAFT'),
              issueDate: Value(existingRow?.issueDate ?? DateTime.now()),
              placeOfSupplyState: Value(customer?.stateCode ?? business.stateCode),
              isInterState: Value(isInterState),
              isReverseCharge: Value(isReverseCharge),
              subtotalPaise: Value(calc.subtotalPaise),
              itemDiscountPaise: Value(calc.itemDiscountPaise),
              invoiceDiscountPaise: Value(calc.invoiceDiscountPaise),
              taxablePaise: Value(calc.taxablePaise),
              cgstPaise: Value(calc.cgstPaise),
              sgstPaise: Value(calc.sgstPaise),
              igstPaise: Value(calc.igstPaise),
              shippingPaise: Value(calc.shippingPaise),
              otherChargesPaise: Value(calc.otherChargesPaise),
              roundOffPaise: Value(calc.roundOffPaise),
              grandTotalPaise: Value(calc.grandTotalPaise),
              paidPaise: Value(paidPaise),
              balancePaise: Value(balancePaise),
              notes: Value(notes),
              terms: Value(terms),
              customerSnapshotJson: Value(customerSnap != null ? jsonEncode(customerSnap) : null),
              businessSnapshotJson: Value(jsonEncode(businessSnap)),
              version: Value(baseVersion ?? existingRow?.version ?? 1),
              localRevision: Value((existingRow?.localRevision ?? 0) + 1),
              syncStatus: const Value('PENDING'),
              updatedAt: Value(DateTime.now()),
            ),
          );

      await (_db.delete(_db.localInvoiceItems)..where((t) => t.invoiceId.equals(id))).go();
      for (final item in calc.items) {
        await _db.into(_db.localInvoiceItems).insertOnConflictUpdate(
              LocalInvoiceItemsCompanion.insert(
                id: item.id,
                businessId: business.id,
                invoiceId: id,
                productId: Value(item.productId),
                lineOrder: Value(item.lineOrder),
                itemName: item.itemName,
                description: Value(item.description),
                sku: Value(item.sku),
                hsnSac: Value(item.hsnSac),
                unitCode: Value(item.unitCode),
                quantity: Value(item.quantity),
                unitPricePaise: Value(item.unitPricePaise),
                discountPaise: Value(item.discountPaise),
                isTaxInclusive: Value(item.isTaxInclusive),
                gstRateBps: Value(item.gstRateBps),
                taxablePaise: Value(item.taxablePaise),
                cgstPaise: Value(item.cgstPaise),
                sgstPaise: Value(item.sgstPaise),
                igstPaise: Value(item.igstPaise),
                lineTotalPaise: Value(item.lineTotalPaise),
                isCustomItem: Value(item.isCustomItem),
                syncStatus: const Value('PENDING'),
              ),
            );
      }

      await _syncRepo.enqueueOperation(
        businessId: business.id,
        entityType: 'invoice',
        entityId: id,
        action: isCreate ? 'CREATE' : 'UPDATE',
        baseVersion: isCreate ? null : (baseVersion ?? existingRow?.version),
        payload: {
          'id': id,
          if (customer != null) 'customerId': customer.id,
          if (deviceId != null) 'deviceId': deviceId,
          'invoiceType': invoiceType,
          'tempLocalNumber': tempNumber,
          'issueDate': (existingRow?.issueDate ?? DateTime.now()).toIso8601String().split('T').first,
          if (customer?.stateCode != null || business.stateCode != null)
            'placeOfSupplyState': customer?.stateCode ?? business.stateCode,
          'isInterState': isInterState,
          'isReverseCharge': isReverseCharge,
          'invoiceDiscountPaise': invoiceDiscountPaise,
          'shippingPaise': shippingPaise,
          'otherChargesPaise': otherChargesPaise,
          if (notes != null) 'notes': notes,
          if (terms != null) 'terms': terms,
          if (customerSnap != null) 'customerSnapshot': customerSnap,
          'businessSnapshot': businessSnap,
          'items': calc.items.map((e) => e.toJson()).toList(),
        },
      );
    });

    unawaited(_syncRepo.syncNow(business.id));
    return (await getInvoiceById(business.id, id))!;
  }

  Future<void> deleteDraft(String businessId, String invoiceId) async {
    final row = await (_db.select(_db.localInvoices)
          ..where((t) => t.id.equals(invoiceId) & t.businessId.equals(businessId)))
        .getSingleOrNull();
    if (row == null) return;
    if (row.status != 'DRAFT') {
      throw const AppException('Only DRAFT invoices can be deleted.');
    }

    await _db.transaction(() async {
      await (_db.update(_db.localInvoices)..where((t) => t.id.equals(invoiceId))).write(
        LocalInvoicesCompanion(
          deletedAt: Value(DateTime.now()),
          syncStatus: const Value('PENDING'),
          updatedAt: Value(DateTime.now()),
        ),
      );
      await _syncRepo.enqueueOperation(
        businessId: businessId,
        entityType: 'invoice',
        entityId: invoiceId,
        action: 'DELETE',
        payload: {'id': invoiceId},
      );
    });
    unawaited(_syncRepo.syncNow(businessId));
  }

  Future<InvoicePaymentRecord> recordPayment({
    required String businessId,
    required String invoiceId,
    String? customerId,
    required String mode,
    required int amountPaise,
    String? referenceNo,
    String? notes,
  }) async {
    if (amountPaise <= 0) {
      throw const AppException('Payment amount must be greater than zero.');
    }
    final id = const Uuid().v4();
    final idempotencyKey = const Uuid().v4();
    final now = DateTime.now();

    await _db.transaction(() async {
      final inv = await (_db.select(_db.localInvoices)
            ..where((t) => t.id.equals(invoiceId) & t.businessId.equals(businessId)))
          .getSingleOrNull();
      if (inv == null) {
        throw const AppException('Invoice not found locally.');
      }

      await _db.into(_db.localInvoicePayments).insert(
            LocalInvoicePaymentsCompanion.insert(
              id: id,
              businessId: businessId,
              invoiceId: invoiceId,
              customerId: Value(customerId ?? inv.customerId),
              mode: Value(mode),
              amountPaise: amountPaise,
              status: const Value('VERIFIED'),
              paymentSource: const Value('LOCALLY_RECORDED'),
              referenceNo: Value(referenceNo),
              idempotencyKey: idempotencyKey,
              notes: Value(notes),
              paidAt: Value(now),
              syncStatus: const Value('PENDING'),
            ),
          );

      final nextPaid = inv.paidPaise + amountPaise;
      final nextBalance = (inv.grandTotalPaise - nextPaid).clamp(0, 1 << 60);
      await (_db.update(_db.localInvoices)..where((t) => t.id.equals(invoiceId))).write(
        LocalInvoicesCompanion(
          paidPaise: Value(nextPaid),
          balancePaise: Value(nextBalance),
          updatedAt: Value(now),
        ),
      );

      await _syncRepo.enqueueOperation(
        businessId: businessId,
        entityType: 'payment',
        entityId: id,
        action: 'CREATE',
        payload: {
          'id': id,
          'invoiceId': invoiceId,
          if ((customerId ?? inv.customerId) != null) 'customerId': customerId ?? inv.customerId,
          'mode': mode,
          'amountPaise': amountPaise,
          'paymentSource': 'LOCAL_RECORDED',
          if (referenceNo != null && referenceNo.isNotEmpty) 'referenceNo': referenceNo,
          'idempotencyKey': idempotencyKey,
          if (notes != null && notes.isNotEmpty) 'notes': notes,
          'paidAt': now.toUtc().toIso8601String(),
        },
      );
    });

    unawaited(_syncRepo.syncNow(businessId));
    return InvoicePaymentRecord(
      id: id,
      businessId: businessId,
      invoiceId: invoiceId,
      customerId: customerId,
      mode: mode,
      amountPaise: amountPaise,
      paymentSource: 'LOCALLY_RECORDED',
      referenceNo: referenceNo,
      idempotencyKey: idempotencyKey,
      notes: notes,
      paidAt: now,
      syncStatus: 'PENDING',
    );
  }

  Future<List<InvoicePaymentRecord>> listPayments(String businessId) async {
    final rows = await (_db.select(_db.localInvoicePayments)
          ..where((t) => t.businessId.equals(businessId) & t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.desc(t.paidAt)]))
        .get();
    return rows
        .map((p) => InvoicePaymentRecord(
              id: p.id,
              businessId: p.businessId,
              invoiceId: p.invoiceId,
              customerId: p.customerId,
              mode: p.mode,
              amountPaise: p.amountPaise,
              isRefund: p.isRefund,
              status: p.status,
              paymentSource: p.paymentSource,
              referenceNo: p.referenceNo,
              idempotencyKey: p.idempotencyKey,
              notes: p.notes,
              paidAt: p.paidAt,
              syncStatus: p.syncStatus,
            ))
        .toList();
  }
}

final invoiceRepositoryProvider = Provider<InvoiceRepository>((ref) {
  return InvoiceRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(dioProvider),
    ref.watch(apiClientProvider),
    ref.watch(secureStorageProvider),
    ref.watch(syncRepositoryProvider),
  );
});
