import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/session_provider.dart';
import 'package:pos/core/db/database_providers.dart';

bool _hasNetwork(List<ConnectivityResult> r) =>
    r.any((e) => e != ConnectivityResult.none);

/// true = phone has a network interface. (Wi-Fi without internet still says
/// true; the SyncEngine treats real network errors as offline anyway.)
final isOnlineProvider = StreamProvider<bool>((ref) async* {
  final c = Connectivity();
  yield _hasNetwork(await c.checkConnectivity());
  yield* c.onConnectivityChanged.map(_hasNetwork);
});

/// Bills waiting to sync for the active business (0 when logged out).
final pendingCountProvider = StreamProvider<int>((ref) {
  final businessId = ref.watch(sessionProvider).value?.businessId;
  if (businessId == null || businessId.isEmpty) return Stream.value(0);
  return ref.watch(outboxDaoProvider).watchPendingCount(businessId);
});
