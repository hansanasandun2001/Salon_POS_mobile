import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/widgets/empty_view.dart';
import 'package:pos/core/widgets/error_view.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/loading_view.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/appointments/domain/appointment.dart';
import 'package:pos/modules/salon/features/checkout/presentation/pos_providers.dart';

/// "Load Appointment": pick a booking that is waiting for payment.
Future<Appointment?> pickOpenAppointment(BuildContext context) =>
    showModalBottomSheet<Appointment>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: const _Sheet(),
      ),
    );

class _Sheet extends ConsumerWidget {
  const _Sheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final async = ref.watch(openAppointmentsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            0,
            AppSpacing.screenPadding,
            AppSpacing.sm,
          ),
          child: Text(t.coPickApptTitle, style: AppTextStyles.section),
        ),
        Expanded(
          child: async.when(
            loading: () => const LoadingView(),
            error: (e, _) => ErrorView(
              message: errorText(context, e),
              retryLabel: t.retry,
              onRetry: () => ref.invalidate(openAppointmentsProvider),
            ),
            data: (list) => list.isEmpty
                ? EmptyView(
                    icon: Icons.event_available_outlined,
                    title: t.coNoOpenAppts,
                  )
                : ListView.separated(
                    itemCount: list.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final a = list[i];
                      return ListTile(
                        title: Text(a.customerName),
                        subtitle: Text(
                          [
                            a.number,
                            a.date,
                            a.startTime,
                            a.services.map((s) => s.name).join(', '),
                          ].where((e) => e.isNotEmpty).join(' · '),
                        ),
                        trailing: Text(Money.format(a.total)),
                        onTap: () => Navigator.of(context).pop(a),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}
