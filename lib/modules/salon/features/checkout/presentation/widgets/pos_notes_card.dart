import 'package:flutter/material.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/widgets/app_text_field.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/checkout/presentation/widgets/pos_section_card.dart';

/// Appends a quick note with "; " unless it is already there (web
/// checkout-notes-card). Pure, so it is unit tested.
String appendCheckoutNote(String current, String preset) {
  final t = current.trim();
  if (t.toLowerCase().contains(preset.toLowerCase())) return t;
  final next = t.isEmpty ? preset : '$t; $preset';
  return next.length > 1000 ? t : next;
}

/// "Treatment / Allergy Notes" (optional, max 1000) with 4 quick chips.
/// Sent as `notes` on checkout; also shown in the customer's history.
class PosNotesCard extends StatelessWidget {
  const PosNotesCard({
    super.key,
    required this.controller,
    required this.enabled,
    required this.onChanged,
  });

  final TextEditingController controller;
  final bool enabled;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final presets = [
      t.notesPresetAllergy,
      t.notesPresetSensitive,
      t.notesPresetAmmoniaFree,
      t.notesPresetPatchTest,
    ];
    return PosSectionCard(
      title: t.notesTitle,
      icon: Icons.warning_amber_rounded,
      trailing: Text(
        t.commonOptional,
        style: AppTextStyles.label.copyWith(color: AppColors.inkMuted),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: t.notesTitle,
            controller: controller,
            hintText: t.notesHint,
            maxLines: 2,
            maxLength: 1000,
            enabled: enabled,
            onChanged: (_) => onChanged(),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              for (final p in presets)
                ActionChip(
                  label: Text(p),
                  onPressed: enabled
                      ? () {
                          final v = appendCheckoutNote(controller.text, p);
                          controller.value = TextEditingValue(
                            text: v,
                            selection: TextSelection.collapsed(
                              offset: v.length,
                            ),
                          );
                          onChanged();
                        }
                      : null,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
