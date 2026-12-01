import 'package:pos/core/data/json_read.dart';

/// A `{id, label, value}` choice: service / product / expense categories and
/// staff roles all use this shape (docs/API.md). Categories also send
/// `description`, `active` and `itemCount`.
class OptionItem {
  const OptionItem({
    required this.id,
    required this.label,
    required this.value,
    this.description = '',
    this.active = true,
    this.itemCount,
  });

  final String id;
  final String label;

  /// The text the backend stores on records (e.g. category `hair_care`).
  final String value;
  final String description;
  final bool active;

  /// How many records use it (`null` = not sent).
  final int? itemCount;

  factory OptionItem.fromJson(Map<String, dynamic> j) => OptionItem(
    id: J.str(j, ['id', 'value']),
    label: J.str(j, ['label', 'name', 'value']),
    value: J.str(j, ['value', 'label']),
    description: J.str(j, ['description']),
    active: J.boolean(j, ['active', 'is_active'], true),
    itemCount: j['itemCount'] is num || j['item_count'] is num
        ? J.integer(j, ['itemCount', 'item_count'])
        : null,
  );
}
