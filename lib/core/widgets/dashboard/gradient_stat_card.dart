import 'package:flutter/material.dart';

import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';

/// Coloured summary card: icon, big value, label, optional % ring.
/// [ringPercent] (0-100) must only be set when the backend sends a real %.
class GradientStatCard extends StatelessWidget {
  const GradientStatCard({
    super.key,
    required this.gradient,
    required this.icon,
    required this.label,
    required this.value,
    this.ringPercent,
    this.caption,
    this.onTap,
  });

  final List<Color> gradient;
  final IconData icon;
  final String label;
  final String value;
  final int? ringPercent;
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
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(icon, size: AppSizes.icon, color: Colors.white),
                    if (ringPercent != null) _Ring(percent: ringPercent!),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: AppTextStyles.title.copyWith(color: Colors.white),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  label,
                  style: AppTextStyles.bodySmall.copyWith(color: Colors.white),
                ),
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

class _Ring extends StatelessWidget {
  const _Ring({required this.percent});
  final int percent;

  @override
  Widget build(BuildContext context) {
    final p = percent.clamp(0, 100);
    return SizedBox(
      width: 44,
      height: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 44,
            height: 44,
            child: CircularProgressIndicator(
              value: p / 100,
              strokeWidth: 4,
              backgroundColor: Colors.white.withValues(alpha: 0.3),
              valueColor: const AlwaysStoppedAnimation(Colors.white),
            ),
          ),
          Text('$p%', style: AppTextStyles.label.copyWith(color: Colors.white)),
        ],
      ),
    );
  }
}
