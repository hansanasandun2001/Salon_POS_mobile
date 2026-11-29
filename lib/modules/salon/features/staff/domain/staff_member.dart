import 'package:pos/core/data/json_read.dart';

/// Status values the backend knows (docs/WEB_REFERENCE.md §3.5).
const staffStatuses = ['active', 'inactive', 'on_leave', 'break'];

class StaffMember {
  const StaffMember({
    required this.id,
    required this.name,
    this.role = '',
    this.email = '',
    this.phone = '',
    this.commissionRate = 0,
    this.status = 'active',
    this.canAccessPos = false,
    this.bio = '',
    this.completedAppointments = 0,
  });

  final String id;
  final String name;
  final String role;
  final String email;
  final String phone;
  final num commissionRate;
  final String status;
  final bool canAccessPos;
  final String bio;
  final int completedAppointments;

  bool get isActive => status == 'active';

  factory StaffMember.fromJson(Map<String, dynamic> j) => StaffMember(
    id: J.str(j, ['id']),
    name: J.str(j, ['name', 'full_name']),
    role: J.str(j, ['role']),
    email: J.str(j, ['email']),
    phone: J.str(j, ['phone']),
    commissionRate: J.number(j, ['commissionRate', 'commission_rate']),
    status: J.str(j, ['status'], 'active'),
    canAccessPos: J.boolean(j, ['canAccessPos', 'can_access_pos']),
    bio: J.str(j, ['bio']),
    completedAppointments: J.integer(j, [
      'completedAppointments',
      'completed_appointments',
    ]),
  );
}

class StaffInput {
  const StaffInput({
    required this.name,
    required this.role,
    this.email,
    this.phone,
    this.commissionRate = 0,
    this.status = 'active',
    this.canAccessPos = false,
    this.bio,
    this.password,
  });

  final String name;
  final String role;
  final String? email;
  final String? phone;
  final num commissionRate;
  final String status;
  final bool canAccessPos;
  final String? bio;
  final String? password;

  String? _blank(String? v) => (v == null || v.isEmpty) ? null : v;

  Map<String, dynamic> toJson() => {
    'name': name,
    'role': role,
    'email': _blank(email),
    'phone': _blank(phone),
    'commissionRate': commissionRate,
    'status': status,
    'canAccessPos': canAccessPos,
    'bio': _blank(bio),
    'password': ?_blank(password),
  };
}
