import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/widgets/list_row_card.dart';
import 'package:pos/core/widgets/lists/debounced_search.dart';
import 'package:pos/core/widgets/lists/paged_list_view.dart';
import 'package:pos/core/widgets/lists/push_page.dart';
import 'package:pos/core/widgets/lists/stat_strip.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/customers/presentation/customer_detail_page.dart';
import 'package:pos/modules/salon/features/customers/presentation/customer_form_page.dart';
import 'package:pos/modules/salon/features/customers/presentation/customers_providers.dart';
import 'package:pos/modules/salon/salon_permissions.dart';
import 'package:pos/platform/shell/shell_header_bar.dart';

/// Customers tab: stats, search, paged list, add button.
class CustomersScreen extends ConsumerWidget {
  const CustomersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final list = ref.watch(customersProvider);
    final notifier = ref.read(customersProvider.notifier);
    final stats = ref.watch(customerStatsProvider).value;
    final canManage = ref
        .watch(permissionsProvider)
        .can(SalonPermissions.customersManage);

    void reload() {
      ref.invalidate(customerStatsProvider);
      notifier.refresh();
    }

    return Scaffold(
      appBar: ShellHeaderBar(title: t.navCustomers),
      floatingActionButton: canManage
          ? FloatingActionButton.extended(
              onPressed: () async {
                if (await pushPage<bool>(context, const CustomerFormPage()) ==
                    true) {
                  reload();
                }
              },
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: Text(t.commonAdd),
            )
          : null,
      body: PagedListView(
        value: list,
        onRefresh: () async => reload(),
        onLoadMore: notifier.loadMore,
        emptyIcon: Icons.people_outline_rounded,
        emptyTitle: t.customerNone,
        emptyMessage: canManage ? t.customerNoneMessage : null,
        header: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Column(
            children: [
              StatStrip(
                boxes: stats == null
                    ? null
                    : [
                        StatBox(t.customerStatTotal, '${stats.total}'),
                        StatBox(t.customerStatVisits, '${stats.visits}'),
                        StatBox(
                          t.customerStatRevenue,
                          Money.format(stats.revenue),
                        ),
                        StatBox(
                          t.customerStatAvg,
                          Money.format(stats.avgSpend),
                        ),
                      ],
              ),
              const SizedBox(height: AppSpacing.md),
              DebouncedSearch(
                hint: t.customerSearch,
                onChanged: (v) =>
                    ref.read(customerSearchProvider.notifier).set(v),
              ),
            ],
          ),
        ),
        itemBuilder: (context, c) => ListRowCard(
          title: c.name,
          subtitle: [
            c.phone,
            if (c.email != null) c.email!,
            if (c.lastVisit != null) '${t.customerLastVisit}: ${c.lastVisit}',
          ].where((e) => e.isNotEmpty).join(' · '),
          trailing: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (c.totalSpent > 0) Text(Money.format(c.totalSpent)),
              Text(
                t.customerVisitCount(c.totalVisits),
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.inkMuted,
                ),
              ),
            ],
          ),
          onTap: () async {
            if (await pushPage<bool>(
                  context,
                  CustomerDetailPage(customer: c),
                ) ==
                true) {
              reload();
            }
          },
        ),
      ),
    );
  }
}
