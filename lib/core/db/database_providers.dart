import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pos/core/db/app_database.dart';
import 'package:pos/core/db/cache_dao.dart';
import 'package:pos/core/db/id_map_dao.dart';
import 'package:pos/core/db/meta_dao.dart';
import 'package:pos/core/db/outbox_dao.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.open();
  ref.onDispose(db.close);
  return db;
});

final metaDaoProvider = Provider<MetaDao>(
  (ref) => MetaDao(ref.watch(appDatabaseProvider)),
);

final outboxDaoProvider = Provider<OutboxDao>(
  (ref) =>
      OutboxDao(ref.watch(appDatabaseProvider), ref.watch(metaDaoProvider)),
);

final cacheDaoProvider = Provider<CacheDao>(
  (ref) => CacheDao(ref.watch(appDatabaseProvider), ref.watch(metaDaoProvider)),
);

final idMapDaoProvider = Provider<IdMapDao>(
  (ref) => IdMapDao(ref.watch(appDatabaseProvider)),
);
