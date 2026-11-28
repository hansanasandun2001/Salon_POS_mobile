import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/l10n/locale_provider.dart';
import 'package:pos/core/widgets/segmented_tabs.dart';
import 'package:pos/l10n/app_localizations.dart';

/// English / සිංහල / தமிழ் selector. Used in Profile later.
class LanguageSwitcher extends ConsumerWidget {
  const LanguageSwitcher({super.key});

  static const _codes = ['en', 'si', 'ta'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = Localizations.localeOf(context).languageCode;
    final index = _codes.indexOf(current).clamp(0, _codes.length - 1);
    return SegmentedTabs(
      labels: [l10n.languageEnglish, l10n.languageSinhala, l10n.languageTamil],
      selectedIndex: index,
      onChanged: (i) =>
          ref.read(localeProvider.notifier).setLocale(Locale(_codes[i])),
    );
  }
}
