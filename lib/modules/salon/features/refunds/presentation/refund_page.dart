import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/widgets/app_text_field.dart';
import 'package:pos/core/widgets/info_banner.dart';
import 'package:pos/core/widgets/lists/app_form_page.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/core/widgets/lists/confirm_dialog.dart';
import 'package:pos/core/widgets/offline/online_only.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/checkout/domain/checkout_models.dart';
import 'package:pos/modules/salon/features/checkout/presentation/widgets/pos_payments_card.dart';
import 'package:pos/modules/salon/features/refunds/data/api_refund_repository.dart';
import 'package:pos/modules/salon/features/refunds/domain/refund_models.dart';
import 'package:pos/modules/salon/features/refunds/presentation/refund_line_tile.dart';
import 'package:pos/modules/salon/features/refunds/presentation/refund_providers.dart';
import 'package:pos/modules/salon/features/refunds/presentation/refund_receipt_page.dart';

String refundReasonLabel(AppLocalizations t, RefundReason r) => switch (r) {
  RefundReason.wrongItem => t.refundReasonWrong,
  RefundReason.unhappy => t.refundReasonUnhappy,
  RefundReason.notDone => t.refundReasonNotDone,
  RefundReason.other => t.refundReasonOther,
};

String refundBlockText(AppLocalizations t, RefundBlock b) => switch (b) {
  RefundBlock.tooOld => t.refundTooOld,
  RefundBlock.nothingSelected => t.refundNothing,
  RefundBlock.tooMuch => t.refundTooMuch,
  RefundBlock.reasonMissing => t.refundReasonMissing,
};

/// Full or partial refund of a bill: items + quantities, reason, pay-back
/// method (default cash). Online only. Rules: [RefundRules].
class RefundPage extends ConsumerStatefulWidget {
  const RefundPage({super.key, required this.invoice, this.now});

  final Invoice invoice;

  /// For tests.
  final DateTime? now;

  @override
  ConsumerState<RefundPage> createState() => _RefundPageState();
}

class _RefundPageState extends ConsumerState<RefundPage> {
  late List<RefundLine> _lines = [
    for (final i in widget.invoice.items)
      RefundLine(name: i.name, unitPrice: i.unitPrice, sold: i.quantity),
  ];
  RefundReason _reason = RefundReason.wrongItem;
  final _text = TextEditingController();
  String _method = 'cash';
  bool _saving = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  RefundRequest get _request => RefundRequest(
    invoiceId: widget.invoice.id,
    lines: _lines,
    reason: _reason,
    reasonText: _text.text,
    method: _method,
  );

  DateTime get _billDate =>
      DateTime.tryParse(widget.invoice.createdAt)?.toLocal() ?? DateTime.now();

  Future<void> _save(List<Refund> before) async {
    final t = AppLocalizations.of(context);
    if (!requireOnline(context, ref)) return;
    final r = _request;
    final block = RefundRules.check(
      billDate: _billDate,
      now: widget.now ?? DateTime.now(),
      paid: widget.invoice.paid,
      before: before,
      request: r,
    );
    if (block != null) {
      AppSnack.info(context, refundBlockText(t, block));
      return;
    }
    final ok = await confirmDialog(
      context,
      title: t.refundButton,
      message: t.refundConfirm(Money.format(r.amount)),
      confirmLabel: t.refundButton,
    );
    if (!ok || !mounted) return;
    setState(() => _saving = true);
    try {
      final reason = r.reasonFor(refundReasonLabel(t, _reason));
      final saved = await ref
          .read(refundRepositoryProvider)
          .refund(r, reason: reason);
      ref.invalidate(refundHistoryProvider(widget.invoice.id));
      if (!mounted) return;
      AppSnack.success(context, t.refundDone);
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => RefundReceiptPage(
            invoice: widget.invoice,
            refund: saved,
            lines: [
              for (final l in r.lines)
                if (l.quantity > 0) l,
            ],
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppSnack.error(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final before =
        ref.watch(refundHistoryProvider(widget.invoice.id)).value ?? const [];
    final left = RefundRules.left(widget.invoice.paid, before);
    final tooOld = !RefundRules.withinWindow(
      _billDate,
      widget.now ?? DateTime.now(),
    );
    return AppFormPage(
      title: t.refundTitle(widget.invoice.number),
      saving: _saving,
      saveLabel: '${t.refundButton} ${Money.format(_request.amount)}',
      onSave: () => _save(before),
      children: [
        if (tooOld)
          InfoBanner(message: t.refundTooOld, kind: BannerKind.warning),
        Text(t.refundLeft(Money.format(left)), style: AppTextStyles.body),
        Text(t.refundItems, style: AppTextStyles.section),
        for (var i = 0; i < _lines.length; i++)
          RefundLineTile(
            line: _lines[i],
            onQty: (q) => setState(
              () => _lines = [..._lines]..[i] = _lines[i].withQuantity(q),
            ),
          ),
        Text(t.refundReason, style: AppTextStyles.section),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            for (final r in RefundReason.values)
              ChoiceChip(
                label: Text(refundReasonLabel(t, r)),
                selected: _reason == r,
                onSelected: (_) => setState(() => _reason = r),
              ),
          ],
        ),
        AppTextField(label: t.refundReasonHint, controller: _text, maxLines: 2),
        DropdownButtonFormField<String>(
          initialValue: _method,
          isExpanded: true,
          decoration: InputDecoration(labelText: t.refundMethod),
          items: [
            for (final m in offlineMethods)
              DropdownMenuItem(value: m, child: Text(posMethodLabel(t, m))),
          ],
          onChanged: (m) => setState(() => _method = m ?? 'cash'),
        ),
      ],
    );
  }
}
