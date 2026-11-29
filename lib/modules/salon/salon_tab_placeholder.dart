import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/widgets/empty_view.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/platform/shell/shell_header_bar.dart';

/// Temporary tab screen until the real feature is built (Phase 3).
class SalonTabPlaceholder extends ConsumerWidget {
  const SalonTabPlaceholder({super.key, required this.title, this.icon});

  final String title;
  final IconData? icon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final business = ref.watch(sessionProvider).value?.businessName;
    return Scaffold(
      appBar: ShellHeaderBar(title: title, subtitle: business),
      body: EmptyView(
        icon: icon ?? Icons.construction_rounded,
        title: t.comingSoon,
        message: t.comingSoonMessage,
      ),
    );
  }
}
