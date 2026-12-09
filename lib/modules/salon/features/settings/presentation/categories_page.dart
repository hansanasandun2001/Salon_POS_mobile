import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/widgets/offline/online_only.dart';
import 'package:pos/core/data/option_item.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/widgets/app_header_bar.dart';
import 'package:pos/core/widgets/empty_view.dart';
import 'package:pos/core/widgets/error_view.dart';
import 'package:pos/core/widgets/list_row_card.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/lists/confirm_dialog.dart';
import 'package:pos/core/widgets/loading_view.dart';
import 'package:pos/core/widgets/status_chip.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/settings/data/settings_repository.dart';
import 'package:pos/modules/salon/features/settings/presentation/widgets/category_form_dialog.dart';

/// Add / edit / delete the categories of one kind, like the web table:
/// code `CAT-01`, name, description, item count, status. [path] is the
/// endpoint under /api/v1/salon (docs/API.md), [title] the page title.
class CategoriesPage extends ConsumerWidget {
  const CategoriesPage({
    super.key,
    required this.path,
    required this.title,
    this.embedded = false,
  });

  final String path;
  final String title;

  /// Inside the Category Settings tabs: no header of its own.
  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final repo = ref.read(settingsRepositoryProvider);
    final async = ref.watch(categoriesProvider(path));

    Future<void> run(Future<void> Function() a, String done) async {
      try {
        await a();
        ref.invalidate(categoriesProvider(path));
        if (context.mounted) AppSnack.success(context, done);
      } catch (e) {
        if (context.mounted) AppSnack.error(context, e);
      }
    }

    Future<void> edit([OptionItem? c]) async {
      final f = await showCategoryForm(context, current: c);
      if (f == null) return;
      await run(
        () => c == null
            ? repo.createCategory(
                path,
                f.label,
                description: f.description,
                active: f.active,
              )
            : repo.updateCategory(
                path,
                c.id,
                f.label,
                description: f.description,
                active: f.active,
              ),
        t.commonSaved,
      );
    }

    Widget tile(int i, OptionItem c) => ListRowCard(
      title: c.label,
      subtitle: [
        'CAT-${(i + 1).toString().padLeft(2, '0')}',
        if (c.itemCount != null) t.categoryItems('${c.itemCount}'),
        if (c.description.isNotEmpty) c.description,
      ].join(' · '),
      showChevron: false,
      onTap: () => edit(c),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          StatusChip(
            label: c.active ? t.commonActive : t.commonInactive,
            kind: c.active ? StatusKind.success : StatusKind.neutral,
          ),
          IconButton(
            tooltip: t.commonDelete,
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () async {
              if (!requireOnline(context, ref)) return;
              if (await confirmDialog(context)) {
                await run(
                  () => repo.deleteCategory(path, c.id),
                  t.commonDeleted,
                );
              }
            },
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: embedded ? Colors.transparent : null,
      appBar: embedded
          ? null
          : AppHeaderBar(
              title: title,
              leading: IconButton(
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
      floatingActionButton: OnlineOnlyFab(
        heroTag: path,
        onPressed: edit,
        icon: const Icon(Icons.add_rounded),
        label: Text(t.categoryAdd),
      ),
      body: async.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          message: errorText(context, e),
          retryLabel: t.retry,
          onRetry: () => ref.invalidate(categoriesProvider(path)),
        ),
        data: (items) => RefreshIndicator(
          onRefresh: () async => ref.refresh(categoriesProvider(path).future),
          child: items.isEmpty
              ? ListView(
                  children: [
                    EmptyView(
                      icon: Icons.category_outlined,
                      title: t.categoryNoneYet,
                    ),
                  ],
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenPadding,
                    AppSpacing.md,
                    AppSpacing.screenPadding,
                    AppSizes.fabClearance,
                  ),
                  itemCount: items.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (_, i) => tile(i, items[i]),
                ),
        ),
      ),
    );
  }
}
