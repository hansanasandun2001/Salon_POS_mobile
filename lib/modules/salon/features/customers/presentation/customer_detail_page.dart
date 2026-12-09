import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/widgets/offline/online_only.dart';
import 'package:pos/core/auth/permissions.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/core/widgets/app_header_bar.dart';
import 'package:pos/core/widgets/display_row.dart';
import 'package:pos/core/widgets/error_view.dart';
import 'package:pos/core/widgets/list_row_card.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/lists/confirm_dialog.dart';
import 'package:pos/core/widgets/lists/push_page.dart';
import 'package:pos/core/widgets/loading_view.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/customers/domain/customer.dart';
import 'package:pos/modules/salon/features/customers/presentation/customer_form_page.dart';
import 'package:pos/modules/salon/features/customers/presentation/customers_providers.dart';
import 'package:pos/modules/salon/salon_permissions.dart';

/// Customer profile + visit history, with edit / delete for people allowed.
class CustomerDetailPage extends ConsumerWidget {
  const CustomerDetailPage({super.key, required this.customer});

  final Customer customer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    // Merged rows (same phone) show the history of every record.
    final ids = customer.allIds.join(',');
    final history = ref.watch(customerHistoryProvider(ids));
    final canManage = ref
        .watch(permissionsProvider)
        .can(SalonPermissions.customersManage);

    Future<void> delete() async {
      if (!requireOnline(context, ref)) return;
      if (!await confirmDialog(context, message: t.customerDeleteMessage)) {
        return;
      }
      try {
        await ref.read(customersRepositoryProvider).delete(customer.id);
        if (!context.mounted) return;
        AppSnack.success(context, t.commonDeleted);
        Navigator.of(context).pop(true);
      } catch (e) {
        if (context.mounted) AppSnack.error(context, e);
      }
    }

    return Scaffold(
      appBar: AppHeaderBar(
        title: customer.name,
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          if (customer.otherNames.isNotEmpty)
            DisplayRow(
              label: t.customerAlsoKnownAs,
              value: customer.otherNames.join(', '),
            ),
          DisplayRow(label: t.commonPhone, value: customer.phone),
          if (customer.email != null)
            DisplayRow(label: t.commonEmail, value: customer.email!),
          DisplayRow(label: t.customerVisits, value: '${customer.totalVisits}'),
          DisplayRow(
            label: t.customerSpent,
            value: Money.format(customer.totalSpent),
          ),
          if (customer.lastVisit != null)
            DisplayRow(label: t.customerLastVisit, value: customer.lastVisit!),
          if (canManage) ...[
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: t.commonEdit,
              variant: AppButtonVariant.secondary,
              onPressed: () async {
                final saved = await pushPage<bool>(
                  context,
                  CustomerFormPage(customer: customer),
                );
                if (saved == true && context.mounted) {
                  Navigator.of(context).pop(true);
                }
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: t.commonDelete,
              variant: AppButtonVariant.text,
              onPressed: delete,
            ),
          ],
          const SizedBox(height: AppSpacing.sectionGap),
          Text(t.customerHistory, style: AppTextStyles.section),
          const SizedBox(height: AppSpacing.md),
          history.when(
            loading: () =>
                const SizedBox(height: 160, child: LoadingView(itemCount: 2)),
            error: (e, _) => SizedBox(
              height: 200,
              child: ErrorView(
                message: errorText(context, e),
                retryLabel: t.retry,
                onRetry: () => ref.invalidate(customerHistoryProvider(ids)),
              ),
            ),
            data: (rows) => rows.isEmpty
                ? Text(
                    t.customerNoHistory,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.inkMuted,
                    ),
                  )
                : Column(
                    children: [
                      for (final v in rows) ...[
                        ListRowCard(
                          title: v.service.isEmpty ? v.number : v.service,
                          subtitle: [
                            [
                              v.date,
                              v.staff,
                            ].where((s) => s.isNotEmpty).join(' · '),
                            // Treatment / allergy notes from checkout (B2).
                            if (v.notes.isNotEmpty)
                              '${t.notesTitle}: ${v.notes}',
                          ].where((s) => s.isNotEmpty).join('\n'),
                          trailing: Text(
                            Money.format(v.price),
                            style: AppTextStyles.body,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
