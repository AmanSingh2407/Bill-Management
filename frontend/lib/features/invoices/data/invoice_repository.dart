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
import '../../gst/domain/gst_engine.dart';
import '../../synchronization/data/sync_repository.dart';
import '../domain/invoice_models.dart';
import '../domain/invoice_template_config.dart';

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
    String invoiceType = 'ALL',
    String sortBy = 'UPDATED_DESC',
    DateTime? fromDate,
    DateTime? toDate,
  }) async {
    final query = _db.select(_db.localInvoices)
      ..where((t) {
        Expression<bool> cond = t.businessId.equals(businessId) & t.deletedAt.isNull();
        if (invoiceType != 'ALL') {
          cond = cond & t.invoiceType.equals(invoiceType);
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
              discountType: it.discountType,
              discountValue: it.discountValue,
              discountPaise: it.discountPaise,
              isTaxInclusive: it.isTaxInclusive,
              isExempt: it.isExempt,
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

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final term = search.trim().toLowerCase();

    final mapped = rows.map((r) {
      Map<String, dynamic>? custSnap;
      Map<String, dynamic>? bizSnap;
      Map<String, dynamic>? tplSnap;
      List<Map<String, dynamic>> taxSum = const [];
      try {
        if (r.customerSnapshotJson != null) {
          custSnap = jsonDecode(r.customerSnapshotJson!) as Map<String, dynamic>;
        }
        if (r.businessSnapshotJson != null) {
          bizSnap = jsonDecode(r.businessSnapshotJson!) as Map<String, dynamic>;
        }
        if (r.templateSnapshotJson != null) {
          tplSnap = jsonDecode(r.templateSnapshotJson!) as Map<String, dynamic>;
        }
        if (r.taxSummaryJson != null) {
          taxSum = (jsonDecode(r.taxSummaryJson!) as List<dynamic>)
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList();
        }
      } catch (_) {}

      var effectiveStatus = r.status;
      if ((effectiveStatus == 'UNPAID' || effectiveStatus == 'PARTIALLY_PAID') &&
          r.balancePaise > 0 &&
          r.dueDate != null &&
          r.dueDate!.isBefore(today)) {
        effectiveStatus = 'OVERDUE';
      }

      return InvoiceDraftModel(
        id: r.id,
        businessId: r.businessId,
        customerId: r.customerId,
        customerName: custSnap?['name'] as String?,
        invoiceType: r.invoiceType,
        invoiceNumber: r.invoiceNumber,
        tempLocalNumber: r.tempLocalNumber,
        financialYear: r.financialYear,
        status: effectiveStatus,
        issueDate: r.issueDate,
        dueDate: r.dueDate,
        validityDate: r.validityDate,
        placeOfSupplyState: r.placeOfSupplyState,
        isInterState: r.isInterState,
        isReverseCharge: r.isReverseCharge,
        isTaxInclusive: r.isTaxInclusive,
        subtotalPaise: r.subtotalPaise,
        itemDiscountPaise: r.itemDiscountPaise,
        discountType: r.discountType,
        discountValue: r.discountValue,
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
        referenceInvoiceId: r.referenceInvoiceId,
        convertedFromId: r.convertedFromId,
        creditDebitReason: r.creditDebitReason,
        customerSnapshot: custSnap,
        businessSnapshot: bizSnap,
        templateSnapshot: tplSnap,
        taxSummary: taxSum,
        items: itemsByInv[r.id] ?? const [],
        payments: paysByInv[r.id] ?? const [],
        finalizedAt: r.finalizedAt,
        cancelledAt: r.cancelledAt,
        cancelReason: r.cancelReason,
        version: r.version,
        syncStatus: r.syncStatus,
        updatedAt: r.updatedAt,
      );
    }).where((inv) {
      if (status != 'ALL' && inv.status != status) return false;
      if (fromDate != null && inv.issueDate.isBefore(fromDate)) return false;
      if (toDate != null && inv.issueDate.isAfter(toDate.add(const Duration(days: 1)))) {
        return false;
      }
      if (term.isEmpty) return true;
      return inv.displayNumber.toLowerCase().contains(term) ||
          (inv.customerName?.toLowerCase().contains(term) ?? false) ||
          inv.items.any((it) => it.itemName.toLowerCase().contains(term));
    }).toList();

    switch (sortBy) {
      case 'AMOUNT_DESC':
        mapped.sort((a, b) => b.grandTotalPaise.compareTo(a.grandTotalPaise));
        break;
      case 'AMOUNT_ASC':
        mapped.sort((a, b) => a.grandTotalPaise.compareTo(b.grandTotalPaise));
        break;
      case 'DATE_DESC':
        mapped.sort((a, b) => b.issueDate.compareTo(a.issueDate));
        break;
      default:
        break;
    }
    return mapped;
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
    String? placeOfSupplyState,
    bool? isInterState,
    bool isReverseCharge = false,
    bool isTaxInclusive = false,
    String discountType = 'AMOUNT',
    int discountValue = 0,
    int shippingPaise = 0,
    int otherChargesPaise = 0,
    DateTime? issueDate,
    DateTime? dueDate,
    DateTime? validityDate,
    String? notes,
    String? terms,
    String? referenceInvoiceId,
    String? convertedFromId,
    String? creditDebitReason,
    InvoiceTemplateConfig? templateConfig,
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

    final localBiz = await (_db.select(_db.localBusinesses)
          ..where((t) => t.id.equals(business.id)))
        .getSingleOrNull();
    final localSettings = await (_db.select(_db.localBusinessSettings)
          ..where((t) => t.businessId.equals(business.id)))
        .getSingleOrNull();

    final calc = GstEngine.calculate(
      items: items,
      invoiceType: invoiceType,
      isGstEnabled: business.isGstEnabled,
      registrationType: localBiz?.registrationType ??
          (business.isGstEnabled ? 'REGULAR' : 'UNREGISTERED'),
      supplierStateCode: business.stateCode ?? localBiz?.stateCode,
      placeOfSupplyState: placeOfSupplyState ?? customer?.stateCode,
      customerStateCode: customer?.stateCode,
      isInterState: isInterState,
      isTaxInclusive: isTaxInclusive,
      invoiceDiscountType: discountType,
      invoiceDiscountValue: discountValue,
      shippingPaise: shippingPaise,
      otherChargesPaise: otherChargesPaise,
      enableRoundOff: localSettings?.enableRoundOff ?? true,
    );

    final prefix = invoiceType == 'QUOTATION'
        ? (localSettings?.quotationPrefix ?? 'QTN')
        : (invoiceType == 'PAYMENT_RECEIPT'
            ? (localSettings?.receiptPrefix ?? 'RCPT')
            : business.invoicePrefix);
    final tempNumber =
        existingRow?.tempLocalNumber ?? await _allocateLocalIdentifier(business.id, prefix);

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
      'stateCode': business.stateCode ?? localBiz?.stateCode,
      'stateName': localBiz?.stateName,
      'addressLine1': localBiz?.addressLine1,
      'city': business.city ?? localBiz?.city,
      'invoicePrefix': prefix,
      'isGstEnabled': business.isGstEnabled,
      'bankName': localSettings?.bankName ?? localBiz?.bankName,
      'bankAccountNumber': localSettings?.bankAccountNumber ?? localBiz?.bankAccountNumber,
      'bankIfsc': localSettings?.bankIfsc ?? localBiz?.bankIfsc,
      'upiId': localSettings?.upiId ?? localBiz?.upiId,
    };

    final tplJson = (templateConfig ?? const InvoiceTemplateConfig()).toJson();
    final taxSumList = calc.taxSummary
        .map((r) => {
              'hsnSac': r.hsnSac,
              'taxRateBps': r.taxRateBps,
              'taxablePaise': r.taxablePaise,
              'cgstPaise': r.cgstPaise,
              'sgstPaise': r.sgstPaise,
              'igstPaise': r.igstPaise,
              'cessPaise': r.cessPaise,
              'totalTaxPaise': r.totalTaxPaise,
            })
        .toList();

    final effectiveIssueDate = issueDate ?? existingRow?.issueDate ?? DateTime.now();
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
              issueDate: Value(effectiveIssueDate),
              dueDate: Value(dueDate ?? existingRow?.dueDate),
              validityDate: Value(validityDate ?? existingRow?.validityDate),
              placeOfSupplyState:
                  Value(calc.placeOfSupplyState ?? customer?.stateCode ?? business.stateCode),
              isInterState: Value(calc.isInterState),
              isReverseCharge: Value(isReverseCharge),
              isTaxInclusive: Value(isTaxInclusive),
              subtotalPaise: Value(calc.subtotalPaise),
              itemDiscountPaise: Value(calc.itemDiscountPaise),
              discountType: Value(calc.invoiceDiscountType),
              discountValue: Value(calc.invoiceDiscountValue),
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
              referenceInvoiceId: Value(referenceInvoiceId ?? existingRow?.referenceInvoiceId),
              convertedFromId: Value(convertedFromId ?? existingRow?.convertedFromId),
              creditDebitReason: Value(creditDebitReason ?? existingRow?.creditDebitReason),
              customerSnapshotJson: Value(customerSnap != null ? jsonEncode(customerSnap) : null),
              businessSnapshotJson: Value(jsonEncode(businessSnap)),
              templateSnapshotJson: Value(jsonEncode(tplJson)),
              taxSummaryJson: Value(jsonEncode(taxSumList)),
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
                discountType: Value(item.discountType),
                discountValue: Value(item.discountValue),
                discountPaise: Value(item.discountPaise),
                isTaxInclusive: Value(item.isTaxInclusive),
                isExempt: Value(item.isExempt),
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
          'issueDate': effectiveIssueDate.toIso8601String().split('T').first,
          if (dueDate != null) 'dueDate': dueDate.toIso8601String().split('T').first,
          if (validityDate != null)
            'validityDate': validityDate.toIso8601String().split('T').first,
          if (calc.placeOfSupplyState != null) 'placeOfSupplyState': calc.placeOfSupplyState,
          'isInterState': calc.isInterState,
          'isReverseCharge': isReverseCharge,
          'isTaxInclusive': isTaxInclusive,
          'discountType': calc.invoiceDiscountType,
          'discountValue': calc.invoiceDiscountValue,
          'invoiceDiscountPaise': calc.invoiceDiscountPaise,
          'shippingPaise': calc.shippingPaise,
          'otherChargesPaise': calc.otherChargesPaise,
          if (notes != null) 'notes': notes,
          if (terms != null) 'terms': terms,
          if (referenceInvoiceId != null) 'referenceInvoiceId': referenceInvoiceId,
          if (creditDebitReason != null) 'creditDebitReason': creditDebitReason,
          if (customerSnap != null) 'customerSnapshot': customerSnap,
          'businessSnapshot': businessSnap,
          'templateSnapshot': tplJson,
          'items': calc.items.map((e) => e.toJson()).toList(),
        },
      );
    });

    unawaited(_syncRepo.syncNow(business.id));
    return (await getInvoiceById(business.id, id))!;
  }

  Future<InvoiceDraftModel> finalizeInvoice(String businessId, String invoiceId) async {
    final reachable = await _apiClient.isServerReachable();
    if (!reachable) {
      throw const AppException(
        'Internet connection is required to finalize an invoice and assign an official sequential number. Your draft is safely stored offline.',
      );
    }

    await _syncRepo.syncNow(businessId);

    try {
      final resp = await _dio.post(
        '/invoices/$invoiceId/finalize',
        options: Options(
          headers: {
            'X-Business-Id': businessId,
            'Idempotency-Key': 'fin-$invoiceId',
          },
        ),
        data: {},
      );
      final data = resp.data['data'] as Map<String, dynamic>;
      final invNum = data['invoice_number'] as String?;
      final status = (data['status'] as String?) ?? 'UNPAID';
      final finalizedAt = data['finalized_at'] != null
          ? DateTime.tryParse('${data['finalized_at']}')
          : DateTime.now();

      await (_db.update(_db.localInvoices)..where((t) => t.id.equals(invoiceId))).write(
        LocalInvoicesCompanion(
          invoiceNumber: Value(invNum),
          status: Value(status),
          grandTotalPaise: Value((data['grand_total_paise'] as num?)?.toInt() ?? 0),
          balancePaise: Value((data['balance_paise'] as num?)?.toInt() ?? 0),
          taxablePaise: Value((data['taxable_paise'] as num?)?.toInt() ?? 0),
          cgstPaise: Value((data['cgst_paise'] as num?)?.toInt() ?? 0),
          sgstPaise: Value((data['sgst_paise'] as num?)?.toInt() ?? 0),
          igstPaise: Value((data['igst_paise'] as num?)?.toInt() ?? 0),
          roundOffPaise: Value((data['round_off_paise'] as num?)?.toInt() ?? 0),
          finalizedAt: Value(finalizedAt),
          version: Value((data['version'] as num?)?.toInt() ?? 2),
          syncStatus: const Value('SYNCED'),
          updatedAt: Value(DateTime.now()),
        ),
      );
      return (await getInvoiceById(businessId, invoiceId))!;
    } on DioException catch (e) {
      throw _apiClient.mapDioError(e);
    }
  }

  Future<InvoiceDraftModel> cancelInvoice(
    String businessId,
    String invoiceId, {
    required String reason,
  }) async {
    final reachable = await _apiClient.isServerReachable();
    if (!reachable) {
      throw const AppException(
        'Server connection required to cancel a finalized invoice and maintain audit sequence.',
      );
    }
    try {
      await _dio.post(
        '/invoices/$invoiceId/cancel',
        options: Options(headers: {'X-Business-Id': businessId}),
        data: {'reason': reason},
      );
      await (_db.update(_db.localInvoices)..where((t) => t.id.equals(invoiceId))).write(
        LocalInvoicesCompanion(
          status: const Value('CANCELLED'),
          cancelledAt: Value(DateTime.now()),
          cancelReason: Value(reason),
          balancePaise: const Value(0),
          syncStatus: const Value('SYNCED'),
          updatedAt: Value(DateTime.now()),
        ),
      );
      return (await getInvoiceById(businessId, invoiceId))!;
    } on DioException catch (e) {
      throw _apiClient.mapDioError(e);
    }
  }

  Future<InvoiceDraftModel> createLinkedNote({
    required BusinessSummary business,
    required InvoiceDraftModel originalInvoice,
    required String noteType, // CREDIT_NOTE or DEBIT_NOTE
    required List<InvoiceItemDraft> items,
    required String reason,
    bool finalizeNow = true,
  }) async {
    final reachable = await _apiClient.isServerReachable();
    if (reachable) {
      final path = noteType == 'DEBIT_NOTE'
          ? '/invoices/${originalInvoice.id}/debit-notes'
          : '/invoices/${originalInvoice.id}/credit-notes';
      try {
        final resp = await _dio.post(
          path,
          options: Options(headers: {'X-Business-Id': business.id}),
          data: {
            'reason': reason,
            'finalize': finalizeNow,
            'items': items.map((e) => e.toJson()).toList(),
          },
        );
        await _syncRepo.syncNow(business.id);
        final created = resp.data['data'] as Map<String, dynamic>;
        final createdId = created['id'] as String?;
        if (createdId != null) {
          final fetched = await getInvoiceById(business.id, createdId);
          if (fetched != null) return fetched;
        }
      } on DioException catch (e) {
        throw _apiClient.mapDioError(e);
      }
    }

    CustomerModel? customer;
    if (originalInvoice.customerSnapshot != null) {
      final cs = originalInvoice.customerSnapshot!;
      customer = CustomerModel(
        id: (cs['id'] as String?) ?? originalInvoice.customerId ?? const Uuid().v4(),
        businessId: business.id,
        name: (cs['name'] as String?) ?? 'Customer',
        gstin: cs['gstin'] as String?,
        phone: cs['phone'] as String?,
        email: cs['email'] as String?,
        stateCode: cs['stateCode'] as String?,
        stateName: cs['stateName'] as String?,
        city: cs['city'] as String?,
      );
    }

    return saveDraft(
      business: business,
      invoiceType: noteType,
      customer: customer,
      items: items,
      placeOfSupplyState: originalInvoice.placeOfSupplyState,
      isInterState: originalInvoice.isInterState,
      referenceInvoiceId: originalInvoice.id,
      creditDebitReason: reason,
      notes: reason,
    );
  }

  Future<InvoiceDraftModel> convertQuotation(
    String businessId,
    String quotationId, {
    bool finalize = false,
  }) async {
    final reachable = await _apiClient.isServerReachable();
    if (!reachable) {
      throw const AppException(
        'Server connection required to convert a quotation into an official tax invoice.',
      );
    }
    await _syncRepo.syncNow(businessId);
    try {
      final resp = await _dio.post(
        '/quotations/$quotationId/convert',
        options: Options(headers: {'X-Business-Id': businessId}),
        data: {'finalize': finalize},
      );
      await _syncRepo.syncNow(businessId);
      final data = resp.data['data'] as Map<String, dynamic>;
      final invId = data['id'] as String;
      final local = await getInvoiceById(businessId, invId);
      if (local != null) return local;
      throw const AppException('Converted invoice synchronized; please refresh list.');
    } on DioException catch (e) {
      throw _apiClient.mapDioError(e);
    }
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
