import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/idle_logout.dart';
import 'package:pos/core/l10n/locale_provider.dart';
import 'package:pos/core/router/app_router.dart';
import 'package:pos/core/sync/offline_banner_host.dart';
import 'package:pos/core/theme/app_theme.dart';
import 'package:pos/l10n/app_localizations.dart';

/// Root widget: theme, language, router, offline banner.
class SaloraApp extends ConsumerWidget {
  const SaloraApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      theme: AppTheme.light(),
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) =>
          IdleLogout(child: OfflineBannerHost(child: child)),
    );
  }
}
