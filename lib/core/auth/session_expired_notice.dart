import 'package:flutter_riverpod/flutter_riverpod.dart';

/// True after the app signed the user out because the session could not be
/// renewed (refresh rejected or the refresh endpoint failed). The login
/// screen then explains why, instead of just showing an empty form.
class SessionExpiredNotice extends Notifier<bool> {
  @override
  bool build() => false;

  void show() => state = true;
  void clear() => state = false;
}

final sessionExpiredNoticeProvider =
    NotifierProvider<SessionExpiredNotice, bool>(SessionExpiredNotice.new);
