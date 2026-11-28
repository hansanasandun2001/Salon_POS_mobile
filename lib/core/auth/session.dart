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

  /// Builds a session from the login / register-complete / auth-me response.
  /// ASSUMED shape (docs/BACKEND_QUESTIONS.md Q3): top-level `user`, `salon`,
  /// `permissions`; role in `user.role`. Unknown role → staff (safest).
  factory Session.fromLoginResponse(Map<String, dynamic> json) {
    final user = _map(json['user']);
    final business = _map(json['salon'] ?? json['business']);
    final roleText = (user['role'] ?? json['role'] ?? '').toString();
    final perms = <String, bool>{};
    final rawPerms = json['permissions'] ?? user['permissions'];
    if (rawPerms is Map) {
      rawPerms.forEach((k, v) => perms[k.toString()] = v == true);
    }
    return Session(
      role: roleText.toLowerCase() == 'owner' ? UserRole.owner : UserRole.staff,
      permissions: perms,
      userId: (user['id'] ?? '').toString(),
      userName: (user['name'] ?? user['full_name'] ?? '').toString(),
      userEmail: (user['email'] ?? '').toString(),
      businessId: (business['id'] ?? '').toString(),
      businessName: (business['name'] ?? '').toString(),
      posType: (business['pos_type'] ?? business['industry'] ?? 'salon')
          .toString(),
    );
  }

  static Map<String, dynamic> _map(Object? v) =>
      v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};
}
