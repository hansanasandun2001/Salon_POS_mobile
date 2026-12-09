import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';

/// Date (left) and live time (right) pill at the bottom of the drawer,
/// like the web sidebar ("Mon, Nov 30" / "01:06 AM").
class DrawerClock extends StatefulWidget {
  const DrawerClock({super.key});

  @override
  State<DrawerClock> createState() => _DrawerClockState();
}

class _DrawerClockState extends State<DrawerClock> {
  late DateTime _now = DateTime.now();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final style = AppTextStyles.label.copyWith(color: Colors.white);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.field),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Long si/ta dates at big font sizes shrink instead of overflowing.
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(DateFormat.MMMEd(locale).format(_now), style: style),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.schedule_rounded,
                size: AppSizes.iconTiny,
                color: Colors.white,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(DateFormat.jm(locale).format(_now), style: style),
            ],
          ),
        ],
      ),
    );
  }
}
