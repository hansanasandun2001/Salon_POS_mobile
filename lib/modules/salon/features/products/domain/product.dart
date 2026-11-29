import 'package:pos/core/data/json_read.dart';

class Product {
  const Product({
    required this.id,
    required this.name,
    this.sku = '',
    this.category = '',
    this.brand = '',
    this.costPrice = 0,
    this.sellingPrice = 0,
    this.stock = 0,
    this.lowStockLevel = 0,
    this.isActive = true,
    this.supplier = '',
    this.description = '',
  });

  final String id;
  final String name;
  final String sku;
  final String category;
  final String brand;
  final num costPrice;
  final num sellingPrice;
  final int stock;
  final int lowStockLevel;
  final bool isActive;
  final String supplier;
  final String description;

  /// `stock <= 0`.
  bool get outOfStock => stock <= 0;

  /// `stock > 0 && stock <= lowStockLevel` (web rule, WEB_REFERENCE §4).
  bool get lowStock => stock > 0 && stock <= lowStockLevel;

  factory Product.fromJson(Map<String, dynamic> j) => Product(
    id: J.str(j, ['id']),
    name: J.str(j, ['name']),
    sku: J.str(j, ['sku']),
    category: J.str(j, ['category']),
    brand: J.str(j, ['brand']),
    costPrice: J.number(j, ['costPrice', 'cost_price']),
    sellingPrice: J.number(j, ['sellingPrice', 'selling_price', 'price']),
    stock: J.integer(j, ['stock']),
    lowStockLevel: J.integer(j, ['lowStockLevel', 'low_stock_level']),
    isActive: j['status'] != null
        ? j['status'] == 'active'
        : J.boolean(j, ['active', 'isActive'], true),
    supplier: J.str(j, ['supplier']),
    description: J.str(j, ['description']),
  );
}

class ProductInput {
  const ProductInput({
    required this.name,
    required this.sku,
    required this.category,
    this.brand = '',
    this.costPrice = 0,
    required this.sellingPrice,
    this.stock,
    this.lowStockLevel = 0,
    this.isActive = true,
    this.supplier = '',
  });

  final String name;
  final String sku;
  final String category;
  final String brand;
  final num costPrice;
  final num sellingPrice;

  /// Only sent when creating (later changes go through stock in / adjust).
  final int? stock;
  final int lowStockLevel;
  final bool isActive;
  final String supplier;

  Map<String, dynamic> toJson() => {
    'name': name,
    'sku': sku,
    'category': category,
    'brand': brand.isEmpty ? null : brand,
    'costPrice': costPrice,
    'sellingPrice': sellingPrice,
    'stock': ?stock,
    'lowStockLevel': lowStockLevel,
    'status': isActive ? 'active' : 'inactive',
    'supplier': supplier.isEmpty ? null : supplier,
  };
}

class StockMovement {
  const StockMovement({
    required this.id,
    this.type = '',
    this.quantity = 0,
    this.newStock = 0,
    this.reason = '',
    this.date = '',
  });

  final String id;
  final String type;
  final int quantity;
  final int newStock;
  final String reason;
  final String date;

  factory StockMovement.fromJson(Map<String, dynamic> j) => StockMovement(
    id: J.str(j, ['id']),
    type: J.str(j, ['type']),
    quantity: J.integer(j, ['quantity']),
    newStock: J.integer(j, ['newStock', 'new_stock']),
    reason: J.str(j, ['reason', 'reference']),
    date: J.date(j, ['date']),
  );
}
