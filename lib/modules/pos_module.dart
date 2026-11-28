import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:pos/core/sync/outbox_handler.dart';

/// Gives a localized text (labels must come from ARB files).
typedef LocalizedText = String Function(BuildContext context);

/// One bottom-nav tab of a POS module.
class NavItem {
  const NavItem({
    required this.path,
    required this.icon,
    required this.label,
    this.selectedIcon,
    this.permission,
  });

  /// Route path of the tab root, e.g. '/salon/dashboard'.
  final String path;
  final IconData icon;
  final IconData? selectedIcon;
  final LocalizedText label;

  /// Permission key needed to see this tab. `null` = everyone.
  final String? permission;
}

enum BusinessFieldType { text, number, phone, select }

/// Extra field a module needs in "Register 3: business details".
class BusinessField {
  const BusinessField({
    required this.key,
    required this.label,
    this.type = BusinessFieldType.text,
    this.isRequired = false,
    this.options = const [],
  });

  /// JSON key sent to `/register/complete`.
  final String key;
  final LocalizedText label;
  final BusinessFieldType type;
  final bool isRequired;

  /// Values for [BusinessFieldType.select].
  final List<String> options;
}

/// Contract every POS type implements (docs/ARCHITECTURE.md §4).
/// Core and platform code only talk to this, never to a module folder.
abstract class PosModule {
  const PosModule();

  /// Backend POS type key, e.g. 'salon'.
  String get id;

  /// e.g. '/api/v1/salon'.
  String get apiPrefix;

  /// Localized name for the POS picker.
  String name(BuildContext context);

  IconData get icon;

  /// false → shown as "Coming soon" in the picker.
  bool get isAvailable;

  List<BusinessField> get registrationFields => const [];

  /// 2–4 tabs. The shell adds the platform "More" tab itself.
  List<NavItem> get bottomNav => const [];

  /// go_router routes of this module (tab roots + their sub-pages).
  /// The router puts them inside the home shell.
  List<RouteBase> get routes => const [];

  /// Offline action senders (e.g. checkout). See docs/OFFLINE_SYNC.md §3.
  List<OutboxHandler> get outboxHandlers => const [];

  /// Permission needed to open [location]. Default: the permission of the
  /// tab whose path is the longest prefix of [location]. Override for
  /// sub-pages that need a stricter key.
  String? permissionFor(String location) {
    NavItem? best;
    for (final item in bottomNav) {
      final match = location == item.path || location.startsWith('${item.path}/');
      if (match && (best == null || item.path.length > best.path.length)) {
        best = item;
      }
    }
    return best?.permission;
  }
}
