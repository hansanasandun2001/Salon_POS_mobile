import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/session.dart';
import 'package:pos/core/auth/session_provider.dart';

/// Answers "may this user do X?". Owner = yes to everything.
/// Staff = only keys that are `true` in the login `permissions` map.
/// The backend still checks every request; this is for a clean UI only.
class Permissions {
  const Permissions(this._session);

  final Session? _session;

  /// `null` or empty key means "no permission needed" → allowed when logged in.
  bool can(String? key) {
    final s = _session;
    if (s == null) return false;
    if (key == null || key.isEmpty) return true;
    if (s.isOwner) return true;
    return s.permissions[key] == true;
  }

  bool canAny(Iterable<String> keys) => keys.any(can);
  bool canAll(Iterable<String> keys) => keys.every(can);

  /// Keeps only the items the user may see (bottom-nav items, menu rows).
  List<T> filter<T>(Iterable<T> items, String? Function(T item) keyOf) =>
      items.where((i) => can(keyOf(i))).toList();

  /// For the router guard: returns [noAccessPath] if [requiredKey] is not
  /// allowed, otherwise `null` (= let the user in).
  String? redirectIfDenied(String? requiredKey, String noAccessPath) =>
      can(requiredKey) ? null : noAccessPath;
}

final permissionsProvider = Provider<Permissions>(
  (ref) => Permissions(ref.watch(sessionProvider).value),
);

/// Shows [child] only when the user has [permission]. Otherwise [fallback]
/// (nothing by default). Wrap every sensitive button with it.
class PermissionGate extends ConsumerWidget {
  const PermissionGate({
    super.key,
    required this.permission,
    required this.child,
    this.fallback = const SizedBox.shrink(),
  });

  final String permission;
  final Widget child;
  final Widget fallback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref.watch(permissionsProvider).can(permission) ? child : fallback;
  }
}

/// Permission keys of features shared by every POS type.
class PlatformPermissions {
  const PlatformPermissions._();

  /// Delete an offline bill the server never accepted (owner, or staff the
  /// owner allows). Also allows "Log out anyway" with unsent bills.
  static const deleteUnsentBills = 'deleteUnsentBills';
}
