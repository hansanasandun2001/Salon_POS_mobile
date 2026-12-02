import 'package:flutter/material.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/l10n/app_localizations.dart';

/// "1 Owner Details · 2 OTP Verification · 3 Salon Details · 4 Complete".
class RegisterStepIndicator extends StatelessWidget {
  const RegisterStepIndicator({super.key, required this.step});

  /// 0-based current step.
  final int step;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final labels = [
      t.registerStepOwner,
      t.registerStepOtp,
      t.registerStepSalon,
      t.registerStepDone,
    ];
    return Semantics(
      label: t.registerStepOf('${step + 1}', labels[step]),
      child: ExcludeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < labels.length; i++)
              Expanded(
                child: _Dot(index: i, step: step, label: labels[i]),
              ),
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.index, required this.step, required this.label});
  final int index;
  final int step;
  final String label;

  @override
  Widget build(BuildContext context) {
    final done = index < step;
    final active = index == step;
    final bg = done || active ? AppColors.rose : AppColors.surface;
    final fg = done || active ? AppColors.onBrand : AppColors.inkMuted;
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            shape: BoxShape.circle,
            border: Border.all(
              color: done || active ? AppColors.rose : AppColors.border,
            ),
          ),
          child: done
              ? Icon(Icons.check_rounded, size: 18, color: fg)
              : Text(
                  '${index + 1}',
                  style: AppTextStyles.label.copyWith(color: fg),
                ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.label.copyWith(
            color: active ? AppColors.ink : AppColors.inkMuted,
            fontWeight: active ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
