import 'package:flutter/material.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/pos_module.dart';

/// Platform "More" tab (profile, language, businesses, logout).
/// Every POS type gets it; everyone may open it.
const String morePath = '/more';

final NavItem moreNavItem = NavItem(
  path: morePath,
  icon: Icons.menu_rounded,
  label: (c) => AppLocalizations.of(c).navMore,
);

/// Tabs this user may see: module tabs filtered by permission + "More".
List<NavItem> visibleNavItems(PosModule module, Permissions perms) => [
      ...perms.filter(module.bottomNav, (i) => i.permission),
      moreNavItem,
    ];

/// Where to land after login: first allowed tab (falls back to "More").
String homePath(PosModule module, Permissions perms) =>
    visibleNavItems(module, perms).first.path;
