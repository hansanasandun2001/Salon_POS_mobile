import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/storage/secure_store.dart';

/// Idle time before the app locks / logs out when nobody touches it.
const int defaultIdleMinutes = 15;

/// Choices on Settings > Security.
const List<int> idleMinuteChoices = [5, 15, 30, 60];

/// The saved idle time (device setting). Falls back to the default if the
/// phone storage cannot be read.
class IdleMinutes extends AsyncNotifier<int> {
  static const _key = 'idle_minutes';

  @override
  Future<int> build() async {
    try {
      final v = int.tryParse(
        await ref.read(secureStoreProvider).readValue(_key) ?? '',
      );
      return v != null && idleMinuteChoices.contains(v)
          ? v
          : defaultIdleMinutes;
    } catch (_) {
      return defaultIdleMinutes;
    }
  }

  Future<void> set(int minutes) async {
    await ref.read(secureStoreProvider).writeValue(_key, '$minutes');
    state = AsyncData(minutes);
  }
}

final idleMinutesProvider = AsyncNotifierProvider<IdleMinutes, int>(
  IdleMinutes.new,
);
