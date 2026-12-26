import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../domain/business_models.dart';

class BusinessRepository {
  BusinessRepository(this._db, this._dio, this._apiClient, this._storage);

  final AppDatabase _db;
  final Dio _dio;
  final ApiClient _apiClient;
  final SecureStorageService _storage;

  BusinessSummary _fromLocal(LocalBusinessesData r) {
    List<String> perms = const [];
    try {
      final decoded = jsonDecode(r.permissionsJson) as List<dynamic>;
      perms = decoded.map((e) => e.toString()).toList();
    } catch (_) {}
    return BusinessSummary(
      id: r.id,
      name: r.name,
      category: r.category,
      role: r.role,
      permissions: perms,
      isGstEnabled: r.isGstEnabled,
      gstin: r.gstin,
      invoicePrefix: r.invoicePrefix,
      city: r.city,
      stateCode: r.stateCode,
    );
  }

  Future<List<BusinessSummary>> listLocalBusinesses() async {
    final rows = await (_db.select(_db.localBusinesses)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
    return rows.map(_fromLocal).toList();
  }

  Future<void> _cacheBusinesses(List<BusinessSummary> items, {String? currentUserId}) async {
    for (final b in items) {
      await _db.into(_db.localBusinesses).insertOnConflictUpdate(
            LocalBusinessesCompanion.insert(
              id: b.id,
              ownerId: currentUserId ?? 'local',
              name: b.name,
              category: Value(b.category),
              isGstEnabled: Value(b.isGstEnabled),
              gstin: Value(b.gstin),
              stateCode: Value(b.stateCode),
              invoicePrefix: Value(b.invoicePrefix),
              city: Value(b.city),
              role: Value(b.role),
              permissionsJson: Value(jsonEncode(b.permissions)),
              syncStatus: const Value('SYNCED'),
              updatedAt: Value(DateTime.now()),
            ),
          );
      await _db.into(_db.localBusinessSettings).insertOnConflictUpdate(
            LocalBusinessSettingsCompanion.insert(
              businessId: b.id,
              invoicePrefix: Value(b.invoicePrefix),
              syncStatus: const Value('SYNCED'),
            ),
          );
      if (currentUserId != null) {
        await _db.into(_db.localBusinessMembers).insertOnConflictUpdate(
              LocalBusinessMembersCompanion.insert(
                id: '${b.id}_$currentUserId',
                businessId: b.id,
                userId: currentUserId,
                role: Value(b.role),
                permissionsJson: Value(jsonEncode(b.permissions)),
                syncStatus: const Value('SYNCED'),
              ),
            );
      }
    }
  }

  Future<List<BusinessSummary>> listBusinesses({String? currentUserId}) async {
    final cached = await listLocalBusinesses();
    final reachable = await _apiClient.isServerReachable();
    if (!reachable) {
      return cached;
    }

    try {
      final resp = await _dio.get('/businesses');
      final list = (resp.data['data'] as List<dynamic>)
          .map((item) => BusinessSummary.fromJson(item as Map<String, dynamic>))
          .toList();
      await _cacheBusinesses(list, currentUserId: currentUserId);
      return list;
    } on DioException catch (e) {
      if (cached.isNotEmpty) return cached;
      throw _apiClient.mapDioError(e);
    }
  }

  Future<BusinessSummary> createBusiness({
    required String name,
    required String category,
    required bool isGstEnabled,
    String? gstin,
    String? stateCode,
    String invoicePrefix = 'INV',
    String? addressLine1,
    String? city,
    String? bankName,
    String? bankAccountNumber,
    String? bankIfsc,
    String? upiId,
    String? ownerId,
  }) async {
    try {
      final resp = await _dio.post(
        '/businesses',
        data: {
          'name': name,
          'category': category,
          'isGstEnabled': isGstEnabled,
          if (gstin != null && gstin.isNotEmpty) 'gstin': gstin,
          if (stateCode != null && stateCode.isNotEmpty) 'stateCode': stateCode,
          'invoicePrefix': invoicePrefix,
          'registrationType': isGstEnabled ? 'REGULAR' : 'UNREGISTERED',
          if (addressLine1 != null && addressLine1.isNotEmpty) 'addressLine1': addressLine1,
          if (city != null && city.isNotEmpty) 'city': city,
          if (bankName != null && bankName.isNotEmpty) 'bankName': bankName,
          if (bankAccountNumber != null && bankAccountNumber.isNotEmpty)
            'bankAccountNumber': bankAccountNumber,
          if (bankIfsc != null && bankIfsc.isNotEmpty) 'bankIfsc': bankIfsc,
          if (upiId != null && upiId.isNotEmpty) 'upiId': upiId,
        },
      );
      final created = BusinessSummary.fromJson(resp.data['data'] as Map<String, dynamic>);
      await _storage.saveActiveBusinessId(created.id);
      await _cacheBusinesses([created], currentUserId: ownerId);
      return created;
    } on DioException catch (e) {
      final mapped = _apiClient.mapDioError(e);
      if (mapped.code == 'NETWORK_UNREACHABLE') {
        final localId = const Uuid().v4();
        final offlineCreated = BusinessSummary(
          id: localId,
          name: name,
          category: category,
          role: 'OWNER',
          permissions: const [],
          isGstEnabled: isGstEnabled,
          gstin: gstin,
          invoicePrefix: invoicePrefix,
          city: city,
          stateCode: stateCode,
        );
        await _cacheBusinesses([offlineCreated], currentUserId: ownerId);
        await _storage.saveActiveBusinessId(localId);
        return offlineCreated;
      }
      throw mapped;
    }
  }

  Future<BusinessSummary> switchBusiness(String businessId) async {
    await _storage.saveActiveBusinessId(businessId);
    final localRow = await (_db.select(_db.localBusinesses)
          ..where((t) => t.id.equals(businessId)))
        .getSingleOrNull();

    if (!await _apiClient.isServerReachable()) {
      if (localRow != null) return _fromLocal(localRow);
    }

    try {
      final resp = await _dio.post('/businesses/$businessId/switch');
      final data = resp.data['data'] as Map<String, dynamic>;
      final active = BusinessSummary.fromJson(data['activeBusiness'] as Map<String, dynamic>);
      await _cacheBusinesses([active]);
      return active;
    } on DioException catch (e) {
      if (localRow != null) return _fromLocal(localRow);
      throw _apiClient.mapDioError(e);
    }
  }
}

final businessRepositoryProvider = Provider<BusinessRepository>((ref) {
  return BusinessRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(dioProvider),
    ref.watch(apiClientProvider),
    ref.watch(secureStorageProvider),
  );
});
