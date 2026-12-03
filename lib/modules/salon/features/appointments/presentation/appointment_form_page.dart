import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:pos/core/theme/app_colors.dart';
import 'package:pos/core/theme/app_spacing.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/core/utils/money.dart';
import 'package:pos/core/utils/phone.dart';
import 'package:pos/core/widgets/app_phone_field.dart';
import 'package:pos/core/widgets/app_text_field.dart';
import 'package:pos/core/widgets/lists/app_form_page.dart';
import 'package:pos/core/widgets/lists/app_snack.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/appointments/domain/appointment.dart';
import 'package:pos/modules/salon/features/appointments/domain/booking_conflict.dart';
import 'package:pos/modules/salon/features/appointments/presentation/appointment_status_ui.dart';
import 'package:pos/modules/salon/features/appointments/presentation/appointments_providers.dart';
import 'package:pos/modules/salon/shared/catalog_providers.dart';

/// Book (appointment == null) or edit an appointment. Client name and phone
/// can only be set when booking (same as the web).
class AppointmentFormPage extends ConsumerStatefulWidget {
  const AppointmentFormPage({super.key, this.appointment});

  final Appointment? appointment;

  @override
  ConsumerState<AppointmentFormPage> createState() =>
      _AppointmentFormPageState();
}

class _AppointmentFormPageState extends ConsumerState<AppointmentFormPage> {
  late final _name = TextEditingController(
    text: widget.appointment?.customerName,
  );
  late final _phone = TextEditingController(
    text: widget.appointment?.customerPhone,
  );
  late final _notes = TextEditingController(text: widget.appointment?.notes);
  late List<AppointmentService> _services = [...?widget.appointment?.services];
  late String? _staffId = widget.appointment?.staffId;
  late DateTime _date =
      DateTime.tryParse(widget.appointment?.date ?? '') ?? DateTime.now();

  /// New bookings start at 10:00 AM (the web default was 12:00 AM).
  late TimeOfDay _time =
      _parseTime(widget.appointment?.startTime) ??
      const TimeOfDay(hour: 10, minute: 0);
  bool _showErrors = false;
  bool _saving = false;

  bool get _editing => widget.appointment != null;

  static TimeOfDay? _parseTime(String? s) {
    final p = (s ?? '').split(':');
    if (p.length < 2) return null;
    final h = int.tryParse(p[0]);
    final m = int.tryParse(p[1]);
    return (h == null || m == null) ? null : TimeOfDay(hour: h, minute: m);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _notes.dispose();
    super.dispose();
  }

  num get _total =>
      _services.fold<num>(0, (a, s) => a + s.unitPrice * s.quantity);
  int get _minutes =>
      _services.fold(0, (a, s) => a + s.durationMinutes * s.quantity);

  bool get _valid =>
      _services.isNotEmpty &&
      (_editing ||
          (_name.text.trim().isNotEmpty && AppPhoneField.isOk(_phone.text)));

  String _hms(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}:00';

  Future<void> _pickServices() async {
    final all = ref.read(activeServicesProvider).value ?? const [];
    final chosen = {for (final s in _services) s.serviceId};
    final result = await showModalBottomSheet<Set<String>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => _ServicePicker(services: all, selected: chosen),
    );
    if (result == null) return;
    setState(() {
      final kept = {for (final s in _services) s.serviceId: s};
      _services = [
        for (final s in all)
          if (result.contains(s.id))
            kept[s.id] ??
                AppointmentService(
                  serviceId: s.id,
                  name: s.name,
                  unitPrice: s.price,
                  durationMinutes: s.durationMinutes,
                ),
        // Services of an old booking that are no longer in the active list.
        for (final s in kept.values)
          if (!all.any((a) => a.id == s.serviceId) &&
              result.contains(s.serviceId))
            s,
      ];
    });
  }

  /// Same staff, same day, overlapping time (web rule). Only checked when a
  /// staff member is chosen. If the day's list cannot be loaded the booking
  /// is still sent (the server decides).
  Future<Appointment?> _conflict() async {
    final staffId = _staffId;
    if (staffId == null) return null;
    final date = DateFormat('yyyy-MM-dd').format(_date);
    try {
      final page = await ref
          .read(appointmentsRepositoryProvider)
          .list(page: 1, pageSize: 100, date: date, staffId: staffId);
      return findBookingConflict(
        sameDay: page.items.where((a) => a.staffId == staffId).toList(),
        date: date,
        startTime: _hms(_time),
        durationMinutes: _minutes,
        excludeId: widget.appointment?.id,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _save() async {
    setState(() => _showErrors = true);
    if (!_valid) return;
    setState(() => _saving = true);
    final clash = await _conflict();
    if (!mounted) return;
    if (clash != null) {
      setState(() => _saving = false);
      AppSnack.info(
        context,
        AppLocalizations.of(context).apptConflict(
          clash.staffName.isEmpty ? '-' : clash.staffName,
          formatApiTime(clash.startTime),
          clash.number,
        ),
      );
      return;
    }
    final input = AppointmentInput(
      customerName: _name.text.trim(),
      customerPhone: Phone.formatCleanPhone(_phone.text),
      services: _services,
      date: DateFormat('yyyy-MM-dd').format(_date),
      startTime: _hms(_time),
      staffId: _staffId,
      notes: _notes.text.trim(),
    );
    final repo = ref.read(appointmentsRepositoryProvider);
    try {
      final a = widget.appointment;
      if (a == null) {
        await repo.create(input);
      } else {
        await repo.update(a.id, input);
      }
      if (!mounted) return;
      AppSnack.success(context, AppLocalizations.of(context).commonSaved);
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppSnack.error(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final servicesAsync = ref.watch(activeServicesProvider);
    final staffAsync = ref.watch(activeStaffProvider);
    final staff = staffAsync.value ?? const [];
    return AppFormPage(
      title: _editing ? t.apptEdit : t.apptAdd,
      saving: _saving,
      onSave: _save,
      children: [
        AppTextField(
          label: t.commonName,
          controller: _name,
          enabled: !_saving && !_editing,
          errorText: _showErrors && !_editing && _name.text.trim().isEmpty
              ? t.commonRequired
              : null,
          onChanged: (_) => setState(() {}),
        ),
        AppPhoneField(
          label: t.commonPhone,
          controller: _phone,
          enabled: !_saving && !_editing,
          showErrors: _showErrors && !_editing,
          onChanged: (_) => setState(() {}),
        ),
        // Services
        OutlinedButton.icon(
          onPressed: _saving || servicesAsync.isLoading ? null : _pickServices,
          icon: const Icon(Icons.content_cut_rounded),
          label: Text(t.apptSelectServices),
        ),
        if (servicesAsync.hasError)
          Text(
            t.apptListLoadFailed,
            style: AppTextStyles.label.copyWith(color: AppColors.error),
          ),
        if (_showErrors && _services.isEmpty)
          Text(
            t.apptNeedService,
            style: AppTextStyles.label.copyWith(color: AppColors.error),
          ),
        for (final s in _services)
          Row(
            children: [
              Expanded(child: Text(s.name, style: AppTextStyles.body)),
              Text(Money.format(s.unitPrice)),
            ],
          ),
        if (_services.isNotEmpty)
          Text(
            '${t.apptDuration}: ${t.serviceMinutes('$_minutes')} · ${t.apptTotal}: ${Money.format(_total)}',
            style: AppTextStyles.section,
          ),
        DropdownButtonFormField<String?>(
          isExpanded: true,
          initialValue: staff.any((s) => s.id == _staffId) ? _staffId : null,
          decoration: InputDecoration(labelText: t.apptStaff),
          items: [
            DropdownMenuItem(value: null, child: Text(t.apptAnyStaff)),
            for (final s in staff)
              DropdownMenuItem(value: s.id, child: Text(s.name)),
          ],
          onChanged: _saving ? null : (v) => setState(() => _staffId = v),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(t.commonDate),
          subtitle: Text(DateFormat('yyyy-MM-dd').format(_date)),
          trailing: const Icon(Icons.calendar_today_outlined),
          onTap: _saving
              ? null
              : () async {
                  final now = DateTime.now();
                  final d = await showDatePicker(
                    context: context,
                    initialDate: _date,
                    firstDate: DateTime(now.year - 1),
                    lastDate: DateTime(now.year + 2),
                  );
                  if (d != null) setState(() => _date = d);
                },
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(t.commonTime),
          subtitle: Text(formatApiTime(_hms(_time))),
          trailing: const Icon(Icons.schedule_rounded),
          onTap: _saving
              ? null
              : () async {
                  final p = await showTimePicker(
                    context: context,
                    initialTime: _time,
                  );
                  if (p != null) setState(() => _time = p);
                },
        ),
        AppTextField(
          label: '${t.commonNotes} (${t.commonOptional})',
          controller: _notes,
          enabled: !_saving,
          maxLines: 3,
        ),
      ],
    );
  }
}

class _ServicePicker extends StatefulWidget {
  const _ServicePicker({required this.services, required this.selected});

  final List<dynamic> services;
  final Set<String> selected;

  @override
  State<_ServicePicker> createState() => _ServicePickerState();
}

class _ServicePickerState extends State<_ServicePicker> {
  late final Set<String> _chosen = {...widget.selected};

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final s in widget.services)
                    CheckboxListTile(
                      value: _chosen.contains(s.id),
                      title: Text(s.name as String),
                      subtitle: Text(
                        '${t.serviceMinutes('${s.durationMinutes}')} · ${Money.format(s.price as num)}',
                      ),
                      onChanged: (v) => setState(() {
                        if (v == true) {
                          _chosen.add(s.id as String);
                        } else {
                          _chosen.remove(s.id);
                        }
                      }),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context, _chosen),
                  child: Text(t.save),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
