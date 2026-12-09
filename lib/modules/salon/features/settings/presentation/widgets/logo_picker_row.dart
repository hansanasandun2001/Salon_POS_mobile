import 'package:flutter/material.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/media_url.dart';
import 'package:pos/l10n/app_localizations.dart';

/// Salon logo preview + Upload / Remove (WEB_REFERENCE §3.8.1).
class LogoPickerRow extends StatelessWidget {
  const LogoPickerRow({
    super.key,
    required this.logoUrl,
    required this.busy,
    required this.onUpload,
    required this.onRemove,
  });

  final String logoUrl;
  final bool busy;
  final VoidCallback onUpload;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final url = resolveMediaUrl(logoUrl);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: AppColors.petal,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: url.isEmpty
              ? Icon(Icons.storefront_outlined, color: AppColors.onPetal)
              : Image.network(
                  url,
                  fit: BoxFit.cover,
                  // The server lost the file (404): show a clear icon.
                  errorBuilder: (_, _, _) => Icon(
                    Icons.broken_image_outlined,
                    color: AppColors.inkMuted,
                  ),
                ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t.gsLogo, style: AppTextStyles.body),
              Text(
                t.logoHint,
                style: AppTextStyles.label.copyWith(color: AppColors.inkMuted),
              ),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  OutlinedButton.icon(
                    onPressed: busy ? null : onUpload,
                    icon: const Icon(Icons.upload_rounded, size: 18),
                    label: Text(t.logoUpload),
                  ),
                  if (logoUrl.isNotEmpty)
                    TextButton(
                      onPressed: busy ? null : onRemove,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.error,
                      ),
                      child: Text(t.logoRemove),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
