import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/config/env.dart';
import 'package:pos/core/data/json_read.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/core/widgets/app_header_bar.dart';
import 'package:pos/core/widgets/error_view.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/loading_view.dart';
import 'package:pos/core/widgets/status_chip.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

const _path = '/api/v1/salon/settings/shared-web';

final _sharedWebProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(apiClientProvider).get<Map<String, dynamic>>(_path),
);

/// Public booking page ("Shared Web"): publish switch, link, what to show,
/// contact links. Every change is a partial PATCH (no fake data).
class SharedWebPage extends ConsumerStatefulWidget {
  const SharedWebPage({super.key});

  @override
  ConsumerState<SharedWebPage> createState() => _SharedWebPageState();
}

class _SharedWebPageState extends ConsumerState<SharedWebPage> {
  final _desc = TextEditingController();
  final _whatsapp = TextEditingController();
  final _facebook = TextEditingController();
  final _instagram = TextEditingController();
  final _seoTitle = TextEditingController();
  final _seoDesc = TextEditingController();
  bool _filled = false;
  bool _busy = false;

  @override
  void dispose() {
    _desc.dispose();
    _whatsapp.dispose();
    _facebook.dispose();
    _instagram.dispose();
    _seoTitle.dispose();
    _seoDesc.dispose();
    super.dispose();
  }

  void _fill(Map<String, dynamic> j) {
    if (_filled) return;
    _filled = true;
    _desc.text = J.str(j, ['description']);
    _whatsapp.text = J.str(j, ['whatsapp_number']);
    _facebook.text = J.str(j, ['facebook_url']);
    _instagram.text = J.str(j, ['instagram_url']);
    _seoTitle.text = J.str(j, ['seo_title']);
    _seoDesc.text = J.str(j, ['seo_description']);
  }

  Future<void> _run(Future<void> Function(ApiClient c) action) async {
    setState(() => _busy = true);
    try {
      await action(ref.read(apiClientProvider));
      ref.invalidate(_sharedWebProvider);
    } catch (e) {
      if (mounted) AppSnack.error(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _patch(Map<String, dynamic> body) =>
      _run((c) => c.patch<dynamic>(_path, data: body));

  Future<void> _save() async {
    final t = AppLocalizations.of(context);
    await _patch({
      'description': _desc.text.trim(),
      'whatsapp_number': _whatsapp.text.trim(),
      'facebook_url': _facebook.text.trim(),
      'instagram_url': _instagram.text.trim(),
      'seo_title': _seoTitle.text.trim(),
      'seo_description': _seoDesc.text.trim(),
    });
    if (mounted) AppSnack.success(context, t.commonSaved);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final async = ref.watch(_sharedWebProvider);

    Widget sw(Map<String, dynamic> j, String key, String label) =>
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(label),
          value: J.boolean(j, [key]),
          onChanged: _busy ? null : (v) => _patch({key: v}),
        );

    return Scaffold(
      appBar: AppHeaderBar(
        title: t.settingsSharedWeb,
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: async.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          message: errorText(context, e),
          retryLabel: t.retry,
          onRetry: () => ref.invalidate(_sharedWebProvider),
        ),
        data: (j) {
          _fill(j);
          final published = J.boolean(j, ['is_published']);
          // Public site link like the web: SHARE_WEB_URL/salon/<slug>.
          final slug = J.str(j, ['slug']);
          final url = '${Env.shareWebUrl}/salon/$slug';
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      J.str(j, ['name']),
                      style: AppTextStyles.section,
                    ),
                  ),
                  StatusChip(
                    label: published ? t.sharedWebPublished : t.sharedWebDraft,
                    kind: published ? StatusKind.success : StatusKind.neutral,
                  ),
                ],
              ),
              if (slug.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                _StoreLink(url: url, published: published),
              ],
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: published ? t.sharedWebUnpublish : t.sharedWebPublish,
                variant: published
                    ? AppButtonVariant.secondary
                    : AppButtonVariant.primary,
                isLoading: _busy,
                onPressed: _busy
                    ? null
                    : () => _run(
                        (c) => c.post<dynamic>(
                          '$_path/${published ? 'unpublish' : 'publish'}',
                        ),
                      ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(t.sharedWebShow, style: AppTextStyles.section),
              sw(j, 'show_services', t.navServices),
              sw(j, 'show_products', t.navProducts),
              sw(j, 'show_prices', t.sharedWebShowPrices),
              sw(j, 'allow_online_booking', t.sharedWebOnlineBooking),
              sw(j, 'booking_requires_approval', t.sharedWebNeedsApproval),
              const SizedBox(height: AppSpacing.lg),
              TextField(
                controller: _desc,
                maxLines: 3,
                decoration: InputDecoration(labelText: t.sharedWebDescription),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _whatsapp,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'WhatsApp'),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _facebook,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(labelText: 'Facebook'),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _instagram,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(labelText: 'Instagram'),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _seoTitle,
                decoration: InputDecoration(labelText: t.sharedWebSeoTitle),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _seoDesc,
                maxLines: 2,
                decoration: InputDecoration(labelText: t.sharedWebSeoDesc),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(label: t.save, isLoading: _busy, onPressed: _save),
            ],
          );
        },
      ),
    );
  }
}

/// Public store link card: the URL (selectable), Copy and Open buttons.
/// While the page is a draft the link is shown with a hint that it goes
/// live only after publishing.
class _StoreLink extends StatelessWidget {
  const _StoreLink({required this.url, required this.published});
  final String url;
  final bool published;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.sharedWebStoreLink,
            style: AppTextStyles.label.copyWith(color: AppColors.inkMuted),
          ),
          const SizedBox(height: AppSpacing.xs),
          SelectableText(
            url,
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.rose),
          ),
          if (!published) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              t.sharedWebLinkDraftHint,
              style: AppTextStyles.label.copyWith(color: AppColors.inkMuted),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: Text(t.sharedWebCopyLink),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: url));
                  if (context.mounted) {
                    AppSnack.success(context, t.sharedWebLinkCopied);
                  }
                },
              ),
              if (published)
                OutlinedButton.icon(
                  icon: const Icon(Icons.open_in_new_rounded, size: 18),
                  label: Text(t.commonView),
                  onPressed: () => launchUrl(
                    Uri.parse(url),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
