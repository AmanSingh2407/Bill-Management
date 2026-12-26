class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.businessId,
    required this.name,
    this.description,
    this.isActive = true,
    this.version = 1,
    this.productCount = 0,
    this.syncStatus = 'SYNCED',
  });

  final String id;
  final String businessId;
  final String name;
  final String? description;
  final bool isActive;
  final int version;
  final int productCount;
  final String syncStatus;

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
        id: json['id'] as String,
        businessId: (json['businessId'] ?? json['business_id'] ?? '') as String,
        name: (json['name'] as String?) ?? '',
        description: json['description'] as String?,
        isActive: (json['isActive'] as bool?) ?? true,
        version: ((json['version'] ?? 1) as num).toInt(),
        productCount: ((json['productCount'] ?? 0) as num).toInt(),
      );
}

class UnitModel {
  const UnitModel({
    required this.id,
    this.businessId,
    required this.code,
    required this.name,
    this.isSystem = false,
    this.isActive = true,
    this.version = 1,
  });

  final String id;
  final String? businessId;
  final String code;
  final String name;
  final bool isSystem;
  final bool isActive;
  final int version;

  factory UnitModel.fromJson(Map<String, dynamic> json) => UnitModel(
        id: json['id'] as String,
        businessId: (json['businessId'] ?? json['business_id']) as String?,
        code: (json['code'] as String?) ?? '',
        name: (json['name'] as String?) ?? '',
        isSystem: (json['isSystem'] as bool?) ?? false,
        isActive: (json['isActive'] as bool?) ?? true,
        version: ((json['version'] ?? 1) as num).toInt(),
      );
}

class ProductBarcodeModel {
  const ProductBarcodeModel({
    required this.id,
    required this.productId,
    required this.barcode,
    this.barcodeType = 'CODE128',
    this.isPrimary = false,
  });

  final String id;
  final String productId;
  final String barcode;
  final String barcodeType;
  final bool isPrimary;

  factory ProductBarcodeModel.fromJson(Map<String, dynamic> json) =>
      ProductBarcodeModel(
        id: json['id'] as String,
        productId: (json['productId'] ?? json['product_id'] ?? '') as String,
        barcode: (json['barcode'] as String?) ?? '',
        barcodeType: (json['barcodeType'] ?? json['barcode_format'] ?? 'CODE128') as String,
        isPrimary: (json['isPrimary'] as bool?) ?? ((json['is_primary'] as int? ?? 0) == 1),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'barcode': barcode,
        'barcodeType': barcodeType,
        'isPrimary': isPrimary,
      };
}

class ProductModel {
  const ProductModel({
    required this.id,
    required this.businessId,
    required this.name,
    this.description,
    this.itemType = 'PRODUCT',
    this.categoryId,
    this.categoryName,
    this.unitId,
    this.unitCode,
    this.sku,
    this.hsnSac,
    this.imageUrl,
    this.purchasePricePaise = 0,
    required this.sellingPricePaise,
    this.mrpPaise,
    this.discountBps = 0,
    this.gstRateBps = 0,
    this.isTaxInclusive = false,
    this.trackInventory = true,
    this.stockQty = 0,
    this.minStockAlert = 0,
    this.barcodes = const [],
    this.isActive = true,
    this.version = 1,
    this.syncStatus = 'SYNCED',
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String businessId;
  final String name;
  final String? description;
  final String itemType;
  final String? categoryId;
  final String? categoryName;
  final String? unitId;
  final String? unitCode;
  final String? sku;
  final String? hsnSac;
  final String? imageUrl;
  final int purchasePricePaise;
  final int sellingPricePaise;
  final int? mrpPaise;
  final int discountBps;
  final int gstRateBps;
  final bool isTaxInclusive;
  final bool trackInventory;
  final double stockQty;
  final double minStockAlert;
  final List<ProductBarcodeModel> barcodes;
  final bool isActive;
  final int version;
  final String syncStatus;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String? get primaryBarcode {
    if (barcodes.isEmpty) return null;
    final primary = barcodes.where((b) => b.isPrimary).firstOrNull;
    return (primary ?? barcodes.first).barcode;
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final bList = (json['barcodes'] as List<dynamic>? ?? const [])
        .map((e) => ProductBarcodeModel.fromJson(e as Map<String, dynamic>))
        .toList();
    return ProductModel(
      id: json['id'] as String,
      businessId: (json['businessId'] ?? json['business_id'] ?? '') as String,
      name: (json['name'] as String?) ?? '',
      description: json['description'] as String?,
      itemType: (json['itemType'] ?? json['item_type'] ?? 'PRODUCT') as String,
      categoryId: (json['categoryId'] ?? json['category_id']) as String?,
      categoryName: json['categoryName'] as String?,
      unitId: (json['unitId'] ?? json['unit_id']) as String?,
      unitCode: json['unitCode'] as String?,
      sku: json['sku'] as String?,
      hsnSac: (json['hsnSac'] ?? json['hsn_sac']) as String?,
      imageUrl: (json['imageUrl'] ?? json['image_url']) as String?,
      purchasePricePaise: ((json['purchasePricePaise'] ?? 0) as num).toInt(),
      sellingPricePaise: ((json['sellingPricePaise'] ?? 0) as num).toInt(),
      mrpPaise: json['mrpPaise'] != null ? (json['mrpPaise'] as num).toInt() : null,
      discountBps: ((json['discountBps'] ?? 0) as num).toInt(),
      gstRateBps: ((json['gstRateBps'] ?? 0) as num).toInt(),
      isTaxInclusive: (json['isTaxInclusive'] as bool?) ?? false,
      trackInventory: (json['trackInventory'] as bool?) ?? true,
      stockQty: ((json['stockQty'] ?? 0) as num).toDouble(),
      minStockAlert: ((json['minStockAlert'] ?? 0) as num).toDouble(),
      barcodes: bList,
      isActive: (json['isActive'] as bool?) ?? true,
      version: ((json['version'] ?? 1) as num).toInt(),
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt'].toString()) : null,
    );
  }
}

/// Returned by Manual Product Entry when invoked from Invoice Creation.
class ManualQuickItemResult {
  const ManualQuickItemResult({
    this.savedProduct,
    required this.itemName,
    this.sku,
    this.barcode,
    this.hsnSac,
    this.unitCode,
    required this.quantity,
    required this.unitPricePaise,
    this.discountPaise = 0,
    this.gstRateBps = 0,
    required this.savedToCatalogue,
  });

  final ProductModel? savedProduct;
  final String itemName;
  final String? sku;
  final String? barcode;
  final String? hsnSac;
  final String? unitCode;
  final double quantity;
  final int unitPricePaise;
  final int discountPaise;
  final int gstRateBps;
  final bool savedToCatalogue;
}
