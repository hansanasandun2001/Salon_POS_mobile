// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';

part 'session.freezed.dart';
part 'session.g.dart';

/// owner = everything allowed. staff = only what `permissions` says.
enum UserRole { owner, staff }

/// Who is logged in and what they may do. Tokens are NOT here — they live in
/// the token store (SecureStore) so they are never copied around by accident.
@freezed
abstract class Session with _$Session {
  const Session._();

  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory Session({
    required UserRole role,
    @Default(<String, bool>{}) Map<String, bool> permissions,
    @Default('') String userId,
    @Default('') String userName,
    @Default('') String userEmail,

    /// Raw backend role text (e.g. 'salon_manager'), for display only.
    @Default('') String roleName,
    @Default('') String businessId,
    @Default('') String businessName,

    /// POS type key, e.g. 'salon'. Picks the PosModule.
    @Default('salon') String posType,
  }) = _Session;

  factory Session.fromJson(Map<String, dynamic> json) =>
      _$SessionFromJson(json);

  bool get isOwner => role == UserRole.owner;

  /// Builds a session from the REAL login / refresh response (flat JSON):
  /// `user_id`, `salon_id`, `salon_name`, `role`, `is_superuser`, `permissions`.
  /// It has no user name/email: [withProfile] adds them from `/auth/me`.
  factory Session.fromLoginResponse(Map<String, dynamic> json) {
    final perms = <String, bool>{};
    final rawPerms = json['permissions'];
    if (rawPerms is Map) {
      rawPerms.forEach((k, v) => perms[k.toString()] = v == true);
    }
    return Session(
      role:
          _isOwnerRole(
            (json['role'] ?? '').toString(),
            json['is_superuser'] == true,
          )
          ? UserRole.owner
          : UserRole.staff,
      permissions: perms,
      roleName: (json['role'] ?? '').toString(),
      userId: (json['user_id'] ?? '').toString(),
      businessId: (json['salon_id'] ?? '').toString(),
      businessName: (json['salon_name'] ?? '').toString(),
    );
  }

  /// Adds name/email (and fresh role/permissions) from the `/auth/me` JSON.
  Session withProfile(Map<String, dynamic> me) {
    final perms = <String, bool>{};
    final rawPerms = me['permissions'];
    if (rawPerms is Map) {
      rawPerms.forEach((k, v) => perms[k.toString()] = v == true);
    }
    final roleText = (me['current_role'] ?? '').toString();
    return copyWith(
      role: roleText.isEmpty
          ? role
          : (_isOwnerRole(roleText, me['is_superuser'] == true)
                ? UserRole.owner
                : UserRole.staff),
      roleName: roleText.isEmpty ? roleName : roleText,
      permissions: rawPerms is Map ? perms : permissions,
      userName: (me['full_name'] ?? '').toString(),
      userEmail: (me['email'] ?? '').toString(),
    );
  }

  /// Roles with full access (exact match, same list as the web app).
  static const _fullAccessRoles = {
    'admin',
    'owner',
    'salon_admin',
    'salon admin',
    'salon_manager',
    'salon manager',
    'superuser',
  };

  /// Full access for those roles (or the backend `is_superuser` flag).
  /// Every other role is staff and uses the login `permissions` map.
  static bool _isOwnerRole(String role, bool isSuperuser) =>
      isSuperuser || _fullAccessRoles.contains(role.trim().toLowerCase());
}
