import 'package:flutter/material.dart';
import 'package:pos/core/widgets/offline/online_only.dart';
import 'package:pos/core/utils/text_format.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/widgets/list_row_card.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/lists/confirm_dialog.dart';
import 'package:pos/core/widgets/lists/debounced_search.dart';
import 'package:pos/core/widgets/lists/filter_chips.dart';
import 'package:pos/core/widgets/lists/paged_list_view.dart';
import 'package:pos/core/widgets/lists/push_page.dart';
import 'package:pos/core/widgets/status_chip.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/staff/domain/staff_member.dart';
import 'package:pos/modules/salon/features/staff/presentation/staff_form_page.dart';
import 'package:pos/modules/salon/features/staff/presentation/staff_providers.dart';
import 'package:pos/platform/shell/shell_header_bar.dart';

/// Staff page (needs `manageStaff`, so every button here is allowed).
class StaffScreen extends ConsumerWidget {
  const StaffScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final list = ref.watch(staffListProvider);
    final notifier = ref.read(staffListProvider.notifier);
    final filters = ref.watch(staffFiltersProvider);

    Future<void> open([StaffMember? m]) async {
      if (await pushPage<bool>(context, StaffFormPage(member: m)) == true) {
        notifier.refresh();
      }
    }

    Future<void> remove(StaffMember m) async {
      if (!requireOnline(context, ref)) return;
      final ok = await confirmDialog(context, message: t.staffDeleteMessage);
      if (!ok) return;
      try {
        await ref.read(staffRepositoryProvider).delete(m.id);
        if (context.mounted) AppSnack.success(context, t.commonDeleted);
        notifier.refresh();
      } catch (e) {
        if (context.mounted) AppSnack.error(context, e);
      }
    }

    Future<void> toggle(StaffMember m) async {
      try {
        await ref.read(staffRepositoryProvider).toggle(m.id);
        if (context.mounted) AppSnack.success(context, t.commonSaved);
        notifier.refresh();
      } catch (e) {
        if (context.mounted) AppSnack.error(context, e);
      }
    }

    String statusLabel(String s) => switch (s) {
      'active' => t.commonActive,
      'on_leave' => t.staffStatusOnLeave,
      'break' => t.staffStatusBreak,
      _ => t.commonInactive,
    };

    return Scaffold(
      appBar: ShellHeaderBar(title: t.navStaff),
      floatingActionButton: OnlineOnlyFab(
        onPressed: open,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: Text(t.commonAdd),
      ),
      body: PagedListView(
        value: list,
        onRefresh: notifier.refresh,
        onLoadMore: notifier.loadMore,
        emptyIcon: Icons.badge_outlined,
        emptyTitle: t.staffNone,
        emptyMessage: t.staffNoneMessage,
        header: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Column(
            children: [
              DebouncedSearch(
                hint: t.staffSearch,
                onChanged: ref.read(staffFiltersProvider.notifier).setSearch,
              ),
              const SizedBox(height: AppSpacing.md),
              FilterChips(
                labels: [t.commonAll, t.commonActive, t.commonInactive],
                selected: filters.status,
                onChanged: ref.read(staffFiltersProvider.notifier).setStatus,
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<StaffSort>(
                initialValue: filters.sort,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: t.commonSortBy,
                  isDense: true,
                ),
                items: [
                  DropdownMenuItem(
                    value: StaffSort.name,
                    child: Text(t.customerSortName),
                  ),
                  DropdownMenuItem(
                    value: StaffSort.appointments,
                    child: Text(t.navAppointments),
                  ),
                  DropdownMenuItem(
                    value: StaffSort.commission,
                    child: Text(t.staffCommission),
                  ),
                ],
                onChanged: (v) => ref
                    .read(staffFiltersProvider.notifier)
                    .setSort(v ?? StaffSort.name),
              ),
            ],
          ),
        ),
        itemBuilder: (context, m) => ListRowCard(
          title: m.name,
          subtitle: [
            titleCase(m.role),
            m.phone,
            m.email,
          ].where((s) => s.isNotEmpty).join(' · '),
          trailing: StatusChip(
            label: statusLabel(m.status),
            kind: m.isActive ? StatusKind.success : StatusKind.neutral,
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
                      open(m);
                    },
                  ),
                  ListTile(
                    leading: Icon(
                      m.isActive
                          ? Icons.toggle_off_outlined
                          : Icons.toggle_on_outlined,
                    ),
                    title: Text(m.isActive ? t.commonInactive : t.commonActive),
                    onTap: () {
                      Navigator.pop(ctx);
                      toggle(m);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.delete_outline_rounded),
                    title: Text(t.commonDelete),
                    onTap: () {
                      Navigator.pop(ctx);
                      remove(m);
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
