import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// 6 boxes for a one-time code. One real (invisible) text field sits on top,
/// so typing, the keyboard's SMS / e-mail suggestion and long-press "Paste"
/// of the whole code all work. Spaces / dashes in a pasted code are dropped.
class OtpCodeField extends StatefulWidget {
  const OtpCodeField({
    super.key,
    required this.controller,
    this.length = 6,
    this.enabled = true,
    this.errorText,
    this.onChanged,
    this.onCompleted,
    this.semanticLabel,
  });

  final TextEditingController controller;
  final int length;
  final bool enabled;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;
  final String? semanticLabel;

  @override
  State<OtpCodeField> createState() => _OtpCodeFieldState();
}

class _OtpCodeFieldState extends State<OtpCodeField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_redraw);
    widget.controller.addListener(_redraw);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_redraw);
    _focus.dispose();
    super.dispose();
  }

  void _redraw() {
    if (mounted) setState(() {});
  }

  Widget _box(int i, String code) {
    final filled = i < code.length;
    final active =
        _focus.hasFocus && i == code.length.clamp(0, widget.length - 1);
    final color = widget.errorText != null
        ? AppColors.error
        : active
        ? AppColors.rose
        : AppColors.border;
    return Expanded(
      child: Container(
        height: AppSizes.fieldHeight,
        margin: EdgeInsets.only(
          right: i == widget.length - 1 ? 0 : AppSpacing.sm,
        ),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: widget.enabled ? AppColors.surface : AppColors.disabledBg,
          borderRadius: BorderRadius.circular(AppRadius.field),
          border: Border.all(color: color, width: active ? 2 : 1),
        ),
        child: Text(filled ? code[i] : '', style: AppTextStyles.section),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final code = widget.controller.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: widget.semanticLabel,
          textField: true,
          child: Stack(
            children: [
              ExcludeSemantics(
                child: Row(
                  children: [
                    for (var i = 0; i < widget.length; i++) _box(i, code),
                  ],
                ),
              ),
              Positioned.fill(
                child: Opacity(
                  opacity: 0.02,
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _focus,
                    enabled: widget.enabled,
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    showCursor: false,
                    enableInteractiveSelection: true,
                    style: const TextStyle(fontSize: 1),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(widget.length),
                    ],
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      counterText: '',
                    ),
                    onChanged: (v) {
                      widget.onChanged?.call(v);
                      if (v.length == widget.length) {
                        widget.onCompleted?.call(v);
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        if (widget.errorText != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            widget.errorText!,
            style: AppTextStyles.label.copyWith(color: AppColors.error),
          ),
        ],
      ],
    );
  }
}
