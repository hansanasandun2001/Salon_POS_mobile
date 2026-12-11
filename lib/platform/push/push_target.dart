import 'package:pos/core/auth/permissions.dart';
import 'package:pos/modules/pos_module.dart';

/// Android notification channels (the user can mute each one).
enum PushChannel { appointments, orders, stock }

/// Channel of a push `data.type`.
PushChannel pushChannelOf(Map<String, dynamic> data) =>
    switch ('${data['type'] ?? ''}') {
      'web_order' => PushChannel.orders,
      'low_stock' => PushChannel.stock,
      _ => PushChannel.appointments,
    };

/// Where a tapped push goes. null = stay / home. Never opens a screen the
/// user may not see, nor data of another business than the active one.
String? pushRoute(
  Map<String, dynamic> data, {
  required PosModule module,
  required Permissions permissions,
  required String? businessId,
}) {
  final biz = '${data['business_id'] ?? ''}';
  if (biz.isNotEmpty && biz != businessId) return null;
  final path = module.pushPath('${data['type'] ?? ''}');
  if (path == null) return null;
  final need = module.permissionFor(path);
  if (need != null && !permissions.can(need)) return null;
  return path;
}
