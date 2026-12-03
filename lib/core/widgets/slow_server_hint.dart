import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// How long a call may run before we tell the user the server is slow.
const slowServerAfter = Duration(seconds: 8);

/// Shows [message] (e.g. "Server is slow, please wait…") only after [waiting]
/// has been true for [after]. Hidden again as soon as [waiting] is false.
/// The caller keeps its button disabled while waiting (no double submit).
class SlowServerHint extends StatefulWidget {
  const SlowServerHint({
    super.key,
    required this.waiting,
    required this.message,
    this.after = slowServerAfter,
  });

  final bool waiting;
  final String message;
  final Duration after;

  @override
  State<SlowServerHint> createState() => _SlowServerHintState();
}

class _SlowServerHintState extends State<SlowServerHint> {
  Timer? _timer;
  bool _slow = false;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(SlowServerHint old) {
    super.didUpdateWidget(old);
    if (old.waiting != widget.waiting) _sync();
  }

  void _sync() {
    _timer?.cancel();
    _slow = false;
    if (widget.waiting) {
      _timer = Timer(widget.after, () {
        if (mounted) setState(() => _slow = true);
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_slow || !widget.waiting) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Row(
        children: [
          Icon(Icons.hourglass_top_rounded, size: 18, color: AppColors.warning),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              widget.message,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.inkMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
