import 'package:flutter/material.dart';
import 'package:pos/core/widgets/empty_view.dart';
import 'package:pos/l10n/app_localizations.dart';

/// Temporary tab screen until the real feature is built (Phase 3).
class SalonTabPlaceholder extends StatelessWidget {
  const SalonTabPlaceholder({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: EmptyView(
        icon: Icons.construction_rounded,
        title: AppLocalizations.of(context).comingSoon,
      ),
    );
  }
}
