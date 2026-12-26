import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../../../core/database/app_database.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_client.dart';
import '../../business/domain/business_models.dart';
import '../../invoices/domain/invoice_models.dart';
import '../../invoices/domain/invoice_template_config.dart';
import '../../synchronization/data/sync_repository.dart';
import '../domain/template_presets.dart';

class TemplateRepository {
  TemplateRepository(this._db, this._dio, this._apiClient, this._syncRepo);

  final AppDatabase _db;
  final Dio _dio;
  final ApiClient _apiClient;
  final SyncRepository _syncRepo;

  InvoiceTemplateConfig _mapRow(LocalInvoiceTemplate r) {
    Map<String, dynamic>? decoded;
    try {
      decoded = jsonDecode(r.schemaJson) as Map<String, dynamic>;
    } catch (_) {}
    final base = InvoiceTemplateConfig.fromJson(decoded);
    return base.copyWith(
      id: r.id,
      name: r.name,
      description: r.description ?? base.description,
      presetKey: r.presetKey ?? base.presetKey,
      pageSize: r.pageSize,
      orientation: r.orientation,
      logoLocalPath: r.logoLocalPath,
      signatureLocalPath: r.signatureLocalPath,
      stampLocalPath: r.stampLocalPath,
      version: r.version,
      activeVersionNumber: r.activeVersionNumber,
      isDefault: r.isDefault,
      syncStatus: r.syncStatus,
    );
  }

  Future<List<InvoiceTemplateConfig>> listLocalTemplates(String businessId) async {
    final rows = await (_db.select(_db.localInvoiceTemplates)
          ..where((t) => t.businessId.equals(businessId) & t.deletedAt.isNull())
          ..orderBy([
            (t) => OrderingTerm.desc(t.isDefault),
            (t) => OrderingTerm.desc(t.updatedAt),
          ]))
        .get();
    return rows.map(_mapRow).toList();
  }

  Future<List<InvoiceTemplateConfig>> refreshFromServer(String businessId) async {
    if (!await _apiClient.isServerReachable()) {
      return listLocalTemplates(businessId);
    }
    try {
      final resp = await _dio.get(
        '/templates',
        options: Options(headers: {'X-Business-Id': businessId}),
      );
      final items = (resp.data['data']['items'] as List<dynamic>? ?? const []);
      for (final raw in items) {
        final item = raw as Map<String, dynamic>;
        final tid = item['id'] as String;
        final existing = await (_db.select(_db.localInvoiceTemplates)
              ..where((t) => t.id.equals(tid)))
            .getSingleOrNull();
        if (existing != null && existing.syncStatus != 'SYNCED') continue;
        final configMap = item['config'] as Map<String, dynamic>? ?? {};
        await _db.into(_db.localInvoiceTemplates).insertOnConflictUpdate(
              LocalInvoiceTemplatesCompanion.insert(
                id: tid,
                businessId: businessId,
                name: (item['name'] as String?) ?? 'Template',
                description: Value(item['description'] as String?),
                presetKey: Value(item['presetKey'] as String?),
                pageSize: Value((item['pageSize'] as String?) ?? 'A4'),
                orientation: Value((item['orientation'] as String?) ?? 'PORTRAIT'),
                isDefault: Value((item['isDefault'] as bool?) ?? false),
                activeVersionId: Value(item['activeVersionId'] as String?),
                activeVersionNumber: Value((item['activeVersionNumber'] as num?)?.toInt() ?? 1),
                schemaJson: jsonEncode(configMap),
                logoLocalPath: Value(existing?.logoLocalPath),
                signatureLocalPath: Value(existing?.signatureLocalPath),
                stampLocalPath: Value(existing?.stampLocalPath),
                version: Value((item['version'] as num?)?.toInt() ?? 1),
                syncStatus: const Value('SYNCED'),
              ),
            );
      }
    } catch (_) {}
    return listLocalTemplates(businessId);
  }

  Future<InvoiceTemplateConfig> getDefaultTemplate(String businessId) async {
    final list = await listLocalTemplates(businessId);
    final def = list.where((t) => t.isDefault).firstOrNull ?? list.firstOrNull;
    return def ?? TemplatePresets.all.first;
  }

  Future<InvoiceTemplateConfig?> getById(String businessId, String id) async {
    final list = await listLocalTemplates(businessId);
    return list.where((t) => t.id == id).firstOrNull;
  }

  Future<InvoiceTemplateConfig> saveTemplate({
    required String businessId,
    required InvoiceTemplateConfig config,
    bool makeDefault = false,
  }) async {
    final isCreate = config.id == null || config.id!.isEmpty;
    final id = isCreate ? const Uuid().v4() : config.id!;
    final existing = !isCreate
        ? await (_db.select(_db.localInvoiceTemplates)
              ..where((t) => t.id.equals(id) & t.businessId.equals(businessId)))
            .getSingleOrNull()
        : null;

    final nextVerNum = (existing?.activeVersionNumber ?? 0) + 1;
    final verId = const Uuid().v4();
    final updatedCfg = config.copyWith(
      id: id,
      activeVersionNumber: nextVerNum,
      isDefault: makeDefault || (existing?.isDefault ?? config.isDefault),
      syncStatus: 'PENDING',
    );
    final schemaStr = jsonEncode(updatedCfg.toJson());

    await _db.transaction(() async {
      if (makeDefault) {
        await (_db.update(_db.localInvoiceTemplates)
              ..where((t) => t.businessId.equals(businessId)))
            .write(const LocalInvoiceTemplatesCompanion(isDefault: Value(false)));
      }

      await _db.into(_db.localInvoiceTemplates).insertOnConflictUpdate(
            LocalInvoiceTemplatesCompanion.insert(
              id: id,
              businessId: businessId,
              name: updatedCfg.name,
              description: Value(updatedCfg.description),
              presetKey: Value(updatedCfg.presetKey),
              pageSize: Value(updatedCfg.pageSize),
              orientation: Value(updatedCfg.orientation),
              isDefault: Value(updatedCfg.isDefault),
              activeVersionId: Value(verId),
              activeVersionNumber: Value(nextVerNum),
              schemaJson: schemaStr,
              logoLocalPath: Value(updatedCfg.logoLocalPath ?? existing?.logoLocalPath),
              signatureLocalPath: Value(updatedCfg.signatureLocalPath ?? existing?.signatureLocalPath),
              stampLocalPath: Value(updatedCfg.stampLocalPath ?? existing?.stampLocalPath),
              version: Value(existing?.version ?? 1),
              localRevision: Value((existing?.localRevision ?? 0) + 1),
              syncStatus: const Value('PENDING'),
              updatedAt: Value(DateTime.now()),
            ),
          );

      await _db.into(_db.localTemplateVersions).insert(
            LocalTemplateVersionsCompanion.insert(
              id: verId,
              businessId: businessId,
              templateId: id,
              versionNumber: nextVerNum,
              schemaJson: schemaStr,
            ),
          );

      await _syncRepo.enqueueOperation(
        businessId: businessId,
        entityType: 'template',
        entityId: id,
        action: existing == null ? 'CREATE' : 'UPDATE',
        baseVersion: existing?.version,
        payload: {
          ...updatedCfg.toJson(),
          'id': id,
          'isDefault': updatedCfg.isDefault,
        },
      );
    });

    unawaited(_syncRepo.syncNow(businessId));
    return (await getById(businessId, id))!;
  }

  Future<InvoiceTemplateConfig> duplicateTemplate({
    required String businessId,
    required InvoiceTemplateConfig source,
    String? newName,
  }) async {
    final copyName = (newName != null && newName.trim().isNotEmpty)
        ? newName.trim()
        : '${source.name} Copy';
    return saveTemplate(
      businessId: businessId,
      config: source.copyWith(id: '', name: copyName, isDefault: false),
      makeDefault: false,
    );
  }

  Future<void> setDefaultTemplate(String businessId, String templateId) async {
    final existing = await (_db.select(_db.localInvoiceTemplates)
          ..where((t) => t.id.equals(templateId) & t.businessId.equals(businessId)))
        .getSingleOrNull();
    if (existing == null) throw const AppException('Template not found locally.');

    await _db.transaction(() async {
      await (_db.update(_db.localInvoiceTemplates)
            ..where((t) => t.businessId.equals(businessId)))
          .write(const LocalInvoiceTemplatesCompanion(isDefault: Value(false)));
      await (_db.update(_db.localInvoiceTemplates)..where((t) => t.id.equals(templateId)))
          .write(LocalInvoiceTemplatesCompanion(
        isDefault: const Value(true),
        updatedAt: Value(DateTime.now()),
      ));
    });

    if (await _apiClient.isServerReachable()) {
      try {
        await _dio.post(
          '/templates/$templateId/set-default',
          options: Options(headers: {'X-Business-Id': businessId}),
        );
      } catch (_) {}
    }
  }

  Future<void> deleteTemplate(String businessId, String templateId) async {
    final existing = await (_db.select(_db.localInvoiceTemplates)
          ..where((t) => t.id.equals(templateId) & t.businessId.equals(businessId)))
        .getSingleOrNull();
    if (existing == null) return;
    if (existing.isDefault) {
      throw const AppException('Select another default template before deleting this template.');
    }

    await _db.transaction(() async {
      await (_db.update(_db.localInvoiceTemplates)..where((t) => t.id.equals(templateId))).write(
        LocalInvoiceTemplatesCompanion(
          deletedAt: Value(DateTime.now()),
          syncStatus: const Value('PENDING'),
          updatedAt: Value(DateTime.now()),
        ),
      );
      await _syncRepo.enqueueOperation(
        businessId: businessId,
        entityType: 'template',
        entityId: templateId,
        action: 'DELETE',
        payload: {'id': templateId},
      );
    });
    unawaited(_syncRepo.syncNow(businessId));
  }

  Future<({String localPath, String? remoteUrl})> saveAndUploadAsset({
    required String businessId,
    String? templateId,
    required String assetType, // LOGO, SIGNATURE, STAMP
    required File sourceFile,
  }) async {
    final ext = p.extension(sourceFile.path).toLowerCase();
    if (!{'.png', '.jpg', '.jpeg', '.webp'}.contains(ext)) {
      throw const AppException('Only PNG, JPEG, or WebP images are supported.');
    }
    final bytes = await sourceFile.readAsBytes();
    if (bytes.isEmpty || bytes.lengthInBytes > 5 * 1024 * 1024) {
      throw const AppException('Image must be non-empty and under 5 MB.');
    }

    final docsDir = await getApplicationDocumentsDirectory();
    final assetDir = Directory(p.join(docsDir.path, 'template_assets', businessId));
    if (!await assetDir.exists()) {
      await assetDir.create(recursive: true);
    }
    final id = const Uuid().v4();
    final localFile = File(p.join(assetDir.path, '${assetType.toLowerCase()}_$id$ext'));
    await localFile.writeAsBytes(bytes, flush: true);

    String? remoteUrl;
    var syncStatus = 'PENDING';
    if (await _apiClient.isServerReachable()) {
      try {
        final formData = FormData.fromMap({
          'assetType': assetType.toUpperCase(),
          if (templateId != null && templateId.isNotEmpty) 'templateId': templateId,
          'file': await MultipartFile.fromFile(localFile.path, filename: p.basename(localFile.path)),
        });
        final resp = await _dio.post(
          '/templates/assets',
          data: formData,
          options: Options(headers: {'X-Business-Id': businessId}),
        );
        remoteUrl = resp.data['data']['url'] as String?;
        syncStatus = 'SYNCED';
      } catch (_) {}
    }

    await _db.into(_db.localTemplateAssets).insertOnConflictUpdate(
          LocalTemplateAssetsCompanion.insert(
            id: id,
            businessId: businessId,
            templateId: Value(templateId),
            assetType: assetType.toUpperCase(),
            localFilePath: localFile.path,
            remoteUrl: Value(remoteUrl),
            syncStatus: Value(syncStatus),
          ),
        );

    return (localPath: localFile.path, remoteUrl: remoteUrl);
  }

  InvoiceDraftModel samplePreviewInvoice(BusinessSummary? biz) {
    return InvoiceDraftModel(
      id: 'sample-preview',
      businessId: biz?.id ?? 'sample-biz',
      invoiceType: 'GST_TAX_INVOICE',
      invoiceNumber: '${biz?.invoicePrefix ?? 'INV'}/26-27/0042',
      tempLocalNumber: 'PREVIEW-0042',
      status: 'UNPAID',
      issueDate: DateTime(2026, 12, 26),
      dueDate: DateTime(2027, 1, 10),
      placeOfSupplyState: biz?.stateCode ?? '27',
      subtotalPaise: 2450000,
      itemDiscountPaise: 50000,
      taxablePaise: 2400000,
      cgstPaise: 216000,
      sgstPaise: 216000,
      roundOffPaise: 0,
      grandTotalPaise: 2832000,
      balancePaise: 2832000,
      notes: 'Thank you for choosing SmartBill Pro!',
      businessSnapshot: {
        'name': biz?.name ?? 'SmartBill Enterprise Pvt Ltd',
        'gstin': biz?.gstin ?? '27AAPFU0939F1ZV',
        'city': biz?.city ?? 'Mumbai',
        'stateName': 'Maharashtra',
        'phone': '+91 98200 12345',
        'email': 'billing@smartbilling.in',
        'bankName': 'HDFC Bank',
        'bankAccountNumber': '50200012345678',
        'bankIfsc': 'HDFC0000123',
        'upiId': 'smartbill@okicici',
      },
      customerSnapshot: const {
        'name': 'Apex Tech Solutions Pvt Ltd',
        'gstin': '27AAACA1234A1Z5',
        'phone': '+91 98765 43210',
        'city': 'Pune',
        'shippingAddress': 'Unit 402, Cyber Hub, Pune',
      },
      items: const [
        InvoiceItemDraft(
          id: 's1',
          itemName: 'Cloud Billing Terminal Pro',
          description: 'Dual-screen POS + 80mm thermal printer',
          sku: 'POS-900',
          hsnSac: '8471',
          unitCode: 'PCS',
          quantity: 2,
          unitPricePaise: 1000000,
          discountPaise: 50000,
          gstRateBps: 1800,
          taxablePaise: 1950000,
          cgstPaise: 175500,
          sgstPaise: 175500,
          lineTotalPaise: 2301000,
        ),
        InvoiceItemDraft(
          id: 's2',
          itemName: 'Annual Support & AMC Plan',
          sku: 'AMC-01',
          hsnSac: '9983',
          unitCode: 'YR',
          quantity: 1,
          unitPricePaise: 450000,
          gstRateBps: 1800,
          taxablePaise: 450000,
          cgstPaise: 40500,
          sgstPaise: 40500,
          lineTotalPaise: 531000,
        ),
      ],
    );
  }
}

final templateRepositoryProvider = Provider<TemplateRepository>((ref) {
  return TemplateRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(dioProvider),
    ref.watch(apiClientProvider),
    ref.watch(syncRepositoryProvider),
  );
});
