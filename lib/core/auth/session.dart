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
      permissions: rawPerms is Map ? perms : permissions,
      userName: (me['full_name'] ?? '').toString(),
      userEmail: (me['email'] ?? '').toString(),
    );
  }

  /// Same rule as the web app: admin / owner / salon manager / superuser
  /// have every permission. Anything else is staff (safest).
  static bool _isOwnerRole(String role, bool isSuperuser) {
    final r = role.toLowerCase();
    return isSuperuser ||
        r.contains('admin') ||
        r.contains('owner') ||
        r.contains('salon_manager') ||
        r.contains('salon manager');
  }
}
