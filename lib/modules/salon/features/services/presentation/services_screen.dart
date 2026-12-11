import 'package:flutter/material.dart';
import 'package:pos/core/widgets/offline/online_only.dart';
import 'package:pos/modules/salon/shared/share_catalog_button.dart';
import 'package:pos/core/utils/text_format.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/widgets/list_row_card.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/lists/confirm_dialog.dart';
import 'package:pos/core/widgets/lists/debounced_search.dart';
import 'package:pos/core/widgets/lists/filter_chips.dart';
import 'package:pos/core/widgets/lists/paged_list_view.dart';
import 'package:pos/core/widgets/lists/push_page.dart';
import 'package:pos/core/widgets/lists/stat_strip.dart';
import 'package:pos/core/widgets/status_chip.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/services/domain/service_item.dart';
import 'package:pos/modules/salon/features/services/presentation/service_form_page.dart';
import 'package:pos/modules/salon/features/services/presentation/services_providers.dart';
import 'package:pos/platform/shell/shell_header_bar.dart';

/// Services page (needs `manageServices`, so every button here is allowed).
class ServicesScreen extends ConsumerStatefulWidget {
  const ServicesScreen({super.key, this.initialQuery = ''});

  /// Global search deep link (`services?q=`).
  final String initialQuery;

  @override
  ConsumerState<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends ConsumerState<ServicesScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.initialQuery.isNotEmpty) {
      Future.microtask(
        () => ref
            .read(serviceFiltersProvider.notifier)
            .setSearch(widget.initialQuery),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final list = ref.watch(servicesProvider);
    final notifier = ref.read(servicesProvider.notifier);
    final labels = {
      for (final c in ref.watch(serviceCategoriesProvider).value ?? const [])
        c.value: c.label,
    };
    String categoryName(String v) => labels[v] ?? titleCase(v);
    final filters = ref.watch(serviceFiltersProvider);
    final stats = ref.watch(serviceStatsProvider).value;

    Future<void> open([ServiceItem? s]) async {
      if (await pushPage<bool>(context, ServiceFormPage(service: s)) == true) {
        notifier.refresh();
      }
    }

    Future<void> remove(ServiceItem s) async {
      if (!requireOnline(context, ref)) return;
      final ok = await confirmDialog(context, message: t.serviceDeleteMessage);
      if (!ok) return;
      try {
        await ref.read(servicesRepositoryProvider).delete(s.id);
        if (context.mounted) AppSnack.success(context, t.commonDeleted);
        notifier.refresh();
      } catch (e) {
        if (context.mounted) AppSnack.error(context, e);
      }
    }

    Future<void> toggle(ServiceItem s) async {
      try {
        await ref.read(servicesRepositoryProvider).toggle(s.id);
        if (context.mounted) AppSnack.success(context, t.commonSaved);
        notifier.refresh();
      } catch (e) {
        if (context.mounted) AppSnack.error(context, e);
      }
    }

    return Scaffold(
      appBar: ShellHeaderBar(title: t.navServices),
      floatingActionButton: OnlineOnlyFab(
        onPressed: open,
        icon: const Icon(Icons.add_rounded),
        label: Text(t.commonAdd),
      ),
      body: PagedListView(
        value: list,
        onRefresh: () async {
          ref.invalidate(serviceStatsProvider);
          await notifier.refresh();
        },
        onLoadMore: notifier.loadMore,
        emptyIcon: Icons.content_cut_rounded,
        emptyTitle: t.serviceNone,
        emptyMessage: t.serviceNoneMessage,
        header: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Column(
            children: [
              const ShareCatalogButton(kind: 'services'),
              StatStrip(
                boxes: stats == null
                    ? null
                    : [
                        StatBox(t.serviceStatTotal, '${stats[0]}'),
                        StatBox(t.serviceStatCategories, '${stats[1]}'),
                        StatBox(t.commonActive, '${stats[2]}'),
                        StatBox(t.commonInactive, '${stats[3]}'),
                      ],
              ),
              const SizedBox(height: AppSpacing.md),
              DebouncedSearch(
                hint: t.serviceSearch,
                initialValue: widget.initialQuery,
                onChanged: ref.read(serviceFiltersProvider.notifier).setSearch,
              ),
              const SizedBox(height: AppSpacing.md),
              FilterChips(
                labels: [t.commonAll, t.commonActive, t.commonInactive],
                selected: filters.status,
                onChanged: ref.read(serviceFiltersProvider.notifier).setStatus,
              ),
            ],
          ),
        ),
        itemBuilder: (context, s) => ListRowCard(
          title: s.name,
          subtitle: [
            if (s.category.isNotEmpty) categoryName(s.category),
            t.serviceMinutes('${s.durationMinutes}'),
            Money.format(s.price),
            if (s.description.isNotEmpty) s.description,
          ].join(' · '),
          trailing: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              StatusChip(
                label: s.isActive ? t.commonActive : t.commonInactive,
                kind: s.isActive ? StatusKind.success : StatusKind.neutral,
              ),
              if (s.popular) ...[
                const SizedBox(height: AppSpacing.xs),
                StatusChip(label: t.servicePopular, kind: StatusKind.warning),
              ],
            ],
          ),
          onTap: () => showModalBottomSheet<void>(
            context: context,
            showDragHandle: true,
            builder: (ctx) => SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(Icons.edit_outlined),
                    title: Text(t.commonEdit),
                    onTap: () {
                      Navigator.pop(ctx);
                      open(s);
                    },
                  ),
                  ListTile(
                    leading: Icon(
                      s.isActive
                          ? Icons.toggle_off_outlined
                          : Icons.toggle_on_outlined,
                    ),
                    title: Text(s.isActive ? t.commonInactive : t.commonActive),
                    onTap: () {
                      Navigator.pop(ctx);
                      toggle(s);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.delete_outline_rounded),
                    title: Text(t.commonDelete),
                    onTap: () {
                      Navigator.pop(ctx);
                      remove(s);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
