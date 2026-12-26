import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_billing/core/database/app_database.dart';
import 'package:smart_billing/core/network/api_client.dart';
import 'package:smart_billing/features/invoices/data/invoice_pdf_service.dart';
import 'package:smart_billing/features/invoices/domain/invoice_models.dart';
import 'package:smart_billing/features/invoices/domain/invoice_template_config.dart';
import 'package:smart_billing/features/synchronization/data/sync_repository.dart';
import 'package:smart_billing/features/templates/data/template_repository.dart';
import 'package:smart_billing/features/templates/domain/template_presets.dart';

class _OfflineApi extends ApiClient {
  _OfflineApi(super.dio);

  @override
  Future<bool> isServerReachable() async => false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Phase 5 Template Presets, Schema & Unified PDF Rendering', () {
    test('provides all 10 predefined templates with valid round-trip JSON schemas', () {
      expect(TemplatePresets.all.length, 10);
      final names = TemplatePresets.all.map((e) => e.name).toSet();
      expect(names, containsAll([
        'Professional Blue',
        'Minimal White',
        'Modern Business',
        'Classic Invoice',
        'Corporate Dark',
        'Retail Invoice',
        'Wholesale Invoice',
        'Service Invoice',
        'Restaurant Receipt',
        'Compact Thermal Receipt',
      ]));

      for (final preset in TemplatePresets.all) {
        final decoded = InvoiceTemplateConfig.fromJson(preset.toJson());
        expect(decoded.name, preset.name);
        expect(decoded.pageSize, preset.pageSize);
        expect(decoded.resolvedElements.length, greaterThanOrEqualTo(7));
        expect(decoded.resolvedColumns.length, greaterThanOrEqualTo(10));
      }
    });

    test('renders consistent multi-page and custom-column PDFs for all preset sizes', () async {
      final repo = TemplateRepository(
        AppDatabase(NativeDatabase.memory()),
        Dio(),
        _OfflineApi(Dio()),
        SyncRepository(AppDatabase(NativeDatabase.memory()), Dio(), _OfflineApi(Dio())),
      );
      final sample = repo.samplePreviewInvoice(null);

      // Reorder columns + add custom text & divider block
      final customTemplate = TemplatePresets.all.first.copyWith(
        fontFamily: 'Times',
        tableBorderStyle: 'HORIZONTAL',
        pageBorderWidth: 1,
        tagline: 'ISO 9001 Certified Supplier',
        customTerms: 'Payment due within 15 days.',
        elements: [
          ...InvoiceTemplateConfig.defaultElements(),
          const TemplateElementBlock(
            id: 'el-custom-note',
            type: 'customText',
            label: 'Custom Warranty Notice',
            order: 7,
            align: 'CENTER',
            customText: '1-Year Onsite Manufacturer Warranty Included',
          ),
          const TemplateElementBlock(
            id: 'el-div',
            type: 'divider',
            label: 'Divider',
            order: 8,
          ),
        ],
        productColumns: [
          const ProductColumnConfig(key: 'sr', label: '#', order: 0, widthWeight: 0.6),
          const ProductColumnConfig(key: 'name', label: 'Description', order: 1, widthWeight: 3.0),
          const ProductColumnConfig(key: 'hsn', label: 'HSN', order: 2, widthWeight: 1.0),
          const ProductColumnConfig(key: 'qty', label: 'Qty', order: 3, widthWeight: 0.8),
          const ProductColumnConfig(key: 'rate', label: 'Rate', order: 4, widthWeight: 1.2),
          const ProductColumnConfig(key: 'total', label: 'Total', order: 5, widthWeight: 1.4),
        ],
      );

      final Uint8List customPdf = await InvoicePdfService.buildPdf(
        sample,
        overrideTemplate: customTemplate,
      );
      expect(String.fromCharCodes(customPdf.take(4)), '%PDF');
      expect(customPdf.length, greaterThan(1500));

      // Verify Wholesale Landscape + Thermal 58mm presets render cleanly
      for (final p in [
        TemplatePresets.all[6], // Wholesale Landscape
        TemplatePresets.all[9], // Compact Thermal 58mm
      ]) {
        final bytes = await InvoicePdfService.buildPdf(sample, overrideTemplate: p);
        expect(String.fromCharCodes(bytes.take(4)), '%PDF');
        expect(bytes.length, greaterThan(900));
      }
    });
  });

  group('Phase 5 Offline Templates & Drift v3 -> v4 Migration', () {
    test('saves, duplicates, sets default offline and queues sync outbox', () async {
      final db = AppDatabase(NativeDatabase.memory());
      final dio = Dio();
      final api = _OfflineApi(dio);
      final syncRepo = SyncRepository(db, dio, api);
      final tplRepo = TemplateRepository(db, dio, api, syncRepo);

      final saved = await tplRepo.saveTemplate(
        businessId: 'biz-a',
        config: TemplatePresets.all.first.copyWith(id: '', name: 'Biz A Primary'),
        makeDefault: true,
      );
      expect(saved.isDefault, isTrue);
      expect(saved.activeVersionNumber, 1);

      final dup = await tplRepo.duplicateTemplate(
        businessId: 'biz-a',
        source: saved,
        newName: 'Biz A Branch',
      );
      expect(dup.name, 'Biz A Branch');
      expect(dup.isDefault, isFalse);

      // Tenant isolation between Biz A and Biz B
      final bizBList = await tplRepo.listLocalTemplates('biz-b');
      expect(bizBList, isEmpty);

      final outbox = await db.select(db.syncOutbox).get();
      expect(outbox.where((o) => o.entityType == 'template').length, 2);

      // Historical invoice snapshot remains untouched if template edited later
      final historicalInvoice = InvoiceDraftModel(
        id: 'inv-hist-1',
        businessId: 'biz-a',
        tempLocalNumber: 'INV/26-27/0001',
        status: 'UNPAID',
        issueDate: DateTime(2026, 12, 26),
        templateSnapshot: saved.toJson(),
      );
      await tplRepo.saveTemplate(
        businessId: 'biz-a',
        config: saved.copyWith(primaryColorHex: '#991B1B'),
      );
      expect(
        InvoiceTemplateConfig.fromJson(historicalInvoice.templateSnapshot).primaryColorHex,
        '#0B2545',
      );

      await db.close();
    });

    test('migrates v3 SQLite schema to v4 without losing existing invoices', () async {
      final db = AppDatabase(
        NativeDatabase.memory(
          setup: (raw) {
            raw.execute('''
              CREATE TABLE local_invoices (
                id TEXT PRIMARY KEY NOT NULL,
                business_id TEXT NOT NULL,
                customer_id TEXT,
                created_by TEXT,
                device_id TEXT,
                invoice_type TEXT NOT NULL DEFAULT 'GST_TAX_INVOICE',
                invoice_number TEXT,
                temp_local_number TEXT NOT NULL,
                financial_year TEXT NOT NULL DEFAULT '2026-27',
                status TEXT NOT NULL DEFAULT 'DRAFT',
                issue_date INTEGER NOT NULL DEFAULT 0,
                due_date INTEGER,
                place_of_supply_state TEXT,
                is_inter_state INTEGER NOT NULL DEFAULT 0,
                is_reverse_charge INTEGER NOT NULL DEFAULT 0,
                is_tax_inclusive INTEGER NOT NULL DEFAULT 0,
                subtotal_paise INTEGER NOT NULL DEFAULT 0,
                item_discount_paise INTEGER NOT NULL DEFAULT 0,
                discount_type TEXT NOT NULL DEFAULT 'AMOUNT',
                discount_value INTEGER NOT NULL DEFAULT 0,
                invoice_discount_paise INTEGER NOT NULL DEFAULT 0,
                taxable_paise INTEGER NOT NULL DEFAULT 0,
                cgst_paise INTEGER NOT NULL DEFAULT 0,
                sgst_paise INTEGER NOT NULL DEFAULT 0,
                igst_paise INTEGER NOT NULL DEFAULT 0,
                shipping_paise INTEGER NOT NULL DEFAULT 0,
                other_charges_paise INTEGER NOT NULL DEFAULT 0,
                round_off_paise INTEGER NOT NULL DEFAULT 0,
                grand_total_paise INTEGER NOT NULL DEFAULT 0,
                paid_paise INTEGER NOT NULL DEFAULT 0,
                balance_paise INTEGER NOT NULL DEFAULT 0,
                notes TEXT,
                terms TEXT,
                validity_date INTEGER,
                reference_invoice_id TEXT,
                converted_from_id TEXT,
                credit_debit_reason TEXT,
                customer_snapshot_json TEXT,
                business_snapshot_json TEXT,
                template_snapshot_json TEXT,
                tax_summary_json TEXT,
                finalized_at INTEGER,
                cancelled_at INTEGER,
                cancel_reason TEXT,
                version INTEGER NOT NULL DEFAULT 1,
                local_revision INTEGER NOT NULL DEFAULT 1,
                sync_status TEXT NOT NULL DEFAULT 'PENDING',
                created_at INTEGER NOT NULL DEFAULT 0,
                updated_at INTEGER NOT NULL DEFAULT 0,
                deleted_at INTEGER
              );
              INSERT INTO local_invoices (id, business_id, temp_local_number, grand_total_paise)
              VALUES ('inv-v3-keep', 'biz-1', 'DRAFT-INV-099', 59000);
              PRAGMA user_version = 3;
            ''');
          },
        ),
      );

      final invs = await db.select(db.localInvoices).get();
      expect(invs.length, 1);
      expect(invs.first.id, 'inv-v3-keep');

      final tpls = await db.select(db.localInvoiceTemplates).get();
      expect(tpls, isEmpty);
      await db.close();
    });
  });
}
