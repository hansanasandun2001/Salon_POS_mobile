import 'package:pos/core/data/json_read.dart';

class ServiceItem {
  const ServiceItem({
    required this.id,
    required this.name,
    this.category = '',
    this.durationMinutes = 0,
    this.price = 0,
    this.description = '',
    this.isActive = true,
    this.popular = false,
  });

  final String id;
  final String name;
  final String category;
  final int durationMinutes;
  final num price;
  final String description;
  final bool isActive;
  final bool popular;

  factory ServiceItem.fromJson(Map<String, dynamic> j) => ServiceItem(
    id: J.str(j, ['id']),
    name: J.str(j, ['name']),
    category: J.str(j, ['category']),
    durationMinutes: J.integer(j, ['durationMinutes', 'duration_minutes']),
    price: J.number(j, ['price']),
    description: J.str(j, ['description']),
    isActive: J.boolean(j, ['isActive', 'is_active'], true),
    popular: J.boolean(j, ['popular']),
  );
}

class ServiceInput {
  const ServiceInput({
    required this.name,
    required this.category,
    required this.durationMinutes,
    required this.price,
    this.description = '',
    this.isActive = true,
  });

  final String name;
  final String category;
  final int durationMinutes;
  final num price;
  final String description;
  final bool isActive;

  Map<String, dynamic> toJson() => {
    'name': name,
    'category': category,
    'durationMinutes': durationMinutes,
    'price': price,
    'description': description,
    'isActive': isActive,
  };
}
