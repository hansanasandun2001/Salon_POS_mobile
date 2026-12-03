import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/widgets/fitted_dropdown.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/appointments/presentation/appointments_providers.dart';
import 'package:pos/modules/salon/shared/catalog_providers.dart';

/// Web filter row: "Search by" field + staff. The staff list needs
/// `manageStaff` on the server; without it the dropdown is simply hidden.
class AppointmentExtraFilters extends ConsumerWidget {
  const AppointmentExtraFilters({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final f = ref.watch(appointmentFiltersProvider);
    final n = ref.read(appointmentFiltersProvider.notifier);
    final staff = ref.watch(activeStaffProvider).value;
    final fieldLabels = {
      ApptSearchField.all: t.searchFieldAll,
      ApptSearchField.number: t.searchFieldOrderId,
      ApptSearchField.client: t.searchFieldClient,
      ApptSearchField.phone: t.commonPhone,
      ApptSearchField.service: t.searchFieldService,
      ApptSearchField.specialist: t.searchFieldSpecialist,
    };
    final field = DropdownButtonFormField<ApptSearchField>(
      initialValue: f.field,
      isExpanded: true,
      selectedItemBuilder: fittedSelected(fieldLabels.values.toList()),
      decoration: InputDecoration(labelText: t.searchBy, isDense: true),
      items: [
        for (final e in fieldLabels.entries)
          DropdownMenuItem(
            value: e.key,
            child: Text(e.value, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (v) => n.setField(v ?? ApptSearchField.all),
    );
    if (staff == null || staff.isEmpty) return field;
    return Row(
      children: [
        Expanded(child: field),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: DropdownButtonFormField<String?>(
            initialValue: staff.any((s) => s.id == f.staffId)
                ? f.staffId
                : null,
            isExpanded: true,
            selectedItemBuilder: fittedSelected([
              t.commonAll,
              for (final s in staff) s.name,
            ]),
            decoration: InputDecoration(labelText: t.apptStaff, isDense: true),
            items: [
              DropdownMenuItem(value: null, child: Text(t.commonAll)),
              for (final s in staff)
                DropdownMenuItem(
                  value: s.id,
                  child: Text(s.name, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: n.setStaff,
          ),
        ),
      ],
    );
  }
}
