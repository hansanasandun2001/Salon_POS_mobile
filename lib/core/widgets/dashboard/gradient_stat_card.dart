import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';

/// Coloured summary card: icon, big value, label, optional % ring and an
/// optional "change vs previous period" pill.
/// [ringPercent] (0-100) must only be set from an exact number.
class GradientStatCard extends StatelessWidget {
  const GradientStatCard({
    super.key,
    required this.gradient,
    required this.icon,
    required this.label,
    required this.value,
    this.ringPercent,
    this.ringHint,
    this.ringIcon,
    this.totalCountText,
    this.caption,
    this.changeText,
    this.changeUp = true,
    this.changeSubtitle,
    this.onTap,
  });

  /// Shown in the middle of the ring instead of "N%".
  final IconData? ringIcon;

  /// Signed change pill, e.g. "+18%" (green when [changeUp], else red).
  final String? changeText;
  final bool changeUp;

  /// Under the pill, e.g. "vs yesterday".
  final String? changeSubtitle;

  final List<Color> gradient;
  final IconData icon;
  final String label;
  final String value;
  final int? ringPercent;

  /// Explains what the ring means (long-press / screen reader).
  final String? ringHint;

  /// Pill under the value, e.g. "Total Count : 7" (text from the caller).
  final String? totalCountText;
  final String? caption;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.hero);
    return Material(
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradient,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, size: AppSizes.iconInRow, color: Colors.white),
                    const SizedBox(width: AppSpacing.sm),
                    // One line, shrunk to fit: a long single word
                    // ("Appointments" next to the ring) must never break
                    // in the middle ("Appointme / nts").
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          label,
                          maxLines: 1,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    if (ringPercent != null) ...[
                      const SizedBox(width: AppSpacing.xs),
                      Tooltip(
                        message: ringHint ?? '',
                        triggerMode: TooltipTriggerMode.longPress,
                        child: _Ring(percent: ringPercent!, icon: ringIcon),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: AppTextStyles.title.copyWith(color: Colors.white),
                  ),
                ),
                if (changeText != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  _ChangeRow(
                    text: changeText!,
                    up: changeUp,
                    subtitle: changeSubtitle,
                  ),
                ],
                if (totalCountText != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        totalCountText!,
                        maxLines: 1,
                        style: AppTextStyles.label.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
                if (caption != null)
                  Text(
                    caption!,
                    style: AppTextStyles.label.copyWith(
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "▲ +18%" pill (theme success / error colours, so it reads well on every
/// gradient and in dark mode) + a small subtitle that may wrap.
class _ChangeRow extends StatelessWidget {
  const _ChangeRow({required this.text, required this.up, this.subtitle});
  final String text;
  final bool up;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final fg = up ? AppColors.success : AppColors.error;
    final bg = up ? AppColors.successBg : AppColors.errorBg;
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: 2,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                up ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                size: 14,
                color: fg,
              ),
              const SizedBox(width: 2),
              Text(
                text,
                maxLines: 1,
                style: AppTextStyles.label.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        if (subtitle != null)
          Text(
            subtitle!,
            style: AppTextStyles.label.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
      ],
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.percent, this.icon});
  final int percent;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = percent.clamp(0, 100);
    return SizedBox(
      width: 40,
      height: 40,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(
              value: p / 100,
              strokeWidth: 4,
              backgroundColor: Colors.white.withValues(alpha: 0.3),
              valueColor: const AlwaysStoppedAnimation(Colors.white),
            ),
          ),
          if (icon != null)
            Icon(icon, size: 18, color: Colors.white)
          else
            Text(
              '$p%',
              style: AppTextStyles.label.copyWith(color: Colors.white),
            ),
        ],
      ),
    );
  }
}
