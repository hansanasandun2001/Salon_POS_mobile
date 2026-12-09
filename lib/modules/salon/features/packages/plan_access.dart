import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/core/widgets/app_header_bar.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/packages/packages_feature.dart';
import 'package:pos/platform/shell/shell_header_bar.dart';

/// Pages / features a plan can switch on. Same keyword rules as the web
/// (docs/WEB_REFERENCE.md §2.5): a feature is allowed when ANY string in the
/// plan's `features[]` contains one of its keywords (case-insensitive).
enum PlanFeature {
  appointments(['appointment']),
  pos(['pos', 'terminal', 'checkout']),
  services(['service']),
  // Checked BEFORE products on the web ("order" pages need "web order").
  webOrders(['web order']),
  products(['product', 'inventory']),
  customers(['customer', 'client']),
  staff(['staff & stylist', 'staff management', 'stylist management']),
  staffSettings(['role-based security', 'permissions matrix', 'staff role']),
  ledger(['ledger', 'income', 'expense']),
  expenses(['expense']),
  sharedWeb(['shared web']);

  const PlanFeature(this.keywords);
  final List<String> keywords;
}

/// The plan the salon is on: the plan whose id / code matches the current
/// subscription, or the FIRST plan when there is no subscription (web rule).
PricingPlan? activePlanOf(PackagesData d) {
  if (d.plans.isEmpty) return null;
  final id = d.currentPlanId;
  final code = (d.currentPlanCode ?? '').toLowerCase();
  if (id == null && code.isEmpty) return d.plans.first;
  for (final p in d.plans) {
    if (p.id == id || (code.isNotEmpty && p.code.toLowerCase() == code)) {
      return p;
    }
  }
  return d.plans.first;
}

/// `null` plan = no active plan = nothing allowed (web rule).
bool planAllows(PricingPlan? plan, PlanFeature feature) {
  if (plan == null) return false;
  final all = plan.features.map((f) => f.toLowerCase()).toList();
  return feature.keywords.any((k) => all.any((f) => f.contains(k)));
}

/// Loaded once per business (not auto-disposed, so tabs do not refetch).
final planProvider = FutureProvider<PricingPlan?>((ref) async {
  ref.watch(sessionProvider.select((s) => s.value?.businessId));
  return activePlanOf(await ref.watch(packagesRepositoryProvider).load());
});

/// Is [feature] allowed? While the plan is loading or the call failed we do
/// NOT lock anything (web: "while loading the page is allowed").
final planAllowsProvider = Provider.family<bool, PlanFeature>((ref, feature) {
  final async = ref.watch(planProvider);
  if (!async.hasValue) return true;
  return planAllows(async.value, feature);
});

/// Shows [child] when the plan allows [feature], else the "Upgrade Package"
/// page. [embedded] pages bring their own header.
class PlanGate extends ConsumerWidget {
  const PlanGate({
    super.key,
    required this.feature,
    required this.child,
    this.pushed = false,
  });

  final PlanFeature feature;
  final Widget child;

  /// Opened with a back button (settings sub-pages) instead of the menu.
  final bool pushed;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(planAllowsProvider(feature))
      ? child
      : Scaffold(
          appBar: pushed
              ? AppHeaderBar(
                  title: AppLocalizations.of(context).navPackages,
                  leading: IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .backButtonTooltip,
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                )
              : ShellHeaderBar(title: AppLocalizations.of(context).navPackages),
          body: const PackageLockedView(),
        );
}

/// "Upgrade Package" view for a feature the plan does not include.
class PackageLockedView extends StatelessWidget {
  const PackageLockedView({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.workspace_premium_outlined,
              size: 48,
              color: AppColors.rose,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              t.planLockedTitle,
              style: AppTextStyles.section,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              t.planLockedBody,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.inkMuted,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: t.planUpgradeButton,
              onPressed: () => context.go('/salon/packages'),
            ),
          ],
        ),
      ),
    );
  }
}
