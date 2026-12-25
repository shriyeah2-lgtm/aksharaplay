import '../data/local/local_db.dart';
import '../domain/models.dart';

/// Complete offline-first local fallback store backed by Drift SQLite.
/// Enables AksharaPlay to run 100% end-to-end on standalone Android APKs and static web hosting
/// (GitHub Pages) even before a remote FastAPI server is configured.
/// Whenever the FastAPI backend IS reachable, real API calls and idempotent sync take precedence.
class LocalDemoEngine {
  static const demoParentEmail = 'parent.demo@aksharaplay.local';
  static const demoParentPass = 'DemoParent123!';

  static const _kLocalChildren = 'local_children_list';
  static const _kLocalBadges = 'local_badges_map';
  static const _kLocalParent = 'local_parent_profile';
  static const _kLocalConsent = 'local_consent_accepted';

  static final List<BadgeInfo> badgeCatalog = const [
    BadgeInfo(
      code: 'first_step',
      title: 'First Step',
      description: 'Completed your very first learning activity!',
      iconKey: 'footprint',
      pointsBonus: 15,
      earned: false,
    ),
    BadgeInfo(
      code: 'letter_explorer',
      title: 'Letter Explorer',
      description: 'Completed 5 Letter-Sound Matching activities.',
      iconKey: 'explore',
      pointsBonus: 25,
      earned: false,
    ),
    BadgeInfo(
      code: 'sound_detective',
      title: 'Sound Detective',
      description: 'Achieved 80% or higher across 5+ Letter-Sound tries.',
      iconKey: 'hearing',
      pointsBonus: 35,
      earned: false,
    ),
    BadgeInfo(
      code: 'word_builder',
      title: 'Word Builder',
      description: 'Completed 5 Word Building activities.',
      iconKey: 'construction',
      pointsBonus: 25,
      earned: false,
    ),
    BadgeInfo(
      code: 'reading_star',
      title: 'Reading Star',
      description: 'Completed 5 Read-Aloud or Reading activities.',
      iconKey: 'menu_book',
      pointsBonus: 30,
      earned: false,
    ),
    BadgeInfo(
      code: 'learning_champion',
      title: 'Learning Champion',
      description: 'Tried all 4 games and reached Level 3.',
      iconKey: 'emoji_events',
      pointsBonus: 50,
      earned: false,
    ),
  ];

  static final List<Map<String, dynamic>> _defaultChildren = [
    {
      'id': 'local-aarav',
      'nickname': 'Aarav',
      'age': 7,
      'avatar_key': 'owl',
      'preferred_language_code': 'en',
      'login_code': 'PLAY24',
      'pin': '1234',
      'current_level': 1,
      'daily_goal_minutes': 10,
      'daily_goal_activities': 3,
      'current_streak': 1,
      'total_stars': 0,
      'total_points': 0,
    },
    {
      'id': 'local-kavi',
      'nickname': 'Kavi',
      'age': 8,
      'avatar_key': 'fox',
      'preferred_language_code': 'ta',
      'login_code': 'TAM123',
      'pin': '4321',
      'current_level': 1,
      'daily_goal_minutes': 10,
      'daily_goal_activities': 3,
      'current_streak': 1,
      'total_stars': 0,
      'total_points': 0,
    },
  ];

  static Future<List<Map<String, dynamic>>> _loadChildrenRaw(LocalDatabase db) async {
    final saved = await db.getMeta(_kLocalChildren);
    if (saved != null && saved['items'] is List) {
      return (saved['items'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    await db.putMeta(_kLocalChildren, {'items': _defaultChildren});
    return _defaultChildren.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  static Future<void> _saveChildrenRaw(LocalDatabase db, List<Map<String, dynamic>> list) async {
    await db.putMeta(_kLocalChildren, {'items': list});
  }

  static Future<ChildProfile?> authenticateChild(LocalDatabase db, String loginCode, String pin) async {
    final code = loginCode.trim().toUpperCase();
    final cleanPin = pin.trim();
    final list = await _loadChildrenRaw(db);
    for (final c in list) {
      if (c['login_code'].toString().toUpperCase() == code && c['pin'].toString() == cleanPin) {
        return ChildProfile.fromJson(c);
      }
    }
    return null;
  }

  static Future<ParentProfile> authenticateOrRegisterParent(
    LocalDatabase db, {
    required String email,
    required String password,
    String? displayName,
    bool isRegister = false,
  }) async {
    final normEmail = email.trim().toLowerCase();
    final consent = await db.getMeta(_kLocalConsent);
    final hasConsent = consent?['accepted'] == true;
    final profile = ParentProfile(
      id: 'local-parent',
      email: normEmail,
      displayName: displayName?.trim().isNotEmpty == true
          ? displayName!.trim()
          : (normEmail == demoParentEmail ? 'Priya (Demo Parent)' : 'Parent'),
      hasActiveConsent: hasConsent || (normEmail == demoParentEmail && !isRegister),
    );
    await db.putMeta(_kLocalParent, {
      'id': profile.id,
      'email': profile.email,
      'display_name': profile.displayName,
      'has_active_consent': profile.hasActiveConsent,
    });
    return profile;
  }

  static Future<void> acceptConsent(LocalDatabase db) async {
    await db.putMeta(_kLocalConsent, {'accepted': true, 'at': DateTime.now().toIso8601String()});
  }

  static Future<List<ChildProfile>> listChildren(LocalDatabase db) async {
    final list = await _loadChildrenRaw(db);
    return list.map(ChildProfile.fromJson).toList();
  }

  static Future<ChildProfile> createChild(LocalDatabase db, Map<String, dynamic> data) async {
    final list = await _loadChildrenRaw(db);
    final suffix = (100 + (DateTime.now().millisecondsSinceEpoch % 899)).toString();
    final item = {
      'id': 'local-${DateTime.now().millisecondsSinceEpoch}',
      'nickname': data['nickname'],
      'age': data['age'],
      'avatar_key': data['avatar_key'] ?? 'owl',
      'preferred_language_code': data['preferred_language_code'] ?? 'en',
      'login_code': 'KID$suffix',
      'pin': data['pin'] ?? '1234',
      'current_level': 1,
      'daily_goal_minutes': 10,
      'daily_goal_activities': 3,
      'current_streak': 1,
      'total_stars': 0,
      'total_points': 0,
    };
    list.add(item);
    await _saveChildrenRaw(db, list);
    return ChildProfile.fromJson(item);
  }

  static Future<void> updateChild(LocalDatabase db, String id, Map<String, dynamic> patch) async {
    final list = await _loadChildrenRaw(db);
    for (final c in list) {
      if (c['id'] == id) {
        c.addAll(patch);
      }
    }
    await _saveChildrenRaw(db, list);
  }

  static Future<void> deleteChild(LocalDatabase db, String id) async {
    final list = await _loadChildrenRaw(db);
    list.removeWhere((c) => c['id'] == id);
    await _saveChildrenRaw(db, list);
  }

  static Future<void> updateChildStats(LocalDatabase db, ChildProfile updated) async {
    await updateChild(db, updated.id, {
      'preferred_language_code': updated.preferredLanguageCode,
      'total_stars': updated.totalStars,
      'total_points': updated.totalPoints,
      'current_level': updated.currentLevel,
      'current_streak': updated.currentStreak,
    });
  }

  static Future<List<BadgeInfo>> computeBadges(LocalDatabase db, ChildProfile child) async {
    final rows = await db.getAllAttemptsForChild(child.id);
    final completed = rows.where((r) => r.completed).toList();
    final ls = completed.where((r) => r.gameType == 'letter_sound').toList();
    final lsCorrect = ls.where((r) => r.localIsCorrect).length;
    final wb = completed.where((r) => r.gameType == 'word_building').toList();
    final ra = completed.where((r) => r.gameType == 'read_aloud').toList();
    final distinctGames = completed.map((r) => r.gameType).toSet().length;

    final saved = await db.getMeta(_kLocalBadges) ?? {};
    final earnedSet = Set<String>.from((saved[child.id] as List?)?.map((e) => e.toString()) ?? []);

    if (completed.isNotEmpty) earnedSet.add('first_step');
    if (ls.length >= 5) earnedSet.add('letter_explorer');
    if (ls.length >= 5 && lsCorrect / ls.length >= 0.8) earnedSet.add('sound_detective');
    if (wb.length >= 5) earnedSet.add('word_builder');
    if (ra.length >= 5) earnedSet.add('reading_star');
    if (distinctGames >= 4 && child.currentLevel >= 3) earnedSet.add('learning_champion');

    saved[child.id] = earnedSet.toList();
    await db.putMeta(_kLocalBadges, saved);

    return badgeCatalog
        .map(
          (b) => BadgeInfo(
            code: b.code,
            title: b.title,
            description: b.description,
            iconKey: b.iconKey,
            pointsBonus: b.pointsBonus,
            earned: earnedSet.contains(b.code),
          ),
        )
        .toList();
  }

  static Future<Map<String, dynamic>> buildChildDashboard(LocalDatabase db, ChildProfile child) async {
    final rows = await db.getAllAttemptsForChild(child.id);
    final today = DateTime.now().toUtc();
    final doneToday = rows.where((r) {
      final d = r.attemptedAt.toUtc();
      return r.completed && d.year == today.year && d.month == today.month && d.day == today.day;
    }).length;
    final badges = (await computeBadges(db, child)).where((b) => b.earned).toList();

    return {
      'daily_goal': {
        'target_activities': child.dailyGoalActivities,
        'completed_today': doneToday,
        'target_minutes': child.dailyGoalMinutes,
      },
      'badges': badges
          .map((b) => {
                'code': b.code,
                'title': b.title,
                'description': b.description,
                'icon_key': b.iconKey,
                'points_bonus': b.pointsBonus,
                'earned': true,
              })
          .toList(),
      'recommended': [
        {
          'game_type': 'letter_sound',
          'reason': 'Great warm-up! Hear the sound and pick the matching letter.',
        },
        {
          'game_type': 'word_building',
          'reason': 'Try building a fun word with picture clues and movable tiles!',
        },
      ],
    };
  }

  static Future<Map<String, dynamic>> buildParentOverview(LocalDatabase db, ChildProfile child) async {
    final rows = await db.getAllAttemptsForChild(child.id);
    final today = DateTime.now().toUtc();
    final weekly = <Map<String, dynamic>>[];
    for (int i = 6; i >= 0; i--) {
      final d = today.subtract(Duration(days: i));
      final key = '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      final count = rows.where((r) {
        final rd = r.attemptedAt.toUtc();
        return rd.year == d.year && rd.month == d.month && rd.day == d.day;
      }).length;
      weekly.add({'date': key, 'count': count});
    }
    return {
      'disclaimer': 'Local offline data — educational practice support only, NOT a medical diagnosis.',
      'total_sessions': rows.map((r) => '${r.attemptedAt.year}-${r.attemptedAt.month}-${r.attemptedAt.day}').toSet().length,
      'total_completed': rows.where((r) => r.completed).length,
      'weekly_activity': weekly,
    };
  }

  static Future<Map<String, dynamic>> buildParentAnalytics(LocalDatabase db, String childId) async {
    final rows = await db.getAllAttemptsForChild(childId);
    final games = ['letter_sound', 'word_building', 'letter_tracing', 'read_aloud'];
    final skills = games.map((g) {
      final sub = rows.where((r) => r.gameType == g).toList();
      final correct = sub.where((r) => r.localIsCorrect).length;
      final acc = sub.isEmpty ? 0.0 : (correct / sub.length) * 100.0;
      final avgHints = sub.isEmpty ? 0.0 : sub.fold<int>(0, (s, r) => s + r.hintsUsed) / sub.length;
      return {
        'game_type': g,
        'label': gameDisplayTitle(g),
        'attempts': sub.length,
        'accuracy': double.parse(acc.toStringAsFixed(1)),
        'avg_hints': double.parse(avgHints.toStringAsFixed(1)),
      };
    }).toList();

    return {
      'disclaimer': 'Local offline data — educational practice support only, NOT a medical diagnosis.',
      'skills': skills,
    };
  }

  static Future<List<Map<String, dynamic>>> buildParentHistory(LocalDatabase db, String childId) async {
    final rows = await db.getAllAttemptsForChild(childId);
    return rows
        .take(40)
        .map(
          (r) => {
            'game_label': gameDisplayTitle(r.gameType),
            'target_answer': r.userAnswer,
            'language_code': r.languageCode,
            'difficulty': 1,
            'hints_used': r.hintsUsed,
            'is_correct': r.localIsCorrect,
            'score': r.localIsCorrect ? 90 : 50,
          },
        )
        .toList();
  }

  static Future<Map<String, dynamic>> buildParentRecommendations(LocalDatabase db, String childId) async {
    final rows = await db.getAllAttemptsForChild(childId);
    final missed = rows.where((r) => !r.localIsCorrect).toList();
    final counts = <String, int>{};
    for (final m in missed) {
      counts[m.userAnswer.isEmpty ? m.activityId : m.userAnswer] =
          (counts[m.userAnswer.isEmpty ? m.activityId : m.userAnswer] ?? 0) + 1;
    }
    return {
      'disclaimer': 'Local offline data — educational practice support only, NOT a medical diagnosis.',
      'recommendations': [
        {
          'game_label': 'Letter-Sound Matching',
          'current_difficulty': 1,
          'suggestion': 'Spend 5 calm minutes practicing letter sounds with audio hints turned on.',
        },
        {
          'game_label': 'Word Building',
          'current_difficulty': 1,
          'suggestion': 'Read each picture clue aloud together before arranging the tiles.',
        },
      ],
      'weak': counts.entries
          .take(8)
          .map(
            (e) => {
              'item_label': e.key,
              'game_label': 'Practice Item',
              'retry_count': e.value,
              'plain_note': "Took a few extra tries on '${e.key}'. Repeat calmly with hints.",
            },
          )
          .toList(),
    };
  }
}
