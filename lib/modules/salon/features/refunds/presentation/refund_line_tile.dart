import 'package:flutter/material.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/refunds/domain/refund_models.dart';

/// One bill line with − quantity + (0 .. what is left of it).
class RefundLineTile extends StatelessWidget {
  const RefundLineTile({super.key, required this.line, required this.onQty});

  final RefundLine line;
  final ValueChanged<int> onQty;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                line.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body,
              ),
              Text(
                '${Money.format(line.unitPrice)} × ${line.refundable}',
                style: AppTextStyles.label.copyWith(color: AppColors.inkMuted),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: t.coQtyLess,
          onPressed: line.quantity > 0 ? () => onQty(line.quantity - 1) : null,
          icon: const Icon(Icons.remove_circle_outline),
        ),
        Text('${line.quantity}', style: AppTextStyles.body),
        IconButton(
          tooltip: t.coQtyMore,
          onPressed: line.quantity < line.refundable
              ? () => onQty(line.quantity + 1)
              : null,
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
  }
}
