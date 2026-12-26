import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../domain/business_models.dart';

class BusinessRepository {
  BusinessRepository(this._dio, this._apiClient, this._storage);

  final Dio _dio;
  final ApiClient _apiClient;
  final SecureStorageService _storage;

  Future<List<BusinessSummary>> listBusinesses() async {
    try {
      final resp = await _dio.get('/businesses');
      final list = resp.data['data'] as List<dynamic>;
      return list
          .map((item) => BusinessSummary.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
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
      return created;
    } on DioException catch (e) {
      throw _apiClient.mapDioError(e);
    }
  }

  Future<BusinessSummary> switchBusiness(String businessId) async {
    try {
      final resp = await _dio.post('/businesses/$businessId/switch');
      final data = resp.data['data'] as Map<String, dynamic>;
      final active = BusinessSummary.fromJson(data['activeBusiness'] as Map<String, dynamic>);
      await _storage.saveActiveBusinessId(active.id);
      return active;
    } on DioException catch (e) {
      throw _apiClient.mapDioError(e);
    }
  }
}

final businessRepositoryProvider = Provider<BusinessRepository>((ref) {
  return BusinessRepository(
    ref.watch(dioProvider),
    ref.watch(apiClientProvider),
    ref.watch(secureStorageProvider),
  );
});
