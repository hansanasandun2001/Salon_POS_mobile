import 'package:drift/drift.dart';

/// Status values of an outbox row (stored as text).
class OutboxStatus {
  const OutboxStatus._();

  static const pending = 'pending';
  static const syncing = 'syncing';
  static const done = 'done';
  static const failed = 'failed';

  /// Sent, but no answer came (timeout): the server MAY have saved it.
  /// Never re-sent automatically while the backend has no idempotency key
  /// (owner decision 2026-12-09); the owner checks it on the web.
  static const needsCheck = 'needs_check';

  /// Every status that means "not on the server yet" (logout guard).
  static const unsynced = [pending, syncing, failed, needsCheck];
}

/// Pending offline writes. One row = one action (e.g. one bill).
/// `id` is the client UUID and is sent as the Idempotency-Key.
@DataClassName('OutboxRow')
@TableIndex(
  name: 'outbox_biz_status',
  columns: {#businessId, #status, #createdAt},
)
class Outbox extends Table {
  TextColumn get id => text()();
  TextColumn get businessId => text()();
  TextColumn get module => text()();
  TextColumn get type => text()();
  TextColumn get payloadJson => text()();
  TextColumn get localNumber => text()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get nextAttemptAt => dateTime().nullable()();
  TextColumn get serverId => text().nullable()();
  TextColumn get serverNumber => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  /// Who made it (user id). Only that user's rows are sent, so another
  /// login never sends them with the wrong token. Empty = any user.
  TextColumn get userId => text().withDefault(const Constant(''))();

  /// Temp id (e.g. an offline customer) this row needs first; see [IdMap].
  TextColumn get dependsOn => text().nullable()();

  /// Synced, but with a note for "Sync problems" (stock went negative,
  /// price changed). Kept until the owner dismisses it.
  TextColumn get warning => text().nullable()();

  /// What the offline receipt shows (module JSON), so it can be re-opened.
  TextColumn get receiptJson => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Read-only offline copy of backend lists (services, products, ...).
@DataClassName('CacheEntry')
class CacheEntries extends Table {
  TextColumn get businessId => text()();
  TextColumn get collection => text()();
  TextColumn get itemId => text()();
  TextColumn get json => text()();
  TextColumn get searchText => text().withDefault(const Constant(''))();
  TextColumn get sortKey => text().withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {businessId, collection, itemId};
}

/// Small key/value store: device id, bill counters, cache times.
@DataClassName('MetaEntry')
class Meta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

/// Temp id given offline (e.g. `tmp-<uuid>` customer) -> real server id after
/// sync. Bills made offline for that customer are sent with the real id.
@DataClassName('IdMapEntry')
class IdMap extends Table {
  TextColumn get businessId => text()();
  TextColumn get tempId => text()();
  TextColumn get serverId => text()();

  @override
  Set<Column> get primaryKey => {businessId, tempId};
}
