import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:pos/core/db/app_database.dart';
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

/// One row of the side drawer. A row with [children] only expands/collapses
/// (like "Ledger" with Income + Expenses); a row without opens [path].
class DrawerItem {
  const DrawerItem({
    required this.path,
    required this.icon,
    required this.label,
    this.permission,
    this.children = const [],
  });

  final String path;
  final IconData icon;
  final LocalizedText label;

  /// Permission key needed to see this row. `null` = everyone.
  final String? permission;
  final List<DrawerItem> children;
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

  /// Rows of the side drawer (same order as the web sidebar).
  List<DrawerItem> get drawerItems => const [];

  /// Small rows at the bottom of the drawer (Settings, Packages ...).
  /// Logout is added by the platform.
  List<DrawerItem> get drawerFooterItems => const [];

  /// Page of the "POS Terminal" button in the header. `null` = no button.
  String? get posTerminalPath => null;
  String? get posTerminalPermission => null;

  /// Page of the header bell (notifications). `null` = no bell.
  String? get notificationsPath => null;

  /// Full-screen global search of this POS type (header search icon).
  /// `null` = no search icon.
  Widget Function()? get globalSearch => null;

  /// Number shown on the bell (unread notifications). Default: none.
  ProviderListenable<int> get unreadBadge => _noBadge;

  /// go_router routes of this module (tab roots + their sub-pages).
  /// The router puts them inside the home shell.
  List<RouteBase> get routes => const [];

  /// Offline action senders (e.g. checkout). See docs/OFFLINE_SYNC.md §3.
  List<OutboxHandler> get outboxHandlers => const [];

  /// Page that shows one offline row (e.g. the receipt of an offline sale)
  /// for the "Offline bills" screen. null = nothing to show.
  Widget? offlineBillView(OutboxRow row) => null;

  /// Total of one offline row (shown on its card and in the "It is on the
  /// server" check). null = unknown / not a bill.
  num? offlineBillAmount(OutboxRow row) => null;

  /// Screen a push message opens, by its `data.type` ('appointment',
  /// 'web_order', 'low_stock'). null = the home screen.
  String? pushPath(String type) => null;

  /// Permission needed to open [location]. Default: the permission of the
  /// tab whose path is the longest prefix of [location]. Override for
  /// sub-pages that need a stricter key.
  String? permissionFor(String location) {
    String? bestPath;
    String? bestPermission;
    void consider(String path, String? permission) {
      final match = location == path || location.startsWith('$path/');
      if (match && (bestPath == null || path.length > bestPath!.length)) {
        bestPath = path;
        bestPermission = permission;
      }
    }

    for (final item in bottomNav) {
      consider(item.path, item.permission);
    }
    void walk(List<DrawerItem> items) {
      for (final item in items) {
        consider(item.path, item.permission);
        walk(item.children);
      }
    }

    walk(drawerItems);
    walk(drawerFooterItems);
    return bestPermission;
  }
}

final _noBadge = Provider<int>((ref) => 0);
