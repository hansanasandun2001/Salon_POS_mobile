import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/widgets/fitted_dropdown.dart';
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
import 'package:pos/modules/salon/features/customers/domain/customer.dart';
import 'package:pos/modules/salon/features/customers/domain/customer_merge.dart';
import 'package:pos/modules/salon/features/customers/presentation/customer_detail_page.dart';
import 'package:pos/modules/salon/features/customers/presentation/customer_form_page.dart';
import 'package:pos/modules/salon/features/customers/presentation/customers_providers.dart';
import 'package:pos/modules/salon/salon_permissions.dart';
import 'package:pos/platform/shell/shell_header_bar.dart';

/// Customers: stats, search, gender + sort, one row per phone number
/// (duplicates merged like the web), add button. [initialQuery] comes from
/// global search (`customers?q=`).
class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key, this.initialQuery = ''});

  final String initialQuery;

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.initialQuery.isNotEmpty) {
      Future.microtask(
        () => ref
            .read(customerFiltersProvider.notifier)
            .setSearch(widget.initialQuery),
      );
    }
  }

  void _reload() => ref.invalidate(allCustomersProvider);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final list = ref.watch(customersProvider);
    final stats = ref.watch(customerStatsProvider);
    final f = ref.watch(customerFiltersProvider);
    final fn = ref.read(customerFiltersProvider.notifier);
    final canManage = ref
        .watch(permissionsProvider)
        .can(SalonPermissions.customersManage);
    final genders = {
      '': t.commonAll,
      'female': t.genderFemale,
      'male': t.genderMale,
      'other': t.genderOther,
      'prefer_not_to_say': t.genderPreferNot,
    };
    final sorts = {
      CustomerSort.recent: t.customerSortRecent,
      CustomerSort.visits: t.customerSortVisits,
      CustomerSort.spent: t.customerSortSpent,
      CustomerSort.name: t.customerSortName,
    };

    return Scaffold(
      appBar: ShellHeaderBar(title: t.navCustomers),
      floatingActionButton: canManage
          ? FloatingActionButton.extended(
              onPressed: () async {
                if (await pushPage<bool>(context, const CustomerFormPage()) ==
                    true) {
                  _reload();
                }
              },
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: Text(t.commonAdd),
            )
          : null,
      body: PagedListView<Customer>(
        value: list,
        onRefresh: () async => _reload(),
        onLoadMore: () async {},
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
                initialValue: widget.initialQuery,
                onChanged: fn.setSearch,
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: f.gender,
                      isExpanded: true,
                      selectedItemBuilder: fittedSelected(
                        genders.values.toList(),
                      ),
                      decoration: InputDecoration(
                        labelText: t.customerGender,
                        isDense: true,
                      ),
                      items: [
                        for (final e in genders.entries)
                          DropdownMenuItem(
                            value: e.key,
                            child: Text(
                              e.value,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (v) => fn.setGender(v ?? ''),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: DropdownButtonFormField<CustomerSort>(
                      initialValue: f.sort,
                      isExpanded: true,
                      selectedItemBuilder: fittedSelected(
                        sorts.values.toList(),
                      ),
                      decoration: InputDecoration(
                        labelText: t.commonSortBy,
                        isDense: true,
                      ),
                      items: [
                        for (final e in sorts.entries)
                          DropdownMenuItem(
                            value: e.key,
                            child: Text(
                              e.value,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (v) => fn.setSort(v ?? CustomerSort.recent),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        itemBuilder: (context, c) => ListRowCard(
          title: c.name,
          subtitle: [
            if (c.otherNames.isNotEmpty)
              t.customerAlso(c.otherNames.join(', ')),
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
              _reload();
            }
          },
        ),
      ),
    );
  }
}
