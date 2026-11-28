import 'package:flutter/widgets.dart';
import 'package:pos/modules/pos_module.dart';

/// Placeholder for POS types the backend does not support yet.
/// Shown in the picker as "Coming soon"; has no tabs or routes.
class ComingSoonModule extends PosModule {
  const ComingSoonModule({
    required this.id,
    required this.nameOf,
    required this.icon,
  });

  @override
  final String id;

  /// Localized name builder.
  final LocalizedText nameOf;

  @override
  final IconData icon;

  @override
  String get apiPrefix => '/api/v1/$id';

  @override
  String name(BuildContext context) => nameOf(context);

  @override
  bool get isAvailable => false;
}
