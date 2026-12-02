import 'package:flutter/material.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/widgets/app_phone_field.dart';
import 'package:pos/core/widgets/app_text_field.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/checkout/presentation/widgets/pos_section_card.dart';

/// "Customer Details": free-text name and phone (the phone is used for the
/// WhatsApp receipt). Locked when an appointment brings its own customer.
class PosCustomerCard extends StatelessWidget {
  const PosCustomerCard({
    super.key,
    required this.name,
    required this.phone,
    required this.enabled,
    this.onPhoneChanged,
  });

  final ValueChanged<String>? onPhoneChanged;

  final TextEditingController name;
  final TextEditingController phone;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return PosSectionCard(
      title: t.coCustomerDetails,
      icon: Icons.person_outline_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: t.coClientName,
            controller: name,
            enabled: enabled,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppSpacing.md),
          // Optional, but a typed number must be a valid Sri Lankan one
          // (WhatsApp receipt goes to +94 + the number without the 0).
          AppPhoneField(
            label: '${t.coWhatsAppPhone} (${t.commonOptional})',
            controller: phone,
            required: false,
            showErrors: true,
            enabled: enabled,
            onChanged: onPhoneChanged,
          ),
        ],
      ),
    );
  }
}
