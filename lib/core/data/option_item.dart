import 'package:pos/core/data/json_read.dart';

/// A `{id, label, value}` choice: service / product / expense categories and
/// staff roles all use this shape (docs/API.md).
class OptionItem {
  const OptionItem({
    required this.id,
    required this.label,
    required this.value,
  });

  final String id;
  final String label;

  /// The text the backend stores on records (e.g. category `hair_care`).
  final String value;

  factory OptionItem.fromJson(Map<String, dynamic> j) => OptionItem(
    id: J.str(j, ['id', 'value']),
    label: J.str(j, ['label', 'name', 'value']),
    value: J.str(j, ['value', 'label']),
  );
}
