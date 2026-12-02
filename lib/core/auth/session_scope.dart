import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/auth/session_provider.dart';

/// "Who and which business" of the current login. It changes on login,
/// register-complete, switch business and logout (not when only the name /
/// permissions are refreshed). The API client watches it, so every
/// repository and every data provider of the old salon is rebuilt: no data
/// of the previous business can show (web auth-provider / subscription
/// clean-up). Language and theme are device settings and are kept.
final sessionScopeProvider = Provider<String>(
  (ref) => ref.watch(
    sessionProvider.select(
      (s) => '${s.value?.userId ?? ''}|${s.value?.businessId ?? ''}',
    ),
  ),
);
