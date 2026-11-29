import 'package:drift/drift.dart';

/// Status values of an outbox row (stored as text).
class OutboxStatus {
  const OutboxStatus._();

  static const pending = 'pending';
  static const syncing = 'syncing';
  static const done = 'done';
  static const failed = 'failed';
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
