import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Text field from docs/DESIGN.md §2: label inside, error text below.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.errorText,
    this.keyboardType,
    this.obscureText = false,
    this.enabled = true,
    this.onChanged,
    this.suffixIcon,
    this.inputFormatters,
    this.textInputAction,
    this.maxLines = 1,
    this.autofillHints,
    this.hintText,
    this.maxLength,
    this.onSubmitted,
    this.focusNode,
  });

  final Iterable<String>? autofillHints;
  final String? hintText;
  final int? maxLength;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;

  final String label;
  final TextEditingController? controller;
  final String? errorText;
  final TextInputType? keyboardType;
  final bool obscureText;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final Widget? suffixIcon;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final int maxLines;

  /// Default limits when no [maxLength] is given.
  static const maxSingleLineLength = 200;
  static const maxMultiLineLength = 1000;

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadius.field),
    borderSide: BorderSide(color: color),
  );

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboardType,
      obscureText: obscureText,
      enabled: enabled,
      onChanged: onChanged,
      // Every field has a length limit (server limits are 255 / notes 1000);
      // a caller's maxLength (with counter) wins.
      inputFormatters: [
        ...?inputFormatters,
        if (maxLength == null)
          LengthLimitingTextInputFormatter(
            maxLines > 1 ? maxMultiLineLength : maxSingleLineLength,
          ),
      ],
      textInputAction: textInputAction,
      maxLines: maxLines,
      maxLength: maxLength,
      autofillHints: autofillHints,
      onSubmitted: onSubmitted,
      style: AppTextStyles.body,
      cursorColor: AppColors.rose,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        hintStyle: AppTextStyles.bodySmall.copyWith(color: AppColors.inkMuted),
        labelStyle: AppTextStyles.bodySmall.copyWith(color: AppColors.inkMuted),
        floatingLabelStyle: AppTextStyles.label.copyWith(
          color: AppColors.inkMuted,
        ),
        errorText: errorText,
        errorStyle: AppTextStyles.label.copyWith(color: AppColors.error),
        errorMaxLines: 2,
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: enabled ? AppColors.surface : AppColors.disabledBg,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        constraints: const BoxConstraints(minHeight: AppSizes.fieldHeight),
        enabledBorder: _border(AppColors.border),
        disabledBorder: _border(AppColors.border),
        focusedBorder: _border(AppColors.rose),
        errorBorder: _border(AppColors.error),
        focusedErrorBorder: _border(AppColors.error),
      ),
    );
  }
}
