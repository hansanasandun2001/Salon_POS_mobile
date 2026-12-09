import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Short motion used for loading -> content and similar fades.
const Duration kFastMotion = Duration(milliseconds: 200);

/// [kFastMotion], or zero when the phone asks for no animations
/// (Settings > Accessibility > Remove animations).
Duration motionDuration(BuildContext context, [Duration d = kFastMotion]) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false ? Duration.zero : d;

/// Gently pulses its [child] (skeleton placeholders). Still when the phone
/// asks for no animations. Flutter only, no package.
class SkeletonPulse extends StatefulWidget {
  const SkeletonPulse({super.key, required this.child});
  final Widget child;

  @override
  State<SkeletonPulse> createState() => _SkeletonPulseState();
}

class _SkeletonPulseState extends State<SkeletonPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (still) {
      _c
        ..stop()
        ..value = 1;
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    // TalkBack says "Loading" once instead of reading empty boxes.
    label: MaterialLocalizations.of(context).refreshIndicatorSemanticLabel,
    excludeSemantics: true,
    child: FadeTransition(
      opacity: Tween<double>(begin: 0.45, end: 1).animate(_c),
      child: widget.child,
    ),
  );
}

/// One grey placeholder block.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius = AppRadius.field,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: AppColors.disabledBg,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}

/// Placeholder shaped like a list row card: circle + title + subtitle.
class SkeletonRow extends StatelessWidget {
  const SkeletonRow({super.key});

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: AppSizes.listRowMinHeight),
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: AppColors.surface,
      border: Border.all(color: AppColors.border),
      borderRadius: BorderRadius.circular(AppRadius.card),
    ),
    child: const Row(
      children: [
        SkeletonBox(width: 40, height: 40, radius: AppRadius.pill),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              FractionallySizedBox(
                widthFactor: 0.6,
                child: SkeletonBox(height: 14),
              ),
              SizedBox(height: AppSpacing.sm),
              FractionallySizedBox(
                widthFactor: 0.4,
                child: SkeletonBox(height: 12),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Placeholder grid of cards (dashboard summary, POS catalog).
class SkeletonGrid extends StatelessWidget {
  const SkeletonGrid({
    super.key,
    this.count = 4,
    this.columns = 2,
    this.cardHeight = 112,
    this.padding = EdgeInsets.zero,
  });

  final int count;
  final int columns;
  final double cardHeight;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => SkeletonPulse(
    child: Padding(
      padding: padding,
      child: LayoutBuilder(
        builder: (_, c) {
          const gap = AppSpacing.listGap;
          final w = (c.maxWidth - gap * (columns - 1)) / columns;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (var i = 0; i < count; i++)
                SkeletonBox(
                  // Same rule as the real grid: a lonely last card is full width.
                  width: i == count - 1 && count.isOdd ? c.maxWidth : w,
                  height: cardHeight,
                  radius: AppRadius.hero,
                ),
            ],
          );
        },
      ),
    ),
  );
}
