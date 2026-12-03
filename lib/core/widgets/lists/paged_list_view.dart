import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/data/paged.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/widgets/empty_view.dart';
import 'package:pos/core/widgets/error_view.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/loading_view.dart';
import 'package:pos/l10n/app_localizations.dart';

/// The one list screen body: skeleton while loading, error + retry, empty
/// state, pull-to-refresh, lazy items, "load more" at the end.
/// It only shows data; state comes from a [PagedNotifier] (core/data/paged.dart).
class PagedListView<T> extends StatelessWidget {
  const PagedListView({
    super.key,
    required this.value,
    required this.itemBuilder,
    required this.onRefresh,
    required this.onLoadMore,
    this.header,
    this.emptyTitle,
    this.emptyMessage,
    this.emptyIcon = Icons.inbox_rounded,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpacing.screenPadding,
      AppSpacing.sm,
      AppSpacing.screenPadding,
      AppSizes.fabClearance,
    ),
  });

  final AsyncValue<PagedState<T>> value;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final Future<void> Function() onRefresh;
  final VoidCallback onLoadMore;

  /// Shown above the items (stat cards, filters). Scrolls with the list.
  final Widget? header;
  final String? emptyTitle;
  final String? emptyMessage;
  final IconData emptyIcon;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final data = value.value; // keeps old items while refreshing
    if (data == null) {
      if (value.hasError) {
        return ListView(
          padding: padding,
          children: [
            ?header,
            SizedBox(
              height: 360,
              child: ErrorView(
                message: errorText(context, value.error!),
                retryLabel: t.retry,
                onRetry: onRefresh,
              ),
            ),
          ],
        );
      }
      return const LoadingView();
    }
    final headerCount = header == null ? 0 : 1;
    final empty = data.items.isEmpty;
    final bodyCount = empty ? 1 : data.items.length;
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.pixels >= n.metrics.maxScrollExtent - 300) {
            onLoadMore();
          }
          return false;
        },
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: padding,
          itemCount: headerCount + bodyCount + 1,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, i) {
            if (i < headerCount) return header!;
            final idx = i - headerCount;
            if (idx >= bodyCount) return _footer(context, data, t);
            if (empty) {
              return SizedBox(
                height: 320,
                child: EmptyView(
                  icon: emptyIcon,
                  title: emptyTitle ?? t.commonNoResults,
                  message: emptyMessage ?? t.commonNoResultsMessage,
                ),
              );
            }
            return itemBuilder(context, data.items[idx]);
          },
        ),
      ),
    );
  }

  Widget _footer(BuildContext context, PagedState<T> data, AppLocalizations t) {
    if (data.loadingMore) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }
    if (data.loadMoreFailed) {
      return TextButton(
        onPressed: onLoadMore,
        child: Text(t.commonLoadMoreFailed),
      );
    }
    return const SizedBox.shrink();
  }
}
