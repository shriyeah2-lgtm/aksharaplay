class LanguageInfo {
  final String code;
  final String name;
  final String nativeName;
  final String fontFamily;
  final String ttsLocale;
  final bool sttSupported;
  final String sttNotes;

  const LanguageInfo({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.fontFamily,
    required this.ttsLocale,
    required this.sttSupported,
    required this.sttNotes,
  });

  factory LanguageInfo.fromJson(Map<String, dynamic> j) => LanguageInfo(
        code: j['code'] as String,
        name: j['name'] as String,
        nativeName: j['native_name'] as String,
        fontFamily: j['font_family'] as String,
        ttsLocale: j['tts_locale'] as String,
        sttSupported: j['stt_supported'] as bool? ?? false,
        sttNotes: j['stt_notes'] as String? ?? '',
      );

  Map<String, dynamic> toJson() => {
        'code': code,
        'name': name,
        'native_name': nativeName,
        'font_family': fontFamily,
        'tts_locale': ttsLocale,
        'stt_supported': sttSupported,
        'stt_notes': sttNotes,
      };
}

class ActivityItem {
  final String id;
  final String languageCode;
  final String gameType;
  final String skillTag;
  final int difficulty;
  final String promptText;
  final String audioText;
  final String targetAnswer;
  final List<String> options;
  final String hintText;
  final String? imageKey;
  final List<List<List<double>>> strokeGuides;
  final int sortOrder;

  const ActivityItem({
    required this.id,
    required this.languageCode,
    required this.gameType,
    required this.skillTag,
    required this.difficulty,
    required this.promptText,
    required this.audioText,
    required this.targetAnswer,
    required this.options,
    required this.hintText,
    this.imageKey,
    this.strokeGuides = const [],
    this.sortOrder = 0,
  });

  factory ActivityItem.fromJson(Map<String, dynamic> j, {String? langFallback}) {
    final rawGuides = j['stroke_guides'] as List<dynamic>? ?? [];
    final guides = <List<List<double>>>[];
    for (final g in rawGuides) {
      if (g is Map && g['points'] is List) {
        final pts = <List<double>>[];
        for (final p in (g['points'] as List)) {
          if (p is List && p.length >= 2) {
            pts.add([(p[0] as num).toDouble(), (p[1] as num).toDouble()]);
          }
        }
        guides.add(pts);
      }
    }
    return ActivityItem(
      id: j['id'] as String,
      languageCode: (j['language_code'] as String?) ?? langFallback ?? 'en',
      gameType: j['game_type'] as String,
      skillTag: j['skill_tag'] as String? ?? '',
      difficulty: (j['difficulty'] as num?)?.toInt() ?? 1,
      promptText: j['prompt_text'] as String,
      audioText: j['audio_text'] as String? ?? j['prompt_text'] as String,
      targetAnswer: j['target_answer'] as String,
      options: (j['options'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      hintText: j['hint_text'] as String? ?? '',
      imageKey: j['image_key'] as String?,
      strokeGuides: guides,
      sortOrder: (j['sort_order'] as num?)?.toInt() ?? 0,
    );
  }
}

class ParentProfile {
  final String id;
  final String email;
  final String displayName;
  final bool hasActiveConsent;

  const ParentProfile({
    required this.id,
    required this.email,
    required this.displayName,
    required this.hasActiveConsent,
  });

  factory ParentProfile.fromJson(Map<String, dynamic> j) => ParentProfile(
        id: j['id'] as String,
        email: j['email'] as String,
        displayName: j['display_name'] as String,
        hasActiveConsent: j['has_active_consent'] as bool? ?? false,
      );
}

class ChildProfile {
  final String id;
  final String nickname;
  final int age;
  final String avatarKey;
  final String preferredLanguageCode;
  final String loginCode;
  final int currentLevel;
  final int dailyGoalMinutes;
  final int dailyGoalActivities;
  final int currentStreak;
  final int totalStars;
  final int totalPoints;

  const ChildProfile({
    required this.id,
    required this.nickname,
    required this.age,
    required this.avatarKey,
    required this.preferredLanguageCode,
    required this.loginCode,
    required this.currentLevel,
    required this.dailyGoalMinutes,
    required this.dailyGoalActivities,
    required this.currentStreak,
    required this.totalStars,
    required this.totalPoints,
  });

  ChildProfile copyWith({
    String? preferredLanguageCode,
    int? totalStars,
    int? totalPoints,
    int? currentLevel,
    int? currentStreak,
  }) =>
      ChildProfile(
        id: id,
        nickname: nickname,
        age: age,
        avatarKey: avatarKey,
        preferredLanguageCode: preferredLanguageCode ?? this.preferredLanguageCode,
        loginCode: loginCode,
        currentLevel: currentLevel ?? this.currentLevel,
        dailyGoalMinutes: dailyGoalMinutes,
        dailyGoalActivities: dailyGoalActivities,
        currentStreak: currentStreak ?? this.currentStreak,
        totalStars: totalStars ?? this.totalStars,
        totalPoints: totalPoints ?? this.totalPoints,
      );

  factory ChildProfile.fromJson(Map<String, dynamic> j) => ChildProfile(
        id: j['id'] as String,
        nickname: j['nickname'] as String,
        age: (j['age'] as num).toInt(),
        avatarKey: j['avatar_key'] as String? ?? 'owl',
        preferredLanguageCode: j['preferred_language_code'] as String? ?? 'en',
        loginCode: j['login_code'] as String? ?? '',
        currentLevel: (j['current_level'] as num?)?.toInt() ?? 1,
        dailyGoalMinutes: (j['daily_goal_minutes'] as num?)?.toInt() ?? 10,
        dailyGoalActivities: (j['daily_goal_activities'] as num?)?.toInt() ?? 3,
        currentStreak: (j['current_streak'] as num?)?.toInt() ?? 0,
        totalStars: (j['total_stars'] as num?)?.toInt() ?? 0,
        totalPoints: (j['total_points'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'nickname': nickname,
        'age': age,
        'avatar_key': avatarKey,
        'preferred_language_code': preferredLanguageCode,
        'login_code': loginCode,
        'current_level': currentLevel,
        'daily_goal_minutes': dailyGoalMinutes,
        'daily_goal_activities': dailyGoalActivities,
        'current_streak': currentStreak,
        'total_stars': totalStars,
        'total_points': totalPoints,
      };
}

class BadgeInfo {
  final String code;
  final String title;
  final String description;
  final String iconKey;
  final int pointsBonus;
  final bool earned;
  final String? awardedAt;

  const BadgeInfo({
    required this.code,
    required this.title,
    required this.description,
    required this.iconKey,
    required this.pointsBonus,
    required this.earned,
    this.awardedAt,
  });

  factory BadgeInfo.fromJson(Map<String, dynamic> j) => BadgeInfo(
        code: j['code'] as String,
        title: j['title'] as String,
        description: j['description'] as String,
        iconKey: j['icon_key'] as String? ?? 'star',
        pointsBonus: (j['points_bonus'] as num?)?.toInt() ?? 0,
        earned: j['earned'] as bool? ?? false,
        awardedAt: j['awarded_at'] as String?,
      );
}

class AttemptOutcome {
  final String clientAttemptId;
  final bool isCorrect;
  final int score;
  final String feedbackMessage;
  final int starsAwarded;
  final int pointsAwarded;
  final int newTotalStars;
  final int newTotalPoints;
  final int newLevel;
  final int newStreak;
  final String adaptiveStatus;
  final int adaptiveDifficulty;
  final String adaptiveReason;
  final List<BadgeInfo> newlyEarnedBadges;
  final String syncState; // saved_local | pending | synced

  const AttemptOutcome({
    required this.clientAttemptId,
    required this.isCorrect,
    required this.score,
    required this.feedbackMessage,
    required this.starsAwarded,
    required this.pointsAwarded,
    required this.newTotalStars,
    required this.newTotalPoints,
    required this.newLevel,
    required this.newStreak,
    required this.adaptiveStatus,
    required this.adaptiveDifficulty,
    required this.adaptiveReason,
    required this.newlyEarnedBadges,
    required this.syncState,
  });
}

String gameDisplayTitle(String gameType) {
  switch (gameType) {
    case 'letter_sound':
      return 'Letter-Sound Matching';
    case 'word_building':
      return 'Word Building';
    case 'letter_tracing':
      return 'Letter Tracing';
    case 'read_aloud':
      return 'Read-Aloud';
    default:
      return gameType;
  }
}

String avatarEmoji(String key) {
  switch (key) {
    case 'owl':
      return '🦉';
    case 'fox':
      return '🦊';
    case 'cat':
      return '🐱';
    case 'panda':
      return '🐼';
    case 'elephant':
      return '🐘';
    case 'dolphin':
      return '🐬';
    default:
      return '🌟';
  }
}

String imageClueEmoji(String? key) {
  switch (key) {
    case 'apple':
      return '🍎';
    case 'ball':
      return '⚽';
    case 'dog':
      return '🐶';
    case 'cat':
      return '🐱';
    case 'moon':
      return '🌙';
    case 'sun':
      return '☀️';
    case 'star':
      return '⭐';
    case 'bird':
      return '🦜';
    case 'boat':
      return '⛵';
    case 'chair':
      return '🪑';
    case 'book':
      return '📖';
    case 'tree':
      return '🌳';
    case 'leaf':
      return '🍃';
    case 'flower':
      return '🪷';
    case 'home':
      return '🏠';
    case 'fish':
      return '🐟';
    case 'mango':
      return '🥭';
    case 'goat':
      return '🐐';
    case 'mouse':
      return '🐭';
    case 'stone':
      return '🪨';
    case 'smile':
      return '😊';
    case 'family':
      return '👩‍👧';
    default:
      return '✨';
  }
}
