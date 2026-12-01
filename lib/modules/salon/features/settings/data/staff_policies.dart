import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/storage/secure_store.dart';

/// "Login & Shift Policies" (WEB_REFERENCE §3.8.2). In the web these live only
/// in the browser and nothing enforces them. Here they are saved on THIS
/// phone only (owner decision 2026-12-01) and the screen says so.
class StaffPolicies {
  const StaffPolicies({
    this.requirePin = false,
    this.autoLogoutMinutes = 30,
    this.restrictToWorkingHours = false,
    this.ownBookingsOnly = false,
    this.autoAssignWalkIns = false,
    this.enforceBreaks = false,
    this.breakMinutes = 30,
  });

  final bool requirePin;
  final int autoLogoutMinutes;
  final bool restrictToWorkingHours;
  final bool ownBookingsOnly;
  final bool autoAssignWalkIns;
  final bool enforceBreaks;
  final int breakMinutes;

  StaffPolicies copyWith({
    bool? requirePin,
    int? autoLogoutMinutes,
    bool? restrictToWorkingHours,
    bool? ownBookingsOnly,
    bool? autoAssignWalkIns,
    bool? enforceBreaks,
    int? breakMinutes,
  }) => StaffPolicies(
    requirePin: requirePin ?? this.requirePin,
    autoLogoutMinutes: autoLogoutMinutes ?? this.autoLogoutMinutes,
    restrictToWorkingHours:
        restrictToWorkingHours ?? this.restrictToWorkingHours,
    ownBookingsOnly: ownBookingsOnly ?? this.ownBookingsOnly,
    autoAssignWalkIns: autoAssignWalkIns ?? this.autoAssignWalkIns,
    enforceBreaks: enforceBreaks ?? this.enforceBreaks,
    breakMinutes: breakMinutes ?? this.breakMinutes,
  );

  Map<String, dynamic> toJson() => {
    'requirePin': requirePin,
    'autoLogoutMinutes': autoLogoutMinutes,
    'restrictToWorkingHours': restrictToWorkingHours,
    'ownBookingsOnly': ownBookingsOnly,
    'autoAssignWalkIns': autoAssignWalkIns,
    'enforceBreaks': enforceBreaks,
    'breakMinutes': breakMinutes,
  };

  factory StaffPolicies.fromJson(Map<String, dynamic> j) {
    bool b(String k) => j[k] == true;
    int n(String k, int d) => j[k] is num ? (j[k] as num).toInt() : d;
    return StaffPolicies(
      requirePin: b('requirePin'),
      autoLogoutMinutes: n('autoLogoutMinutes', 30),
      restrictToWorkingHours: b('restrictToWorkingHours'),
      ownBookingsOnly: b('ownBookingsOnly'),
      autoAssignWalkIns: b('autoAssignWalkIns'),
      enforceBreaks: b('enforceBreaks'),
      breakMinutes: n('breakMinutes', 30),
    );
  }
}

const _key = 'staff_policies';

/// Reads / writes the policies on this phone.
class StaffPoliciesController extends AsyncNotifier<StaffPolicies> {
  @override
  Future<StaffPolicies> build() async {
    try {
      final raw = await ref.read(secureStoreProvider).readValue(_key);
      if (raw == null) return const StaffPolicies();
      return StaffPolicies.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const StaffPolicies();
    }
  }

  Future<void> save(StaffPolicies p) async {
    await ref
        .read(secureStoreProvider)
        .writeValue(_key, jsonEncode(p.toJson()));
    state = AsyncData(p);
  }
}

final staffPoliciesProvider =
    AsyncNotifierProvider<StaffPoliciesController, StaffPolicies>(
      StaffPoliciesController.new,
    );
