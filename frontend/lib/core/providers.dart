import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../data/local/local_db.dart';
import '../domain/models.dart';
import 'api_client.dart';
import 'local_demo_engine.dart';
import 'secure_store.dart';
import 'speech_service.dart';

final secureStoreProvider = Provider<SecureStore>((ref) => SecureStore());
final localDbProvider = Provider<LocalDatabase>((ref) => LocalDatabase());
final apiClientProvider = Provider<ApiClient>((ref) => ApiClient(ref.watch(secureStoreProvider)));
final speechServiceProvider = Provider<SpeechService>((ref) => SpeechService());

final connectivityProvider = StreamProvider<bool>((ref) {
  final conn = Connectivity();
  return conn.onConnectivityChanged.map(
    (results) => results.any((r) => r != ConnectivityResult.none),
  );
});

Future<bool> checkIsOnline() async {
  final results = await Connectivity().checkConnectivity();
  return results.any((r) => r != ConnectivityResult.none);
}

class SyncSummaryState {
  final bool isSyncing;
  final int pendingCount;
  final String statusLabel; // saved_local | pending | synced | syncing
  final DateTime? lastSyncedAt;
  final String? lastError;

  const SyncSummaryState({
    this.isSyncing = false,
    this.pendingCount = 0,
    this.statusLabel = 'synced',
    this.lastSyncedAt,
    this.lastError,
  });

  SyncSummaryState copyWith({
    bool? isSyncing,
    int? pendingCount,
    String? statusLabel,
    DateTime? lastSyncedAt,
    String? lastError,
  }) =>
      SyncSummaryState(
        isSyncing: isSyncing ?? this.isSyncing,
        pendingCount: pendingCount ?? this.pendingCount,
        statusLabel: statusLabel ?? this.statusLabel,
        lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
        lastError: lastError,
      );
}

class SyncController extends StateNotifier<SyncSummaryState> {
  final Ref ref;
  StreamSubscription<List<ConnectivityResult>>? _sub;

  SyncController(this.ref) : super(const SyncSummaryState()) {
    _sub = Connectivity().onConnectivityChanged.listen((results) {
      final online = results.any((r) => r != ConnectivityResult.none);
      if (online) {
        syncNow();
      }
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> refreshCounts(String childId) async {
    final db = ref.read(localDbProvider);
    final pending = await db.pendingCount(childId);
    state = state.copyWith(
      pendingCount: pending,
      statusLabel: pending > 0 ? 'pending' : 'synced',
    );
  }

  Future<void> syncNow() async {
    if (state.isSyncing) return;
    final auth = ref.read(authControllerProvider);
    if (auth.role != 'child' || auth.child == null) return;
    final childId = auth.child!.id;
    final db = ref.read(localDbProvider);
    final pending = await db.getPendingAttempts(childId);

    if (pending.isEmpty) {
      state = state.copyWith(pendingCount: 0, statusLabel: 'synced', lastError: null);
      return;
    }

    final online = await checkIsOnline();
    if (!online) {
      state = state.copyWith(
        pendingCount: pending.length,
        statusLabel: 'saved_local',
        lastError: 'Offline — saved safely on device. Will sync automatically when connected.',
      );
      return;
    }

    state = state.copyWith(isSyncing: true, statusLabel: 'syncing', lastError: null);
    try {
      final api = ref.read(apiClientProvider);
      final deviceId = await ref.read(secureStoreProvider).getOrCreateDeviceId();
      final batchId = 'batch-${const Uuid().v4()}';
      final payload = {
        'client_batch_id': batchId,
        'device_id': deviceId,
        'attempts': pending
            .map(
              (a) => {
                'client_attempt_id': a.clientAttemptId,
                'activity_id': a.activityId,
                'user_answer': a.userAnswer,
                'hints_used': a.hintsUsed,
                'duration_ms': a.durationMs,
                'completed': a.completed,
                'used_alternative_mode': a.usedAlternativeMode,
                'self_checked_correct': a.selfCheckedCorrect,
                'stroke_coverage': a.strokeCoverage,
                'attempted_at': a.attemptedAt.toUtc().toIso8601String(),
              },
            )
            .toList(),
      };

      final res = await api.dio.post('/sync/push', data: payload);
      final data = res.data as Map<String, dynamic>;
      final errors = (data['errors'] as List<dynamic>? ?? []);
      final failedIds = errors.map((e) => (e as Map)['client_attempt_id'].toString()).toSet();

      for (final item in pending) {
        if (failedIds.contains(item.clientAttemptId)) {
          await db.markSyncFailed(item.clientAttemptId, 'Sync rejected by server');
        } else {
          await db.markSynced(item.clientAttemptId);
        }
      }

      // Refresh authoritative stats from server
      await ref.read(authControllerProvider.notifier).refreshChildProfile();

      final remaining = await db.pendingCount(childId);
      state = state.copyWith(
        isSyncing: false,
        pendingCount: remaining,
        statusLabel: remaining == 0 ? 'synced' : 'pending',
        lastSyncedAt: DateTime.now(),
        lastError: remaining > 0 ? 'Some items are still pending retry.' : null,
      );
    } catch (e) {
      for (final item in pending) {
        await db.markSyncFailed(item.clientAttemptId, ApiClient.extractErrorMessage(e));
      }
      state = state.copyWith(
        isSyncing: false,
        pendingCount: pending.length,
        statusLabel: 'pending',
        lastError: ApiClient.extractErrorMessage(e),
      );
    }
  }
}

final syncControllerProvider = StateNotifierProvider<SyncController, SyncSummaryState>(
  (ref) => SyncController(ref),
);

class AuthState {
  final bool loading;
  final String? role; // parent | child
  final ParentProfile? parent;
  final ChildProfile? child;
  final String? error;

  const AuthState({
    this.loading = false,
    this.role,
    this.parent,
    this.child,
    this.error,
  });

  String get activeLanguage => child?.preferredLanguageCode ?? 'en';

  AuthState copyWith({
    bool? loading,
    String? role,
    ParentProfile? parent,
    ChildProfile? child,
    String? error,
    bool clearAll = false,
  }) {
    if (clearAll) return const AuthState();
    return AuthState(
      loading: loading ?? this.loading,
      role: role ?? this.role,
      parent: parent ?? this.parent,
      child: child ?? this.child,
      error: error,
    );
  }
}

class AuthController extends StateNotifier<AuthState> {
  final Ref ref;
  AuthController(this.ref) : super(const AuthState());

  Future<bool> registerParent({
    required String email,
    required String password,
    required String displayName,
  }) async {
    state = state.copyWith(loading: true, error: null);
    try {
      final res = await ref.read(apiClientProvider).dio.post(
        '/auth/parent/register',
        data: {'email': email, 'password': password, 'display_name': displayName},
      );
      final data = res.data as Map<String, dynamic>;
      await ref.read(secureStoreProvider).saveSession(token: data['access_token'], role: 'parent');
      state = AuthState(
        role: 'parent',
        parent: ParentProfile.fromJson(data['parent'] as Map<String, dynamic>),
      );
      return true;
    } catch (e) {
      if (e is DioException && e.response == null) {
        final db = ref.read(localDbProvider);
        final parent = await LocalDemoEngine.authenticateOrRegisterParent(
          db,
          email: email,
          password: password,
          displayName: displayName,
          isRegister: true,
        );
        state = AuthState(role: 'parent', parent: parent);
        return true;
      }
      state = state.copyWith(loading: false, error: ApiClient.extractErrorMessage(e));
      return false;
    }
  }

  Future<bool> loginParent({required String email, required String password}) async {
    state = state.copyWith(loading: true, error: null);
    try {
      final res = await ref.read(apiClientProvider).dio.post(
        '/auth/parent/login',
        data: {'email': email, 'password': password},
      );
      final data = res.data as Map<String, dynamic>;
      await ref.read(secureStoreProvider).saveSession(token: data['access_token'], role: 'parent');
      state = AuthState(
        role: 'parent',
        parent: ParentProfile.fromJson(data['parent'] as Map<String, dynamic>),
      );
      return true;
    } catch (e) {
      if (e is DioException && e.response == null) {
        final db = ref.read(localDbProvider);
        final parent = await LocalDemoEngine.authenticateOrRegisterParent(
          db,
          email: email,
          password: password,
        );
        state = AuthState(role: 'parent', parent: parent);
        return true;
      }
      state = state.copyWith(loading: false, error: ApiClient.extractErrorMessage(e));
      return false;
    }
  }

  Future<bool> acceptConsent() async {
    state = state.copyWith(loading: true, error: null);
    try {
      await ref.read(apiClientProvider).dio.post(
        '/children/consents',
        data: {
          'accepted_data_policy': true,
          'accepted_audio_policy': true,
          'accepted_non_medical_notice': true,
        },
      );
      final p = state.parent;
      state = state.copyWith(
        loading: false,
        parent: p != null
            ? ParentProfile(
                id: p.id,
                email: p.email,
                displayName: p.displayName,
                hasActiveConsent: true,
              )
            : null,
      );
      return true;
    } catch (e) {
      if (e is DioException && e.response == null) {
        await LocalDemoEngine.acceptConsent(ref.read(localDbProvider));
        final p = state.parent;
        state = state.copyWith(
          loading: false,
          parent: p != null
              ? ParentProfile(
                  id: p.id,
                  email: p.email,
                  displayName: p.displayName,
                  hasActiveConsent: true,
                )
              : null,
        );
        return true;
      }
      state = state.copyWith(loading: false, error: ApiClient.extractErrorMessage(e));
      return false;
    }
  }

  Future<bool> loginChild({required String loginCode, required String pin}) async {
    state = state.copyWith(loading: true, error: null);
    final db = ref.read(localDbProvider);
    await db.seedBundledDatasetsIfEmpty();
    try {
      final res = await ref.read(apiClientProvider).dio.post(
        '/auth/child/login',
        data: {'login_code': loginCode.trim().toUpperCase(), 'pin': pin.trim()},
      );
      final data = res.data as Map<String, dynamic>;
      final child = ChildProfile.fromJson(data['child'] as Map<String, dynamic>);
      await ref.read(secureStoreProvider).saveSession(
            token: data['access_token'],
            role: 'child',
            childId: child.id,
          );
      await db.putMeta('last_child', child.toJson());
      state = AuthState(role: 'child', child: child);
      await ref.read(syncControllerProvider.notifier).refreshCounts(child.id);
      // Warm offline content cache silently in background
      unawaited(_pullRemoteBundle());
      return true;
    } catch (e) {
      // Seamless standalone offline login using local profiles + demo accounts (PLAY24/1234, TAM123/4321)
      if (e is DioException && e.response == null) {
        final localMatch = await LocalDemoEngine.authenticateChild(db, loginCode, pin);
        if (localMatch != null) {
          await db.putMeta('last_child', localMatch.toJson());
          state = AuthState(role: 'child', child: localMatch);
          await ref.read(syncControllerProvider.notifier).refreshCounts(localMatch.id);
          return true;
        }
        final cached = await db.getMeta('last_child');
        if (cached != null && cached['login_code']?.toString().toUpperCase() == loginCode.trim().toUpperCase()) {
          final child = ChildProfile.fromJson(cached);
          state = AuthState(role: 'child', child: child);
          await ref.read(syncControllerProvider.notifier).refreshCounts(child.id);
          return true;
        }
        state = state.copyWith(
          loading: false,
          error: 'Offline mode: try PLAY24 / 1234 (English) or TAM123 / 4321 (Tamil).',
        );
        return false;
      }
      state = state.copyWith(loading: false, error: ApiClient.extractErrorMessage(e));
      return false;
    }
  }

  Future<void> _pullRemoteBundle() async {
    try {
      final res = await ref.read(apiClientProvider).dio.get('/sync/pull');
      final data = res.data as Map<String, dynamic>;
      final activities = data['activities'] as List<dynamic>? ?? [];
      if (activities.isNotEmpty) {
        await ref.read(localDbProvider).cacheRemoteActivities(activities);
      }
    } catch (_) {}
  }

  Future<void> refreshChildProfile() async {
    try {
      final res = await ref.read(apiClientProvider).dio.get('/learning/dashboard');
      final data = res.data as Map<String, dynamic>;
      final child = ChildProfile.fromJson(data['child'] as Map<String, dynamic>);
      await ref.read(localDbProvider).putMeta('last_child', child.toJson());
      state = state.copyWith(child: child);
    } catch (_) {}
  }

  Future<void> setChildLanguage(String langCode) async {
    final c = state.child;
    if (c == null) return;
    final updated = c.copyWith(preferredLanguageCode: langCode);
    state = state.copyWith(child: updated);
    await ref.read(localDbProvider).putMeta('last_child', updated.toJson());
    try {
      await ref.read(apiClientProvider).dio.patch(
        '/learning/language',
        data: {'language_code': langCode},
      );
    } catch (_) {}
  }

  Future<AttemptOutcome> submitActivityAttempt({
    required ActivityItem activity,
    required String userAnswer,
    required int hintsUsed,
    required int durationMs,
    required bool completed,
    bool usedAlternativeMode = false,
    bool? selfCheckedCorrect,
    double? strokeCoverage,
  }) async {
    final child = state.child!;
    final db = ref.read(localDbProvider);
    final clientAttemptId = 'att-${const Uuid().v4()}';
    final now = DateTime.now().toUtc();

    final localCorrect = activity.gameType == 'letter_tracing'
        ? (strokeCoverage ?? 0) >= 0.45 || completed
        : activity.gameType == 'read_aloud' && selfCheckedCorrect == true
            ? true
            : userAnswer.trim().toLowerCase() == activity.targetAnswer.trim().toLowerCase();
    final localStars = !completed ? 0 : (localCorrect ? (hintsUsed == 0 ? 3 : 2) : 1);

    // 1. Always save locally first so completed work is NEVER lost!
    await db.enqueueAttempt(
      LocalAttemptsQueueCompanion.insert(
        clientAttemptId: clientAttemptId,
        childId: child.id,
        activityId: activity.id,
        gameType: activity.gameType,
        languageCode: activity.languageCode,
        userAnswer: Value(userAnswer),
        hintsUsed: Value(hintsUsed),
        durationMs: Value(durationMs),
        completed: Value(completed),
        usedAlternativeMode: Value(usedAlternativeMode),
        selfCheckedCorrect: Value(selfCheckedCorrect),
        strokeCoverage: Value(strokeCoverage),
        localIsCorrect: Value(localCorrect),
        localStars: Value(localStars),
        syncStatus: const Value('saved_local'),
        attemptedAt: now,
      ),
    );

    // 2. Try immediate online submission (backend is authoritative for rewards & adaptive state)
    final online = await checkIsOnline();
    if (online) {
      try {
        final res = await ref.read(apiClientProvider).dio.post(
          '/learning/attempts',
          data: {
            'client_attempt_id': clientAttemptId,
            'activity_id': activity.id,
            'user_answer': userAnswer,
            'hints_used': hintsUsed,
            'duration_ms': durationMs,
            'completed': completed,
            'used_alternative_mode': usedAlternativeMode,
            'self_checked_correct': selfCheckedCorrect,
            'stroke_coverage': strokeCoverage,
            'attempted_at': now.toIso8601String(),
          },
        );
        final d = res.data as Map<String, dynamic>;
        await db.markSynced(clientAttemptId);
        final updatedChild = child.copyWith(
          totalStars: (d['new_total_stars'] as num).toInt(),
          totalPoints: (d['new_total_points'] as num).toInt(),
          currentLevel: (d['new_level'] as num).toInt(),
          currentStreak: (d['new_streak'] as num).toInt(),
        );
        state = state.copyWith(child: updatedChild);
        await db.putMeta('last_child', updatedChild.toJson());
        await ref.read(syncControllerProvider.notifier).refreshCounts(child.id);

        return AttemptOutcome(
          clientAttemptId: clientAttemptId,
          isCorrect: d['is_correct'] as bool,
          score: (d['score'] as num).toInt(),
          feedbackMessage: d['feedback_message'] as String,
          starsAwarded: (d['stars_awarded'] as num).toInt(),
          pointsAwarded: (d['points_awarded'] as num).toInt(),
          newTotalStars: updatedChild.totalStars,
          newTotalPoints: updatedChild.totalPoints,
          newLevel: updatedChild.currentLevel,
          newStreak: updatedChild.currentStreak,
          adaptiveStatus: d['adaptive_status'] as String,
          adaptiveDifficulty: (d['adaptive_difficulty'] as num).toInt(),
          adaptiveReason: d['adaptive_reason'] as String,
          newlyEarnedBadges: (d['newly_earned_badges'] as List<dynamic>? ?? [])
              .map((b) => BadgeInfo.fromJson(b as Map<String, dynamic>))
              .toList(),
          syncState: 'synced',
        );
      } catch (_) {
        // Leave in local queue marked pending
      }
    }

    await db.markSyncFailed(clientAttemptId, 'Offline — waiting to sync');
    await ref.read(syncControllerProvider.notifier).refreshCounts(child.id);

    final pts = !completed ? 2 : (localCorrect ? (hintsUsed == 0 ? 15 : 12) : 6);
    final newStars = child.totalStars + localStars;
    final newPts = child.totalPoints + pts;
    final newLevel = (newPts ~/ 60) + 1;
    final updatedChild = child.copyWith(
      totalStars: newStars,
      totalPoints: newPts,
      currentLevel: newLevel,
    );
    state = state.copyWith(child: updatedChild);
    await db.putMeta('last_child', updatedChild.toJson());
    await LocalDemoEngine.updateChildStats(db, updatedChild);
    final allBadges = await LocalDemoEngine.computeBadges(db, updatedChild);
    final earnedBadges = allBadges.where((b) => b.earned).toList();

    return AttemptOutcome(
      clientAttemptId: clientAttemptId,
      isCorrect: localCorrect,
      score: localCorrect ? 90 : 50,
      feedbackMessage: localCorrect
          ? 'Awesome job! Saved right on your device.'
          : 'Great effort! Mistakes help our brain learn. Saved safely on your device!',
      starsAwarded: localStars,
      pointsAwarded: pts,
      newTotalStars: newStars,
      newTotalPoints: newPts,
      newLevel: newLevel,
      newStreak: updatedChild.currentStreak,
      adaptiveStatus: 'offline_local',
      adaptiveDifficulty: activity.difficulty,
      adaptiveReason: 'Saved locally — will sync automatically when a backend server is connected.',
      newlyEarnedBadges: earnedBadges.take(1).toList(),
      syncState: 'saved_local',
    );
  }

  Future<void> logout() async {
    try {
      await ref.read(apiClientProvider).dio.post('/auth/parent/logout');
    } catch (_) {}
    await ref.read(secureStoreProvider).clearSession();
    state = const AuthState();
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) => AuthController(ref),
);
