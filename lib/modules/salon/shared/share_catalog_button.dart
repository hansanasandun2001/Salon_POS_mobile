import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/config/env.dart';
import 'package:pos/core/data/json_read.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/packages/plan_access.dart';
import 'package:share_plus/share_plus.dart';

/// Slug of the public salon site (`GET salon/settings/shared-web`).
final sharedWebSlugProvider = FutureProvider.autoDispose<String>((ref) async {
  final raw = await ref
      .watch(apiClientProvider)
      .get<Map<String, dynamic>>('/api/v1/salon/settings/shared-web');
  return J.str(raw, ['slug']);
});

/// Public catalog link: `<share site>/services/<slug>` or `/products/<slug>`
/// (web change C10).
String catalogShareUrl(String kind, String slug) =>
    '${Env.shareWebUrl}/$kind/$slug';

/// "Share" button for the Services / Products lists. Locked (Upgrade Package
/// message) when the plan has no `shared web` feature.
class ShareCatalogButton extends ConsumerStatefulWidget {
  const ShareCatalogButton({super.key, required this.kind});

  /// `services` or `products`.
  final String kind;

  @override
  ConsumerState<ShareCatalogButton> createState() => _State();
}

class _State extends ConsumerState<ShareCatalogButton> {
  bool _busy = false;

  Future<void> _share() async {
    final t = AppLocalizations.of(context);
    if (!ref.read(planAllowsProvider(PlanFeature.sharedWeb))) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(t.planLockedTitle),
          content: Text(t.planLockedBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(t.cancel),
            ),
          ],
        ),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      final slug = await ref.read(sharedWebSlugProvider.future);
      if (!mounted) return;
      if (slug.isEmpty) {
        AppSnack.success(context, t.shareNoSlug);
        return;
      }
      final url = catalogShareUrl(widget.kind, slug);
      await Clipboard.setData(ClipboardData(text: url));
      if (!mounted) return;
      AppSnack.success(context, t.shareCopied);
      await SharePlus.instance.share(ShareParams(text: url));
    } catch (e) {
      if (mounted) AppSnack.error(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerRight,
    child: TextButton.icon(
      onPressed: _busy ? null : _share,
      icon: const Icon(Icons.share_outlined, size: 18),
      label: Text(AppLocalizations.of(context).shareCatalog),
    ),
  );
}
