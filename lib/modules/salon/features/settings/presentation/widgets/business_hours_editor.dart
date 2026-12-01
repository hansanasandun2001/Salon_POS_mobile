import 'package:flutter/material.dart';
import 'package:pos/core/theme/app_text_styles.dart';
import 'package:pos/l10n/app_localizations.dart';
import 'package:pos/modules/salon/features/settings/data/settings_repository.dart';

/// "HH:MM" from a backend time ("09:00" or "09:00:00").
String hhmm(String v) => v.length >= 5 ? v.substring(0, 5) : v;

/// Shows the time picker; returns "HH:MM" or null when cancelled.
Future<String?> pickHhmm(BuildContext context, String current) async {
  final p = current.split(':');
  final picked = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(
      hour: int.tryParse(p.first) ?? 9,
      minute: p.length > 1 ? int.tryParse(p[1]) ?? 0 : 0,
    ),
  );
  if (picked == null) return null;
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(picked.hour)}:${two(picked.minute)}';
}

/// Per-day business hours: day name, open – close, "Closed" checkbox (web).
class BusinessHoursEditor extends StatelessWidget {
  const BusinessHoursEditor({
    super.key,
    required this.hours,
    required this.enabled,
    required this.onChanged,
  });

  final List<BusinessDay> hours;
  final bool enabled;
  final ValueChanged<List<BusinessDay>> onChanged;

  void _set(int i, BusinessDay d) => onChanged([...hours]..[i] = d);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Column(
      children: [
        for (var i = 0; i < hours.length; i++)
          Row(
            children: [
              Expanded(
                child: Text(hours[i].dayName, style: AppTextStyles.bodySmall),
              ),
              if (!hours[i].isClosed) ...[
                TextButton(
                  onPressed: !enabled
                      ? null
                      : () async {
                          final v = await pickHhmm(context, hours[i].opening);
                          if (v != null) _set(i, hours[i].copyWith(opening: v));
                        },
                  child: Text(hhmm(hours[i].opening)),
                ),
                const Text('–'),
                TextButton(
                  onPressed: !enabled
                      ? null
                      : () async {
                          final v = await pickHhmm(context, hours[i].closing);
                          if (v != null) _set(i, hours[i].copyWith(closing: v));
                        },
                  child: Text(hhmm(hours[i].closing)),
                ),
              ],
              Checkbox(
                value: hours[i].isClosed,
                onChanged: !enabled
                    ? null
                    : (v) => _set(i, hours[i].copyWith(isClosed: v ?? false)),
              ),
              Text(t.settingsClosed, style: AppTextStyles.label),
            ],
          ),
      ],
    );
  }
}
