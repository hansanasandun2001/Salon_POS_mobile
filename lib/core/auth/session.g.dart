// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Session _$SessionFromJson(Map<String, dynamic> json) => _Session(
  role: $enumDecode(_$UserRoleEnumMap, json['role']),
  permissions:
      (json['permissions'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, e as bool),
      ) ??
      const <String, bool>{},
  userId: json['user_id'] as String? ?? '',
  userName: json['user_name'] as String? ?? '',
  userEmail: json['user_email'] as String? ?? '',
  roleName: json['role_name'] as String? ?? '',
  businessId: json['business_id'] as String? ?? '',
  businessName: json['business_name'] as String? ?? '',
  posType: json['pos_type'] as String? ?? 'salon',
);

Map<String, dynamic> _$SessionToJson(_Session instance) => <String, dynamic>{
  'role': _$UserRoleEnumMap[instance.role]!,
  'permissions': instance.permissions,
  'user_id': instance.userId,
  'user_name': instance.userName,
  'user_email': instance.userEmail,
  'role_name': instance.roleName,
  'business_id': instance.businessId,
  'business_name': instance.businessName,
  'pos_type': instance.posType,
};

const _$UserRoleEnumMap = {UserRole.owner: 'owner', UserRole.staff: 'staff'};
