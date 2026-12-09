import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/theme_mode_provider.dart';
import 'package:pos/core/widgets/app_card.dart';
import 'package:pos/core/widgets/app_header_bar.dart';
import 'package:pos/l10n/app_localizations.dart';

/// Settings → Appearance: Light / Dark / System. Saved on this phone and
/// applied at start-up. Open to every user (it is a phone setting).
class AppearancePage extends ConsumerWidget {
  const AppearancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final mode = ref.watch(themeModeProvider);
    final options = {
      ThemeMode.light: (t.themeLight, Icons.light_mode_outlined),
      ThemeMode.dark: (t.themeDark, Icons.dark_mode_outlined),
      ThemeMode.system: (t.themeSystem, Icons.brightness_auto_outlined),
    };
    return Scaffold(
      appBar: AppHeaderBar(
        title: t.settingsAppearance,
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          AppCard(
            padding: EdgeInsets.zero,
            child: RadioGroup<ThemeMode>(
              groupValue: mode,
              onChanged: (m) {
                if (m != null) ref.read(themeModeProvider.notifier).set(m);
              },
              child: Column(
                children: [
                  for (final e in options.entries)
                    RadioListTile<ThemeMode>(
                      value: e.key,
                      title: Text(e.value.$1),
                      secondary: Icon(e.value.$2),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
