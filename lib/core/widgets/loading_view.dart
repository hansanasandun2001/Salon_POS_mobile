import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import 'skeleton.dart';

/// Loading skeleton for lists: [itemCount] placeholders shaped like list row
/// cards (circle + two lines) that gently pulse.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.itemCount = 5});

  final int itemCount;

  @override
  Widget build(BuildContext context) => SkeletonPulse(
    child: ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      itemCount: itemCount,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.listGap),
      itemBuilder: (_, _) => const SkeletonRow(),
    ),
  );
}
