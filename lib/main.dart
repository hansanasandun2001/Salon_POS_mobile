import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/config/env.dart';
import 'package:pos/core/l10n/locale_provider.dart';
import 'package:pos/core/sync/offline_banner_host.dart';
import 'package:pos/core/theme/app_theme.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/core/widgets/gallery/widget_gallery_screen.dart';

void main() {
  assert(
    Env.hasApiBaseUrl,
    'API_BASE_URL is missing. Run with --dart-define=API_BASE_URL=https://<backend-host>',
  );
  runApp(const ProviderScope(child: HelloApp()));
}

class HelloApp extends ConsumerWidget {
  const HelloApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      theme: AppTheme.light(),
      locale: ref.watch(localeProvider),
      builder: (context, child) => OfflineBannerHost(child: child),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const _HelloScreen(),
    );
  }
}

class _HelloScreen extends StatelessWidget {
  const _HelloScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: GestureDetector(
          // Hidden dev entry: long-press "Hello" (debug builds only).
          onLongPress: kDebugMode
              ? () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const WidgetGalleryScreen(),
                    ),
                  )
              : null,
          child: const Text('Hello'),
        ),
      ),
    );
  }
}
