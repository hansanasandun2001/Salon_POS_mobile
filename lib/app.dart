import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/idle_logout.dart';
import 'package:pos/core/l10n/locale_provider.dart';
import 'package:pos/core/router/app_router.dart';
import 'package:pos/core/sync/offline_banner_host.dart';
import 'package:pos/core/theme/app_theme.dart';
import 'package:pos/core/theme/palette_scope.dart';
import 'package:pos/core/theme/theme_mode_provider.dart';
import 'package:pos/l10n/app_localizations.dart';

/// Root widget: theme (light / dark / system), language, router, offline
/// banner.
class SaloraApp extends ConsumerWidget {
  const SaloraApp({super.key});

  static final _light = AppTheme.light();
  static final _dark = AppTheme.dark();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      theme: _light,
      darkTheme: _dark,
      themeMode: ref.watch(themeModeProvider),
      // No cross-fade: the palette switches in one frame (PaletteScope).
      themeAnimationDuration: Duration.zero,
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => PaletteScope(
        child: IdleLogout(child: OfflineBannerHost(child: child)),
      ),
    );
  }
}
