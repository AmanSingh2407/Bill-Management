import 'dart:typed_data';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_billing/core/database/app_database.dart';
import 'package:smart_billing/core/utils/amount_in_words.dart';
import 'package:smart_billing/features/gst/domain/gst_engine.dart';
import 'package:smart_billing/features/invoices/data/invoice_pdf_service.dart';
import 'package:smart_billing/features/invoices/domain/invoice_models.dart';
import 'package:smart_billing/features/invoices/domain/invoice_template_config.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Phase 4 GST Engine & Amount in Words', () {
    test('calculates intra-state CGST + SGST in exact integer paise', () {
      final res = GstEngine.calculate(
        invoiceType: 'GST_TAX_INVOICE',
        isGstEnabled: true,
        supplierStateCode: '27',
        placeOfSupplyState: '27',
        items: const [
          InvoiceItemDraft(
            id: 'i1',
            itemName: 'Router',
            quantity: 1,
            unitPricePaise: 1000000,
            gstRateBps: 1800,
          ),
        ],
      );
      expect(res.isInterState, isFalse);
      expect(res.taxablePaise, 1000000);
      expect(res.cgstPaise, 90000);
      expect(res.sgstPaise, 90000);
      expect(res.igstPaise, 0);
      expect(res.grandTotalPaise, 1180000);
    });

    test('calculates inter-state IGST and multi-slab discounts accurately', () {
      final res = GstEngine.calculate(
        invoiceType: 'GST_TAX_INVOICE',
        isGstEnabled: true,
        supplierStateCode: '27',
        placeOfSupplyState: '09',
        invoiceDiscountType: 'PERCENTAGE',
        invoiceDiscountValue: 1000, // 10%
        enableRoundOff: false,
        items: const [
          InvoiceItemDraft(
            id: 'i1',
            itemName: 'Goods A',
            quantity: 2,
            unitPricePaise: 50000,
            discountType: 'PERCENTAGE',
            discountValue: 1000, // 10%
            gstRateBps: 1800,
          ),
          InvoiceItemDraft(
            id: 'i2',
            itemName: 'Exempt Book',
            quantity: 1,
            unitPricePaise: 20000,
            isExempt: true,
            gstRateBps: 1800,
          ),
        ],
      );
      expect(res.isInterState, isTrue);
      expect(res.subtotalPaise, 120000);
      expect(res.itemDiscountPaise, 10000);
      expect(res.invoiceDiscountPaise, 11000);
      expect(res.taxablePaise, 99000);
      expect(res.igstPaise, 14580);
      expect(res.grandTotalPaise, 113580);
    });

    test('handles tax-inclusive pricing', () {
      final res = GstEngine.calculate(
        invoiceType: 'GST_TAX_INVOICE',
        isGstEnabled: true,
        supplierStateCode: '29',
        placeOfSupplyState: '29',
        isTaxInclusive: true,
        items: const [
          InvoiceItemDraft(
            id: 'i1',
            itemName: 'Retail Box',
            quantity: 1,
            unitPricePaise: 118000,
            isTaxInclusive: true,
            gstRateBps: 1800,
          ),
        ],
      );
      expect(res.taxablePaise, 100000);
      expect(res.cgstPaise, 9000);
      expect(res.sgstPaise, 9000);
      expect(res.grandTotalPaise, 118000);
    });

    test('converts Indian INR amounts to words properly', () {
      expect(AmountInWords.convertInr(0), 'Rupees Zero Only.');
      expect(AmountInWords.convertInr(125000), 'Rupees One Thousand Two Hundred Fifty Only.');
      expect(
        AmountInWords.convertInr(2560050),
        'Rupees Twenty Five Thousand Six Hundred and Fifty Paise Only.',
      );
      expect(AmountInWords.convertInr(105000000), 'Rupees Ten Lakh Fifty Thousand Only.');
    });
  });

  group('Phase 4 PDF Generator', () {
    InvoiceDraftModel makeInvoice(int count) {
      final items = List.generate(
        count,
        (i) => InvoiceItemDraft(
          id: 'item-$i',
          itemName: 'Enterprise Hardware Module #$i with Extended Warranty Coverage',
          sku: 'SKU-$i',
          hsnSac: '8471',
          unitCode: 'PCS',
          quantity: 2,
          unitPricePaise: 150000,
          gstRateBps: 1800,
          taxablePaise: 300000,
          cgstPaise: 27000,
          sgstPaise: 27000,
          lineTotalPaise: 354000,
        ),
      );
      return InvoiceDraftModel(
        id: 'inv-pdf-1',
        businessId: 'biz-1',
        invoiceType: 'GST_TAX_INVOICE',
        invoiceNumber: 'INV/2026-27/0007',
        tempLocalNumber: 'DRAFT-INV-0007',
        status: 'UNPAID',
        issueDate: DateTime(2026, 5, 10),
        dueDate: DateTime(2026, 5, 25),
        placeOfSupplyState: '27',
        subtotalPaise: count * 300000,
        taxablePaise: count * 300000,
        cgstPaise: count * 27000,
        sgstPaise: count * 27000,
        grandTotalPaise: count * 354000,
        balancePaise: count * 354000,
        businessSnapshot: const {
          'name': 'Aman Traders',
          'gstin': '27AABCU9603R1ZM',
          'city': 'Mumbai',
          'bankName': 'HDFC Bank',
          'bankAccountNumber': '1234567890',
          'bankIfsc': 'HDFC0000123',
          'upiId': 'aman@okicici',
        },
        customerSnapshot: const {
          'name': 'Apex Solutions Pvt Ltd',
          'gstin': '27AAACA1234A1Z5',
          'phone': '9876543210',
          'city': 'Pune',
        },
        items: items,
      );
    }

    test('generates multi-page A4, A5 and Thermal 80mm PDF bytes cleanly', () async {
      final invMultiPage = makeInvoice(28);
      final Uint8List a4Bytes = await InvoicePdfService.buildPdf(
        invMultiPage,
        overrideTemplate: const InvoiceTemplateConfig(pageSize: 'A4'),
      );
      expect(a4Bytes.length, greaterThan(1500));
      expect(String.fromCharCodes(a4Bytes.take(4)), '%PDF');

      final Uint8List a5Bytes = await InvoicePdfService.buildPdf(
        makeInvoice(3),
        overrideTemplate:
            const InvoiceTemplateConfig(pageSize: 'A5', orientation: 'LANDSCAPE'),
      );
      expect(a5Bytes.length, greaterThan(1000));
      expect(String.fromCharCodes(a5Bytes.take(4)), '%PDF');

      final Uint8List thermalBytes = await InvoicePdfService.buildPdf(
        makeInvoice(2),
        overrideTemplate: const InvoiceTemplateConfig(pageSize: 'THERMAL_80MM'),
      );
      expect(thermalBytes.length, greaterThan(800));
      expect(String.fromCharCodes(thermalBytes.take(4)), '%PDF');
    });
  });

  group('Phase 4 Drift v2 -> v3 Safe Migration', () {
    test('upgrades v2 schema to v3 without losing existing invoice drafts', () async {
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
                customer_snapshot_json TEXT,
                business_snapshot_json TEXT,
                version INTEGER NOT NULL DEFAULT 1,
                local_revision INTEGER NOT NULL DEFAULT 1,
                sync_status TEXT NOT NULL DEFAULT 'PENDING',
                created_at INTEGER NOT NULL DEFAULT 0,
                updated_at INTEGER NOT NULL DEFAULT 0,
                deleted_at INTEGER
              );
              CREATE TABLE local_invoice_items (
                id TEXT PRIMARY KEY NOT NULL,
                business_id TEXT NOT NULL,
                invoice_id TEXT NOT NULL,
                product_id TEXT,
                line_order INTEGER NOT NULL DEFAULT 0,
                item_name TEXT NOT NULL,
                description TEXT,
                sku TEXT,
                hsn_sac TEXT,
                unit_code TEXT,
                quantity REAL NOT NULL DEFAULT 1.0,
                unit_price_paise INTEGER NOT NULL DEFAULT 0,
                discount_paise INTEGER NOT NULL DEFAULT 0,
                is_tax_inclusive INTEGER NOT NULL DEFAULT 0,
                gst_rate_bps INTEGER NOT NULL DEFAULT 0,
                taxable_paise INTEGER NOT NULL DEFAULT 0,
                cgst_paise INTEGER NOT NULL DEFAULT 0,
                sgst_paise INTEGER NOT NULL DEFAULT 0,
                igst_paise INTEGER NOT NULL DEFAULT 0,
                line_total_paise INTEGER NOT NULL DEFAULT 0,
                is_custom_item INTEGER NOT NULL DEFAULT 0,
                version INTEGER NOT NULL DEFAULT 1,
                local_revision INTEGER NOT NULL DEFAULT 1,
                sync_status TEXT NOT NULL DEFAULT 'PENDING',
                created_at INTEGER NOT NULL DEFAULT 0,
                updated_at INTEGER NOT NULL DEFAULT 0,
                deleted_at INTEGER
              );
              INSERT INTO local_invoices (id, business_id, temp_local_number, grand_total_paise)
              VALUES ('inv-v2-1', 'biz-1', 'DRAFT-INV-001', 11800);
              PRAGMA user_version = 2;
            ''');
          },
        ),
      );

      final rows = await db.select(db.localInvoices).get();
      expect(rows.length, 1);
      expect(rows.first.id, 'inv-v2-1');
      expect(rows.first.discountType, 'AMOUNT');
      await db.close();
    });
  });
}
