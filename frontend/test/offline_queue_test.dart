import 'package:aksharaplay/core/local_demo_engine.dart';
import 'package:aksharaplay/data/local/local_db.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('LocalDemoEngine authenticates demo kids offline and tracks badges', () async {
    final db = LocalDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final aarav = await LocalDemoEngine.authenticateChild(db, 'PLAY24', '1234');
    expect(aarav, isNotNull);
    expect(aarav!.nickname, 'Aarav');

    final kavi = await LocalDemoEngine.authenticateChild(db, 'TAM123', '4321');
    expect(kavi, isNotNull);
    expect(kavi!.preferredLanguageCode, 'ta');

    expect(await LocalDemoEngine.authenticateChild(db, 'PLAY24', '9999'), isNull);
  });

  test('LocalDatabase enqueues attempts idempotently and tracks pending/synced status', () async {
    final db = LocalDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final now = DateTime.now().toUtc();
    final entry = LocalAttemptsQueueCompanion.insert(
      clientAttemptId: 'test-att-001',
      childId: 'child-1',
      activityId: 'en-ls-01',
      gameType: 'letter_sound',
      languageCode: 'en',
      userAnswer: const Value('a'),
      localIsCorrect: const Value(true),
      localStars: const Value(3),
      syncStatus: const Value('saved_local'),
      attemptedAt: now,
    );

    await db.enqueueAttempt(entry);
    // Re-inserting same clientAttemptId should not duplicate
    await db.enqueueAttempt(entry);

    expect(await db.pendingCount('child-1'), 1);

    await db.markSynced('test-att-001');
    expect(await db.pendingCount('child-1'), 0);

    final all = await db.getAllAttemptsForChild('child-1');
    expect(all.length, 1);
    expect(all.first.syncStatus, 'synced');
  });
}
