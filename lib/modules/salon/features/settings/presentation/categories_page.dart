import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/widgets/app_header_bar.dart';
import 'package:pos/core/widgets/empty_view.dart';
import 'package:pos/core/widgets/error_view.dart';
import 'package:pos/core/widgets/list_row_card.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/lists/confirm_dialog.dart';
import 'package:pos/core/widgets/loading_view.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/settings/data/settings_repository.dart';

/// Add / rename / delete the categories of one kind. [path] is the endpoint
/// under /api/v1/salon (docs/API.md), [title] the page title.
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

    Future<void> run(Future<void> Function() a) async {
      try {
        await a();
        ref.invalidate(categoriesProvider(path));
      } catch (e) {
        if (context.mounted) AppSnack.error(context, e);
      }
    }

    Future<void> edit([String? id, String? current]) async {
      final c = TextEditingController(text: current);
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(id == null ? t.categoryAdd : t.categoryEdit),
          content: TextField(
            controller: c,
            autofocus: true,
            decoration: InputDecoration(labelText: t.categoryLabel),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(t.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(t.save),
            ),
          ],
        ),
      );
      final label = c.text.trim();
      c.dispose();
      if (ok != true || label.isEmpty) return;
      await run(
        () => id == null
            ? repo.createCategory(path, label)
            : repo.updateCategory(path, id, label),
      );
    }

    return Scaffold(
      backgroundColor: embedded ? Colors.transparent : null,
      appBar: embedded
          ? null
          : AppHeaderBar(
              title: title,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: edit,
        icon: const Icon(Icons.add_rounded),
        label: Text(t.commonAdd),
      ),
      body: async.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          message: errorText(context, e),
          retryLabel: t.retry,
          onRetry: () => ref.invalidate(categoriesProvider(path)),
        ),
        data: (items) => items.isEmpty
            ? EmptyView(icon: Icons.category_outlined, title: t.categoryNoneYet)
            : RefreshIndicator(
                onRefresh: () async =>
                    ref.refresh(categoriesProvider(path).future),
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenPadding,
                    AppSpacing.md,
                    AppSpacing.screenPadding,
                    96,
                  ),
                  itemCount: items.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (_, i) {
                    final c = items[i];
                    return ListRowCard(
                      title: c.label,
                      showChevron: false,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: t.commonEdit,
                            icon: const Icon(Icons.edit_outlined),
                            onPressed: () => edit(c.id, c.label),
                          ),
                          IconButton(
                            tooltip: t.commonDelete,
                            icon: const Icon(Icons.delete_outline_rounded),
                            onPressed: () async {
                              if (await confirmDialog(context)) {
                                await run(
                                  () => repo.deleteCategory(path, c.id),
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }
}
