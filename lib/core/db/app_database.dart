import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pos/core/db/tables.dart';

part 'app_database.g.dart';

/// Local SQLite database: offline outbox + cached lists + small meta values.
/// Design: docs/OFFLINE_SYNC.md.
@DriftDatabase(tables: [Outbox, CacheEntries, Meta, IdMap])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// Opens `salora.sqlite` in the app's private documents folder.
  factory AppDatabase.open() {
    return AppDatabase(
      LazyDatabase(() async {
        final dir = await getApplicationDocumentsDirectory();
        return NativeDatabase.createInBackground(
          File(p.join(dir.path, 'salora.sqlite')),
        );
      }),
    );
  }

  @override
  int get schemaVersion => 2;

  /// v2 (1.2.0, offline POS): outbox `user_id`, `depends_on`, `warning`, `receipt_json`
  /// + the `id_map` table. Existing rows are kept.
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(outbox, outbox.userId);
        await m.addColumn(outbox, outbox.dependsOn);
        await m.addColumn(outbox, outbox.warning);
        await m.addColumn(outbox, outbox.receiptJson);
        await m.createTable(idMap);
      }
    },
  );

  /// Logout / session expiry / business switch: deletes the cached lists and
  /// the rows that are already on the server. Offline sales NOT yet sent stay
  /// (with the id map and the device counters): they are sent when that user
  /// logs in to that business again. A sale must never be lost.
  Future<void> wipe() => transaction(() async {
    await delete(cacheEntries).go();
    await (delete(
      outbox,
    )..where((t) => t.status.equals(OutboxStatus.done))).go();
  });
}
