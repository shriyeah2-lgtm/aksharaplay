import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../domain/models.dart';

part 'local_db.g.dart';

class CachedActivities extends Table {
  TextColumn get id => text()();
  TextColumn get languageCode => text()();
  TextColumn get gameType => text()();
  TextColumn get payloadJson => text()();
  IntColumn get difficulty => integer().withDefault(const Constant(1))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

class LocalAttemptsQueue extends Table {
  TextColumn get clientAttemptId => text()();
  TextColumn get childId => text()();
  TextColumn get activityId => text()();
  TextColumn get gameType => text()();
  TextColumn get languageCode => text()();
  TextColumn get userAnswer => text().withDefault(const Constant(''))();
  IntColumn get hintsUsed => integer().withDefault(const Constant(0))();
  IntColumn get durationMs => integer().withDefault(const Constant(0))();
  BoolColumn get completed => boolean().withDefault(const Constant(true))();
  BoolColumn get usedAlternativeMode => boolean().withDefault(const Constant(false))();
  BoolColumn get selfCheckedCorrect => boolean().nullable()();
  RealColumn get strokeCoverage => real().nullable()();
  BoolColumn get localIsCorrect => boolean().withDefault(const Constant(false))();
  IntColumn get localStars => integer().withDefault(const Constant(1))();
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))(); // saved_local | pending | synced | failed
  IntColumn get retryCount => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();
  DateTimeColumn get attemptedAt => dateTime()();
  DateTimeColumn get syncedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {clientAttemptId};
}

class CachedMetadata extends Table {
  TextColumn get key => text()();
  TextColumn get valueJson => text()();

  @override
  Set<Column> get primaryKey => {key};
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'aksharaplay_local.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}

@DriftDatabase(tables: [CachedActivities, LocalAttemptsQueue, CachedMetadata])
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  Future<void> seedBundledDatasetsIfEmpty() async {
    final countRow = await customSelect('SELECT COUNT(*) AS c FROM cached_activities').getSingle();
    if (countRow.read<int>('c') > 0) return;

    for (final lang in ['en', 'ta', 'hi']) {
      final raw = await rootBundle.loadString('assets/datasets/$lang.json');
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final activities = decoded['activities'] as List<dynamic>? ?? [];
      await batch((b) {
        for (final item in activities) {
          final m = item as Map<String, dynamic>;
          final full = {...m, 'language_code': lang};
          b.insert(
            cachedActivities,
            CachedActivitiesCompanion.insert(
              id: m['id'] as String,
              languageCode: lang,
              gameType: m['game_type'] as String,
              payloadJson: jsonEncode(full),
              difficulty: Value((m['difficulty'] as num?)?.toInt() ?? 1),
              sortOrder: Value((m['sort_order'] as num?)?.toInt() ?? 0),
            ),
            mode: InsertMode.insertOrReplace,
          );
        }
      });
    }
  }

  Future<void> cacheRemoteActivities(List<dynamic> items) async {
    await batch((b) {
      for (final item in items) {
        final m = item as Map<String, dynamic>;
        b.insert(
          cachedActivities,
          CachedActivitiesCompanion.insert(
            id: m['id'] as String,
            languageCode: m['language_code'] as String,
            gameType: m['game_type'] as String,
            payloadJson: jsonEncode(m),
            difficulty: Value((m['difficulty'] as num?)?.toInt() ?? 1),
            sortOrder: Value((m['sort_order'] as num?)?.toInt() ?? 0),
          ),
          mode: InsertMode.insertOrReplace,
        );
      }
    });
  }

  Future<List<ActivityItem>> getActivities({
    required String languageCode,
    String? gameType,
  }) async {
    final query = select(cachedActivities)..where((t) => t.languageCode.equals(languageCode));
    if (gameType != null) {
      query.where((t) => t.gameType.equals(gameType));
    }
    query.orderBy([
      (t) => OrderingTerm(expression: t.difficulty),
      (t) => OrderingTerm(expression: t.sortOrder),
    ]);
    final rows = await query.get();
    return rows
        .map((r) => ActivityItem.fromJson(jsonDecode(r.payloadJson) as Map<String, dynamic>))
        .toList();
  }

  Future<void> enqueueAttempt(LocalAttemptsQueueCompanion entry) async {
    await into(localAttemptsQueue).insert(entry, mode: InsertMode.insertOrIgnore);
  }

  Future<List<LocalAttemptsQueueData>> getPendingAttempts(String childId) {
    return (select(localAttemptsQueue)
          ..where((t) => t.childId.equals(childId) & t.syncStatus.isNotValue('synced'))
          ..orderBy([(t) => OrderingTerm(expression: t.attemptedAt)]))
        .get();
  }

  Future<List<LocalAttemptsQueueData>> getAllAttemptsForChild(String childId) {
    return (select(localAttemptsQueue)
          ..where((t) => t.childId.equals(childId))
          ..orderBy([(t) => OrderingTerm.desc(t.attemptedAt)]))
        .get();
  }

  Future<void> markSynced(String clientAttemptId) async {
    await (update(localAttemptsQueue)..where((t) => t.clientAttemptId.equals(clientAttemptId))).write(
      LocalAttemptsQueueCompanion(
        syncStatus: const Value('synced'),
        syncedAt: Value(DateTime.now().toUtc()),
        lastError: const Value(null),
      ),
    );
  }

  Future<void> markSyncFailed(String clientAttemptId, String error) async {
    final existing = await (select(localAttemptsQueue)..where((t) => t.clientAttemptId.equals(clientAttemptId)))
        .getSingleOrNull();
    final retries = (existing?.retryCount ?? 0) + 1;
    await (update(localAttemptsQueue)..where((t) => t.clientAttemptId.equals(clientAttemptId))).write(
      LocalAttemptsQueueCompanion(
        syncStatus: const Value('pending'),
        retryCount: Value(retries),
        lastError: Value(error.length > 200 ? error.substring(0, 200) : error),
      ),
    );
  }

  Future<int> pendingCount(String childId) async {
    final rows = await getPendingAttempts(childId);
    return rows.length;
  }

  Future<void> putMeta(String key, Map<String, dynamic> data) async {
    await into(cachedMetadata).insertOnConflictUpdate(
      CachedMetadataCompanion.insert(key: key, valueJson: jsonEncode(data)),
    );
  }

  Future<Map<String, dynamic>?> getMeta(String key) async {
    final row = await (select(cachedMetadata)..where((t) => t.key.equals(key))).getSingleOrNull();
    if (row == null) return null;
    return jsonDecode(row.valueJson) as Map<String, dynamic>;
  }
}
