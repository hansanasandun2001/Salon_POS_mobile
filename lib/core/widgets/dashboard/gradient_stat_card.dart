import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';

/// Coloured summary card: icon + label, big value and an optional
/// "change vs previous period" pill with its subtitle.
///
/// Every line is one line high (long text shrinks to fit), and the change
/// lines keep their space while the change is still loading, so all cards in
/// a grid have the same height in every language.
class GradientStatCard extends StatelessWidget {
  const GradientStatCard({
    super.key,
    required this.gradient,
    required this.icon,
    required this.label,
    required this.value,
    this.changeText,
    this.changeUp = true,
    this.changeSubtitle,
    this.onTap,
  });

  final List<Color> gradient;
  final IconData icon;
  final String label;
  final String value;

  /// Signed change pill, e.g. "+18%" (green when [changeUp], else red).
  final String? changeText;
  final bool changeUp;

  /// Under the pill, e.g. "vs yesterday".
  final String? changeSubtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.hero);
    final hasChange = changeText != null;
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
                  children: [
                    Icon(icon, size: AppSizes.iconInRow, color: Colors.white),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _OneLine(
                        label,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                _OneLine(
                  value,
                  style: AppTextStyles.title.copyWith(
                    color: Colors.white,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                // Hidden while changes load, but the space stays.
                _FixedLine(
                  sample: const _ChangePill(text: '0%', up: true, sample: true),
                  child: hasChange
                      ? _ChangePill(text: changeText!, up: changeUp)
                      : null,
                ),
                const SizedBox(height: AppSpacing.xs),
                _OneLine(
                  hasChange ? changeSubtitle : null,
                  style: AppTextStyles.label.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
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

/// One line of text. Its height is always one line of [style]; text that is
/// too wide shrinks (never wraps or cuts). Null text keeps the empty line.
class _OneLine extends StatelessWidget {
  const _OneLine(this.text, {required this.style});
  final String? text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => _FixedLine(
    sample: Text('0', maxLines: 1, style: style),
    child: text == null ? null : Text(text!, maxLines: 1, style: style),
  );
}

/// Full width, exactly as tall as [sample]; [child] is scaled down to fit.
class _FixedLine extends StatelessWidget {
  const _FixedLine({required this.sample, this.child});
  final Widget sample;
  final Widget? child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      SizedBox(
        width: double.infinity,
        child: Visibility(
          visible: false,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: Align(alignment: Alignment.centerLeft, child: sample),
        ),
      ),
      if (child != null)
        Positioned.fill(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: child,
          ),
        ),
    ],
  );
}

/// "▲ +18%" pill (theme success / error colours, so it reads well on every
/// gradient and in dark mode).
class _ChangePill extends StatelessWidget {
  const _ChangePill({
    required this.text,
    required this.up,
    this.sample = false,
  });
  final String text;
  final bool up;

  /// Size-only copy (no arrow) used to reserve the line height.
  final bool sample;

  @override
  Widget build(BuildContext context) {
    final fg = up ? AppColors.success : AppColors.error;
    final bg = up ? AppColors.successBg : AppColors.errorBg;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            sample
                ? null
                : (up
                      ? Icons.arrow_upward_rounded
                      : Icons.arrow_downward_rounded),
            size: AppSizes.iconTiny,
            color: fg,
          ),
          const SizedBox(width: AppSpacing.xxs),
          Text(
            text,
            maxLines: 1,
            style: AppTextStyles.label.copyWith(
              color: fg,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
