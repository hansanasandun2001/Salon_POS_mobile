import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/data/json_read.dart';
import 'package:pos/core/network/api_client.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/core/widgets/app_card.dart';
import 'package:pos/core/widgets/empty_view.dart';
import 'package:pos/core/widgets/error_view.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/loading_view.dart';
import 'package:pos/core/widgets/status_chip.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/platform/shell/shell_header_bar.dart';

class PricingPlan {
  const PricingPlan({
    required this.id,
    required this.name,
    this.code = '',
    this.description = '',
    this.priceMonthly = 0,
    this.priceYearly = 0,
    this.maxStaff,
    this.maxServices,
    this.maxProducts,
    this.features = const [],
    this.popular = false,
  });

  final String id;
  final String name;
  final String code;
  final String description;
  final num priceMonthly;
  final num priceYearly;
  final int? maxStaff;
  final int? maxServices;

  /// Web default is 25 when the plan has none.
  final int? maxProducts;
  final List<String> features;
  final bool popular;

  factory PricingPlan.fromJson(Map<String, dynamic> j) => PricingPlan(
    id: J.str(j, ['id']),
    name: J.str(j, ['name']),
    code: J.str(j, ['code']),
    description: J.str(j, ['description']),
    priceMonthly: J.number(j, ['price_monthly']),
    priceYearly: J.number(j, ['price_yearly']),
    maxStaff: j['max_staff'] is num ? (j['max_staff'] as num).toInt() : null,
    maxServices: j['max_services'] is num
        ? (j['max_services'] as num).toInt()
        : null,
    maxProducts: j['max_products'] is num
        ? (j['max_products'] as num).toInt()
        : null,
    features: J.strings(j, ['features']),
    popular: J.boolean(j, ['is_popular']),
  );
}

class PackagesData {
  const PackagesData(
    this.plans,
    this.currentPlanId,
    this.currentPlanName,
    this.cycle, {
    this.currentPlanCode,
  });
  final List<PricingPlan> plans;
  final String? currentPlanCode;
  final String? currentPlanId;
  final String? currentPlanName;
  final String cycle;
}

class PackagesRepository {
  const PackagesRepository(this._client);
  final ApiClient _client;

  static const _base = '/api/v1/salon/packages';

  Future<PackagesData> load() async {
    final raw = await _client.get<Map<String, dynamic>>(_base);
    final sub = J.map(raw, ['current_subscription']);
    return PackagesData(
      J.list(raw, ['plans']).map(PricingPlan.fromJson).toList(),
      J.strOrNull(sub, ['plan_id']),
      J.strOrNull(sub, ['plan_name']),
      J.str(sub, ['billing_cycle']),
      currentPlanCode: J.strOrNull(sub, ['plan_code']),
    );
  }

  /// Sends the upgrade request. Errors are NOT hidden (the web fakes success).
  Future<void> requestUpgrade(String planId, String cycle, String? notes) =>
      _client.post<dynamic>(
        '$_base/request-upgrade',
        data: {'plan_id': planId, 'billing_cycle': cycle, 'notes': ?notes},
      );
}

final packagesRepositoryProvider = Provider<PackagesRepository>(
  (ref) => PackagesRepository(ref.watch(apiClientProvider)),
);

final packagesProvider = FutureProvider.autoDispose<PackagesData>(
  (ref) => ref.watch(packagesRepositoryProvider).load(),
);

/// Packages page: plans, your plan, monthly / yearly switch, request upgrade.
class PackagesScreen extends ConsumerStatefulWidget {
  const PackagesScreen({super.key});

  @override
  ConsumerState<PackagesScreen> createState() => _PackagesScreenState();
}

class _PackagesScreenState extends ConsumerState<PackagesScreen> {
  bool _yearly = false;
  String? _sending;

  Future<void> _request(PricingPlan p) async {
    final t = AppLocalizations.of(context);
    final notes = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${t.packagesRequest}: ${p.name}'),
        content: TextField(
          controller: notes,
          maxLines: 3,
          decoration: InputDecoration(labelText: t.packagesNotes),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(t.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(t.packagesRequest),
          ),
        ],
      ),
    );
    final text = notes.text.trim();
    notes.dispose();
    if (ok != true) return;
    setState(() => _sending = p.id);
    try {
      await ref
          .read(packagesRepositoryProvider)
          .requestUpgrade(
            p.id,
            _yearly ? 'yearly' : 'monthly',
            text.isEmpty ? null : text,
          );
      if (mounted) AppSnack.success(context, t.packagesRequestSent);
    } catch (e) {
      if (mounted) AppSnack.error(context, e);
    } finally {
      if (mounted) setState(() => _sending = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final async = ref.watch(packagesProvider);
    return Scaffold(
      appBar: ShellHeaderBar(title: t.packagesTitle),
      body: async.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          message: errorText(context, e),
          retryLabel: t.retry,
          onRetry: () => ref.invalidate(packagesProvider),
        ),
        data: (d) => d.plans.isEmpty
            ? EmptyView(
                icon: Icons.auto_awesome_outlined,
                title: t.packagesNone,
              )
            : RefreshIndicator(
                onRefresh: () async => ref.refresh(packagesProvider.future),
                child: ListView(
                  padding: const EdgeInsets.all(AppSpacing.screenPadding),
                  children: [
                    if (d.currentPlanName != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: Text(
                          '${t.packagesCurrent}: ${d.currentPlanName}',
                          style: AppTextStyles.section,
                        ),
                      ),
                    SegmentedButton<bool>(
                      segments: [
                        ButtonSegment(
                          value: false,
                          label: Text(t.packagesMonthly),
                        ),
                        ButtonSegment(
                          value: true,
                          label: Text(t.packagesYearly),
                        ),
                      ],
                      selected: {_yearly},
                      onSelectionChanged: (s) =>
                          setState(() => _yearly = s.first),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    for (final p in d.plans) ...[
                      _PlanCard(
                        plan: p,
                        yearly: _yearly,
                        current: p.id == d.currentPlanId,
                        sending: _sending == p.id,
                        onRequest: () => _request(p),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                  ],
                ),
              ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.yearly,
    required this.current,
    required this.sending,
    required this.onRequest,
  });

  final PricingPlan plan;
  final bool yearly;
  final bool current;
  final bool sending;
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final price = yearly ? plan.priceYearly : plan.priceMonthly;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(plan.name, style: AppTextStyles.section)),
              if (plan.popular)
                StatusChip(label: t.packagesPopular, kind: StatusKind.warning),
              if (current) ...[
                const SizedBox(width: AppSpacing.xs),
                StatusChip(label: t.profileCurrent, kind: StatusKind.success),
              ],
            ],
          ),
          if (plan.description.isNotEmpty)
            Text(
              plan.description,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.inkMuted,
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${Money.format(price)} ${yearly ? t.packagesPerYear : t.packagesPerMonth}',
            style: AppTextStyles.section.copyWith(color: AppColors.rose),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              _LimitBox(label: t.limitStaff, value: plan.maxStaff ?? 1),
              const SizedBox(width: AppSpacing.sm),
              _LimitBox(label: t.limitServices, value: plan.maxServices ?? 5),
              const SizedBox(width: AppSpacing.sm),
              _LimitBox(
                label: t.limitProducts,
                value: (plan.maxProducts ?? 0) > 0 ? plan.maxProducts! : 25,
              ),
            ],
          ),
          for (final f in plan.features)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_rounded,
                    size: 18,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Text(f, style: AppTextStyles.bodySmall)),
                ],
              ),
            ),
          if (!current) ...[
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: t.packagesSwitch,
              isLoading: sending,
              onPressed: sending ? null : onRequest,
            ),
          ],
        ],
      ),
    );
  }
}

/// Small box with a plan limit (Staff / Services / Products).
class _LimitBox extends StatelessWidget {
  const _LimitBox({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.petal,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text('$value', style: AppTextStyles.section),
          Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.label.copyWith(color: AppColors.inkMuted),
          ),
        ],
      ),
    ),
  );
}
