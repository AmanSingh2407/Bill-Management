import 'package:flutter_test/flutter_test.dart';
import 'package:smart_billing/features/products/domain/product_models.dart';
import 'package:smart_billing/features/products/domain/voice_product_parser.dart';

void main() {
  const units = [
    UnitModel(id: 'u-kg', code: 'KG', name: 'Kilogram', isSystem: true),
    UnitModel(id: 'u-pcs', code: 'PCS', name: 'Pieces', isSystem: true),
    UnitModel(id: 'u-ltr', code: 'LTR', name: 'Litre', isSystem: true),
    UnitModel(id: 'u-hr', code: 'HOUR', name: 'Hour', isSystem: true),
  ];

  const categories = [
    CategoryModel(id: 'c-groc', businessId: 'b1', name: 'Grocery'),
    CategoryModel(id: 'c-elec', businessId: 'b1', name: 'Electronics'),
    CategoryModel(id: 'c-serv', businessId: 'b1', name: 'Services'),
  ];

  group('VoiceProductParser', () {
    test('extracts retail product details from spoken sentence', () {
      final draft = VoiceProductParser.parse(
        'Tata Salt 1 kg selling price 28 rupees purchase price 22 MRP 30 5 percent GST stock 50 category Grocery',
        categories: categories,
        units: units,
      );

      expect(draft.name, 'Tata Salt 1 kg');
      expect(draft.sellingPrice, 28);
      expect(draft.purchasePrice, 22);
      expect(draft.mrp, 30);
      expect(draft.gstRateBps, 500);
      expect(draft.stockQty, 50);
      expect(draft.unitId, 'u-kg');
      expect(draft.unitCode, 'KG');
      expect(draft.categoryId, 'c-groc');
    });

    test('extracts service item with SAC code and tax inclusive rate', () {
      final draft = VoiceProductParser.parse(
        'AC Repair Service price 1200 rupees tax inclusive GST 18 percent unit hour SAC 998714',
        categories: categories,
        units: units,
      );

      expect(draft.itemType, 'SERVICE');
      expect(draft.sellingPrice, 1200);
      expect(draft.isTaxInclusive, isTrue);
      expect(draft.gstRateBps, 1800);
      expect(draft.unitId, 'u-hr');
      expect(draft.hsnSac, '998714');
      expect(draft.name, isNotEmpty);
    });

    test('handles nil GST and SKU without failing on partial text', () {
      final draft = VoiceProductParser.parse(
        'Add product Fresh Milk 1 litre Rs 62 zero GST SKU MILK01 min stock 10',
        categories: categories,
        units: units,
      );

      expect(draft.sellingPrice, 62);
      expect(draft.gstRateBps, 0);
      expect(draft.sku, 'MILK01');
      expect(draft.minStockAlert, 10);
      expect(draft.unitId, 'u-ltr');
      expect(draft.name, 'Fresh Milk 1 Litre');
    });
  });
}
