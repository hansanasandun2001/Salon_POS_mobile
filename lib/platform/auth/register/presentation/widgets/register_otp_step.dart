import 'package:flutter/material.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/app_button.dart';
import 'package:pos/core/widgets/app_card.dart';
import 'package:pos/core/widgets/otp_code_field.dart';
import 'package:pos/l10n/app_localizations.dart';

/// Step 2 "OTP Verification" (web step2-otp-verification.tsx).
class RegisterOtpStep extends StatefulWidget {
  const RegisterOtpStep({
    super.key,
    required this.code,
    required this.maskedEmail,
    required this.maskedPhone,
    required this.wait,
    required this.busy,
    required this.onVerify,
    required this.onResend,
    required this.onEdit,
  });

  final TextEditingController code;
  final String maskedEmail;
  final String maskedPhone;

  /// Seconds left before "Resend Code" works.
  final int wait;
  final bool busy;
  final VoidCallback onVerify;
  final VoidCallback onResend;
  final VoidCallback onEdit;

  @override
  State<RegisterOtpStep> createState() => _RegisterOtpStepState();
}

class _RegisterOtpStepState extends State<RegisterOtpStep> {
  bool _showErrors = false;

  void _verify() {
    setState(() => _showErrors = true);
    if (widget.code.text.length != 6) return;
    widget.onVerify();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final muted = AppTextStyles.bodySmall.copyWith(color: AppColors.inkMuted);
    Widget line(IconData i, String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Icon(i, size: AppSizes.iconInRow, color: AppColors.rose),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text.rich(
              TextSpan(
                text: '$label: ',
                children: [
                  TextSpan(
                    text: value,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              style: AppTextStyles.bodySmall,
            ),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t.registerOtpTitle, style: AppTextStyles.title),
        const SizedBox(height: AppSpacing.xs),
        Text(t.registerOtpSubtitle, style: muted),
        const SizedBox(height: AppSpacing.lg),
        AppCard(
          child: Column(
            children: [
              line(
                Icons.mail_outline_rounded,
                t.commonEmail,
                widget.maskedEmail.isEmpty
                    ? t.registerYourEmail
                    : widget.maskedEmail,
              ),
              line(
                Icons.phone_outlined,
                t.commonPhone,
                widget.maskedPhone.isEmpty
                    ? t.registerYourPhone
                    : widget.maskedPhone,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          t.registerOtpLabel,
          style: AppTextStyles.label,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.sm),
        OtpCodeField(
          controller: widget.code,
          enabled: !widget.busy,
          semanticLabel: t.registerOtpLabel,
          onChanged: (_) => setState(() {}),
          onCompleted: (_) => _verify(),
          errorText: _showErrors && widget.code.text.length != 6
              ? t.resetCodeInvalid
              : null,
        ),
        const SizedBox(height: AppSpacing.lg),
        AppButton(
          label: widget.busy ? t.registerVerifying : t.registerVerify,
          isLoading: widget.busy,
          onPressed: widget.busy ? null : _verify,
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            TextButton.icon(
              onPressed: widget.busy ? null : widget.onEdit,
              icon: const Icon(Icons.arrow_back_rounded),
              label: Text(t.registerEditDetails),
            ),
            TextButton(
              onPressed: widget.busy || widget.wait > 0
                  ? null
                  : widget.onResend,
              child: Text(
                widget.wait > 0
                    ? t.resetResendIn('${widget.wait}')
                    : t.registerResend,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
