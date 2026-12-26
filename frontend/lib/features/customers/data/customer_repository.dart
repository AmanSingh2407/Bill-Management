import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../synchronization/data/sync_repository.dart';
import '../domain/customer_models.dart';

class CustomerRepository {
  CustomerRepository(this._db, this._dio, this._apiClient, this._syncRepo);

  final AppDatabase _db;
  final Dio _dio;
  final ApiClient _apiClient;
  final SyncRepository _syncRepo;

  CustomerModel _fromLocal(LocalCustomer r) {
    final billing = CustomerModel.decodeAddress(r.billingAddressJson);
    final shipping = CustomerModel.decodeAddress(r.shippingAddressJson);
    return CustomerModel(
      id: r.id,
      businessId: r.businessId,
      name: r.name,
      customerType: r.customerType,
      companyName: r.companyName,
      phone: r.phone,
      email: r.email,
      gstin: r.gstin,
      openingBalancePaise: r.openingBalancePaise,
      currentBalancePaise: r.currentBalancePaise,
      notes: r.notes,
      city: r.city ?? billing?.city,
      stateName: r.stateName ?? billing?.stateName,
      stateCode: r.stateCode ?? billing?.stateCode,
      billingAddress: billing,
      shippingAddress: shipping,
      isActive: r.isActive,
      version: r.version,
      syncStatus: r.syncStatus,
      outstandingPaise: r.currentBalancePaise,
    );
  }

  Future<List<CustomerModel>> listLocalCustomers(
    String businessId, {
    String search = '',
    String customerType = 'ALL',
    bool? isActive = true,
    String sortBy = 'name',
  }) async {
    final query = _db.select(_db.localCustomers)
      ..where((t) {
        Expression<bool> cond = t.businessId.equals(businessId);
        if (isActive != null) {
          cond = cond & t.isActive.equals(isActive);
        }
        if (customerType != 'ALL') {
          cond = cond & t.customerType.equals(customerType);
        }
        return cond;
      });

    if (sortBy == 'balance_desc') {
      query.orderBy([(t) => OrderingTerm.desc(t.currentBalancePaise)]);
    } else if (sortBy == 'recent') {
      query.orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    } else {
      query.orderBy([(t) => OrderingTerm.asc(t.name)]);
    }

    final rows = await query.get();
    final term = search.trim().toLowerCase();
    final filtered = term.isEmpty
        ? rows
        : rows.where((r) {
            return r.name.toLowerCase().contains(term) ||
                (r.companyName?.toLowerCase().contains(term) ?? false) ||
                (r.phone?.toLowerCase().contains(term) ?? false) ||
                (r.email?.toLowerCase().contains(term) ?? false) ||
                (r.gstin?.toLowerCase().contains(term) ?? false) ||
                (r.city?.toLowerCase().contains(term) ?? false);
          });
    return filtered.map(_fromLocal).toList();
  }

  Future<void> refreshFromRemote(String businessId) async {
    if (!await _apiClient.isServerReachable()) return;
    try {
      final resp = await _dio.get(
        '/customers',
        queryParameters: {'limit': 100, 'isActive': 'all'},
        options: Options(headers: {'X-Business-Id': businessId}),
      );
      final items = resp.data['data']['items'] as List<dynamic>;
      for (final raw in items) {
        final m = CustomerModel.fromJson(raw as Map<String, dynamic>);
        final existing = await (_db.select(_db.localCustomers)
              ..where((t) => t.id.equals(m.id)))
            .getSingleOrNull();
        if (existing != null && existing.syncStatus != 'SYNCED') continue;

        await _db.into(_db.localCustomers).insertOnConflictUpdate(
              LocalCustomersCompanion.insert(
                id: m.id,
                businessId: businessId,
                name: m.name,
                customerType: Value(m.customerType),
                companyName: Value(m.companyName),
                phone: Value(m.phone),
                email: Value(m.email),
                gstin: Value(m.gstin),
                openingBalancePaise: Value(m.openingBalancePaise),
                currentBalancePaise: Value(m.currentBalancePaise),
                notes: Value(m.notes),
                city: Value(m.city),
                stateName: Value(m.stateName),
                stateCode: Value(m.stateCode),
                billingAddressJson: Value(
                    m.billingAddress != null ? jsonEncode(m.billingAddress!.toJson()) : existing?.billingAddressJson),
                shippingAddressJson: Value(
                    m.shippingAddress != null ? jsonEncode(m.shippingAddress!.toJson()) : existing?.shippingAddressJson),
                isActive: Value(m.isActive),
                version: Value(m.version),
                syncStatus: const Value('SYNCED'),
              ),
            );
      }
    } catch (_) {
      // Offline fallback already returns cached Drift records.
    }
  }

  Future<CustomerModel> saveCustomer({
    required String businessId,
    String? existingId,
    int? baseVersion,
    required String name,
    required String customerType,
    String? companyName,
    String? phone,
    String? email,
    String? gstin,
    String? notes,
    CustomerAddressModel? billingAddress,
    CustomerAddressModel? shippingAddress,
    bool allowDuplicate = false,
  }) async {
    final isCreate = existingId == null;
    final id = existingId ?? const Uuid().v4();

    if (isCreate && !allowDuplicate) {
      final locals = await listLocalCustomers(businessId, isActive: null);
      if (gstin != null && gstin.isNotEmpty) {
        final dupGst = locals.where((c) => c.gstin?.toUpperCase() == gstin.toUpperCase()).firstOrNull;
        if (dupGst != null) {
          throw AppException(
            'Customer "${dupGst.name}" already uses GSTIN $gstin',
            code: 'DUPLICATE_CUSTOMER',
          );
        }
      }
      if (phone != null && phone.isNotEmpty) {
        final dupPhone = locals
            .where((c) => c.phone == phone && c.name.toLowerCase() == name.toLowerCase())
            .firstOrNull;
        if (dupPhone != null) {
          throw AppException(
            'Customer "${dupPhone.name}" with mobile $phone already exists',
            code: 'DUPLICATE_CUSTOMER',
          );
        }
      }
    }

    final payload = <String, dynamic>{
      'id': id,
      'name': name,
      'customerType': customerType,
      if (companyName != null && companyName.isNotEmpty) 'companyName': companyName,
      if (phone != null && phone.isNotEmpty) 'phone': phone,
      if (email != null && email.isNotEmpty) 'email': email,
      if (gstin != null && gstin.isNotEmpty) 'gstin': gstin.toUpperCase(),
      if (notes != null && notes.isNotEmpty) 'notes': notes,
      if (billingAddress != null) 'billingAddress': billingAddress.toJson(),
      if (shippingAddress != null) 'shippingAddress': shippingAddress.toJson(),
      'allowDuplicate': allowDuplicate,
    };

    // Write locally first (offline-first)
    await _db.into(_db.localCustomers).insertOnConflictUpdate(
          LocalCustomersCompanion.insert(
            id: id,
            businessId: businessId,
            name: name,
            customerType: Value(customerType),
            companyName: Value(companyName),
            phone: Value(phone),
            email: Value(email),
            gstin: Value(gstin?.toUpperCase()),
            notes: Value(notes),
            billingAddressJson:
                Value(billingAddress != null ? jsonEncode(billingAddress.toJson()) : null),
            shippingAddressJson:
                Value(shippingAddress != null ? jsonEncode(shippingAddress.toJson()) : null),
            city: Value(billingAddress?.city),
            stateName: Value(billingAddress?.stateName),
            stateCode: Value(billingAddress?.stateCode),
            isActive: const Value(true),
            version: Value(baseVersion ?? 1),
            syncStatus: const Value('PENDING'),
            updatedAt: Value(DateTime.now()),
          ),
        );

    await _syncRepo.enqueueOperation(
      businessId: businessId,
      entityType: 'customer',
      entityId: id,
      action: isCreate ? 'CREATE' : 'UPDATE',
      baseVersion: isCreate ? null : baseVersion,
      payload: payload,
    );

    // Trigger background sync without blocking offline UI responsiveness.
    unawaited(_syncRepo.syncNow(businessId));
    final row = await (_db.select(_db.localCustomers)..where((t) => t.id.equals(id))).getSingle();
    return _fromLocal(row);
  }

  Future<CustomerModel> getCustomerDetail(String businessId, String customerId) async {
    if (await _apiClient.isServerReachable()) {
      try {
        final resp = await _dio.get(
          '/customers/$customerId',
          options: Options(headers: {'X-Business-Id': businessId}),
        );
        final remote = CustomerModel.fromJson(resp.data['data'] as Map<String, dynamic>);
        await _db.into(_db.localCustomers).insertOnConflictUpdate(
              LocalCustomersCompanion.insert(
                id: remote.id,
                businessId: businessId,
                name: remote.name,
                customerType: Value(remote.customerType),
                companyName: Value(remote.companyName),
                phone: Value(remote.phone),
                email: Value(remote.email),
                gstin: Value(remote.gstin),
                currentBalancePaise: Value(remote.currentBalancePaise),
                notes: Value(remote.notes),
                city: Value(remote.city),
                stateName: Value(remote.stateName),
                stateCode: Value(remote.stateCode),
                billingAddressJson: Value(remote.billingAddress != null
                    ? jsonEncode(remote.billingAddress!.toJson())
                    : null),
                shippingAddressJson: Value(remote.shippingAddress != null
                    ? jsonEncode(remote.shippingAddress!.toJson())
                    : null),
                isActive: Value(remote.isActive),
                version: Value(remote.version),
                syncStatus: const Value('SYNCED'),
              ),
            );
        return remote;
      } catch (_) {}
    }

    final local = await (_db.select(_db.localCustomers)
          ..where((t) => t.id.equals(customerId) & t.businessId.equals(businessId)))
        .getSingle();
    return _fromLocal(local);
  }

  Future<void> deactivateCustomer(String businessId, String customerId) async {
    await (_db.update(_db.localCustomers)
          ..where((t) => t.id.equals(customerId) & t.businessId.equals(businessId)))
        .write(LocalCustomersCompanion(
      isActive: const Value(false),
      deletedAt: Value(DateTime.now()),
      syncStatus: const Value('PENDING'),
    ));

    await _syncRepo.enqueueOperation(
      businessId: businessId,
      entityType: 'customer',
      entityId: customerId,
      action: 'DELETE',
      payload: {'id': customerId},
    );
    unawaited(_syncRepo.syncNow(businessId));
  }

  Future<void> restoreCustomer(String businessId, String customerId) async {
    if (await _apiClient.isServerReachable()) {
      await _dio.post(
        '/customers/$customerId/restore',
        options: Options(headers: {'X-Business-Id': businessId}),
      );
    }
    await (_db.update(_db.localCustomers)
          ..where((t) => t.id.equals(customerId) & t.businessId.equals(businessId)))
        .write(const LocalCustomersCompanion(
      isActive: Value(true),
      deletedAt: Value(null),
      syncStatus: Value('SYNCED'),
    ));
  }

  Future<List<CustomerLedgerEntry>> getLedger(String businessId, String customerId) async {
    if (!await _apiClient.isServerReachable()) return const [];
    final resp = await _dio.get(
      '/customers/$customerId/ledger',
      options: Options(headers: {'X-Business-Id': businessId}),
    );
    final rows = resp.data['data'] as List<dynamic>;
    return rows
        .map((e) => CustomerLedgerEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Map<String, dynamic>>> getInvoices(String businessId, String customerId) async {
    if (!await _apiClient.isServerReachable()) return const [];
    final resp = await _dio.get(
      '/customers/$customerId/invoices',
      options: Options(headers: {'X-Business-Id': businessId}),
    );
    return (resp.data['data'] as List<dynamic>).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> bulkImportCsv(String businessId, String csvText) async {
    try {
      final resp = await _dio.post(
        '/customers/bulk-import',
        options: Options(headers: {'X-Business-Id': businessId}),
        data: {'csv': csvText},
      );
      await refreshFromRemote(businessId);
      return resp.data['data'] as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _apiClient.mapDioError(e);
    }
  }

  Future<String> exportCsv(String businessId) async {
    if (await _apiClient.isServerReachable()) {
      final resp = await _dio.get<String>(
        '/customers/export',
        options: Options(
          headers: {'X-Business-Id': businessId},
          responseType: ResponseType.plain,
        ),
      );
      return resp.data ?? '';
    }
    final local = await listLocalCustomers(businessId, isActive: null);
    final buf = StringBuffer('name,customer_type,mobile,email,gstin,city,active\n');
    for (final c in local) {
      buf.writeln(
          '"${c.name}",${c.customerType},"${c.phone ?? ''}","${c.email ?? ''}","${c.gstin ?? ''}","${c.city ?? ''}",${c.isActive}');
    }
    return buf.toString();
  }
}

final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  return CustomerRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(dioProvider),
    ref.watch(apiClientProvider),
    ref.watch(syncRepositoryProvider),
  );
});
