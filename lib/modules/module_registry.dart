import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/coming_soon_module.dart';
import 'package:pos/modules/pos_module.dart';
import 'package:pos/modules/salon/salon_module.dart';

/// Every POS type of the app. Adding a new POS = one line here.
final List<PosModule> allModules = [
  const SalonModule(),
  ComingSoonModule(
    id: 'retail',
    nameOf: (c) => AppLocalizations.of(c).posRetail,
    icon: Icons.storefront_rounded,
  ),
  ComingSoonModule(
    id: 'restaurant',
    nameOf: (c) => AppLocalizations.of(c).posRestaurant,
    icon: Icons.restaurant_rounded,
  ),
];

/// Module for a backend POS type. Unknown type → a "coming soon" module,
/// so an old app version never crashes on a new POS type.
PosModule moduleFor(String posType) {
  for (final m in allModules) {
    if (m.id == posType) return m;
  }
  return ComingSoonModule(
    id: posType,
    nameOf: (c) => AppLocalizations.of(c).posUnknown,
    icon: Icons.help_outline_rounded,
  );
}

/// Module of the logged-in business.
final activeModuleProvider = Provider<PosModule>((ref) {
  final posType = ref.watch(sessionProvider).value?.posType ?? 'salon';
  return moduleFor(posType);
});

/// All offline senders of all modules, for the SyncEngine.
final outboxHandlersProvider = Provider((ref) => {
      for (final m in allModules)
        for (final h in m.outboxHandlers) h.type: h,
    });
