// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_db.dart';

// ignore_for_file: type=lint
class $CachedActivitiesTable extends CachedActivities
    with TableInfo<$CachedActivitiesTable, CachedActivity> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedActivitiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _languageCodeMeta =
      const VerificationMeta('languageCode');
  @override
  late final GeneratedColumn<String> languageCode = GeneratedColumn<String>(
      'language_code', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _gameTypeMeta =
      const VerificationMeta('gameType');
  @override
  late final GeneratedColumn<String> gameType = GeneratedColumn<String>(
      'game_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _payloadJsonMeta =
      const VerificationMeta('payloadJson');
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
      'payload_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _difficultyMeta =
      const VerificationMeta('difficulty');
  @override
  late final GeneratedColumn<int> difficulty = GeneratedColumn<int>(
      'difficulty', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _sortOrderMeta =
      const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
      'sort_order', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns =>
      [id, languageCode, gameType, payloadJson, difficulty, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_activities';
  @override
  VerificationContext validateIntegrity(Insertable<CachedActivity> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('language_code')) {
      context.handle(
          _languageCodeMeta,
          languageCode.isAcceptableOrUnknown(
              data['language_code']!, _languageCodeMeta));
    } else if (isInserting) {
      context.missing(_languageCodeMeta);
    }
    if (data.containsKey('game_type')) {
      context.handle(_gameTypeMeta,
          gameType.isAcceptableOrUnknown(data['game_type']!, _gameTypeMeta));
    } else if (isInserting) {
      context.missing(_gameTypeMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
          _payloadJsonMeta,
          payloadJson.isAcceptableOrUnknown(
              data['payload_json']!, _payloadJsonMeta));
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('difficulty')) {
      context.handle(
          _difficultyMeta,
          difficulty.isAcceptableOrUnknown(
              data['difficulty']!, _difficultyMeta));
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta,
          sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedActivity map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedActivity(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      languageCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}language_code'])!,
      gameType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}game_type'])!,
      payloadJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload_json'])!,
      difficulty: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}difficulty'])!,
      sortOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
    );
  }

  @override
  $CachedActivitiesTable createAlias(String alias) {
    return $CachedActivitiesTable(attachedDatabase, alias);
  }
}

class CachedActivity extends DataClass implements Insertable<CachedActivity> {
  final String id;
  final String languageCode;
  final String gameType;
  final String payloadJson;
  final int difficulty;
  final int sortOrder;
  const CachedActivity(
      {required this.id,
      required this.languageCode,
      required this.gameType,
      required this.payloadJson,
      required this.difficulty,
      required this.sortOrder});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['language_code'] = Variable<String>(languageCode);
    map['game_type'] = Variable<String>(gameType);
    map['payload_json'] = Variable<String>(payloadJson);
    map['difficulty'] = Variable<int>(difficulty);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  CachedActivitiesCompanion toCompanion(bool nullToAbsent) {
    return CachedActivitiesCompanion(
      id: Value(id),
      languageCode: Value(languageCode),
      gameType: Value(gameType),
      payloadJson: Value(payloadJson),
      difficulty: Value(difficulty),
      sortOrder: Value(sortOrder),
    );
  }

  factory CachedActivity.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedActivity(
      id: serializer.fromJson<String>(json['id']),
      languageCode: serializer.fromJson<String>(json['languageCode']),
      gameType: serializer.fromJson<String>(json['gameType']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      difficulty: serializer.fromJson<int>(json['difficulty']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'languageCode': serializer.toJson<String>(languageCode),
      'gameType': serializer.toJson<String>(gameType),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'difficulty': serializer.toJson<int>(difficulty),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  CachedActivity copyWith(
          {String? id,
          String? languageCode,
          String? gameType,
          String? payloadJson,
          int? difficulty,
          int? sortOrder}) =>
      CachedActivity(
        id: id ?? this.id,
        languageCode: languageCode ?? this.languageCode,
        gameType: gameType ?? this.gameType,
        payloadJson: payloadJson ?? this.payloadJson,
        difficulty: difficulty ?? this.difficulty,
        sortOrder: sortOrder ?? this.sortOrder,
      );
  CachedActivity copyWithCompanion(CachedActivitiesCompanion data) {
    return CachedActivity(
      id: data.id.present ? data.id.value : this.id,
      languageCode: data.languageCode.present
          ? data.languageCode.value
          : this.languageCode,
      gameType: data.gameType.present ? data.gameType.value : this.gameType,
      payloadJson:
          data.payloadJson.present ? data.payloadJson.value : this.payloadJson,
      difficulty:
          data.difficulty.present ? data.difficulty.value : this.difficulty,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedActivity(')
          ..write('id: $id, ')
          ..write('languageCode: $languageCode, ')
          ..write('gameType: $gameType, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('difficulty: $difficulty, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, languageCode, gameType, payloadJson, difficulty, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedActivity &&
          other.id == this.id &&
          other.languageCode == this.languageCode &&
          other.gameType == this.gameType &&
          other.payloadJson == this.payloadJson &&
          other.difficulty == this.difficulty &&
          other.sortOrder == this.sortOrder);
}

class CachedActivitiesCompanion extends UpdateCompanion<CachedActivity> {
  final Value<String> id;
  final Value<String> languageCode;
  final Value<String> gameType;
  final Value<String> payloadJson;
  final Value<int> difficulty;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const CachedActivitiesCompanion({
    this.id = const Value.absent(),
    this.languageCode = const Value.absent(),
    this.gameType = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedActivitiesCompanion.insert({
    required String id,
    required String languageCode,
    required String gameType,
    required String payloadJson,
    this.difficulty = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        languageCode = Value(languageCode),
        gameType = Value(gameType),
        payloadJson = Value(payloadJson);
  static Insertable<CachedActivity> custom({
    Expression<String>? id,
    Expression<String>? languageCode,
    Expression<String>? gameType,
    Expression<String>? payloadJson,
    Expression<int>? difficulty,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (languageCode != null) 'language_code': languageCode,
      if (gameType != null) 'game_type': gameType,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (difficulty != null) 'difficulty': difficulty,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedActivitiesCompanion copyWith(
      {Value<String>? id,
      Value<String>? languageCode,
      Value<String>? gameType,
      Value<String>? payloadJson,
      Value<int>? difficulty,
      Value<int>? sortOrder,
      Value<int>? rowid}) {
    return CachedActivitiesCompanion(
      id: id ?? this.id,
      languageCode: languageCode ?? this.languageCode,
      gameType: gameType ?? this.gameType,
      payloadJson: payloadJson ?? this.payloadJson,
      difficulty: difficulty ?? this.difficulty,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (languageCode.present) {
      map['language_code'] = Variable<String>(languageCode.value);
    }
    if (gameType.present) {
      map['game_type'] = Variable<String>(gameType.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<int>(difficulty.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedActivitiesCompanion(')
          ..write('id: $id, ')
          ..write('languageCode: $languageCode, ')
          ..write('gameType: $gameType, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('difficulty: $difficulty, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalAttemptsQueueTable extends LocalAttemptsQueue
    with TableInfo<$LocalAttemptsQueueTable, LocalAttemptsQueueData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalAttemptsQueueTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _clientAttemptIdMeta =
      const VerificationMeta('clientAttemptId');
  @override
  late final GeneratedColumn<String> clientAttemptId = GeneratedColumn<String>(
      'client_attempt_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _childIdMeta =
      const VerificationMeta('childId');
  @override
  late final GeneratedColumn<String> childId = GeneratedColumn<String>(
      'child_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _activityIdMeta =
      const VerificationMeta('activityId');
  @override
  late final GeneratedColumn<String> activityId = GeneratedColumn<String>(
      'activity_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _gameTypeMeta =
      const VerificationMeta('gameType');
  @override
  late final GeneratedColumn<String> gameType = GeneratedColumn<String>(
      'game_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _languageCodeMeta =
      const VerificationMeta('languageCode');
  @override
  late final GeneratedColumn<String> languageCode = GeneratedColumn<String>(
      'language_code', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _userAnswerMeta =
      const VerificationMeta('userAnswer');
  @override
  late final GeneratedColumn<String> userAnswer = GeneratedColumn<String>(
      'user_answer', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _hintsUsedMeta =
      const VerificationMeta('hintsUsed');
  @override
  late final GeneratedColumn<int> hintsUsed = GeneratedColumn<int>(
      'hints_used', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _durationMsMeta =
      const VerificationMeta('durationMs');
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
      'duration_ms', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _completedMeta =
      const VerificationMeta('completed');
  @override
  late final GeneratedColumn<bool> completed = GeneratedColumn<bool>(
      'completed', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("completed" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _usedAlternativeModeMeta =
      const VerificationMeta('usedAlternativeMode');
  @override
  late final GeneratedColumn<bool> usedAlternativeMode = GeneratedColumn<bool>(
      'used_alternative_mode', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("used_alternative_mode" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _selfCheckedCorrectMeta =
      const VerificationMeta('selfCheckedCorrect');
  @override
  late final GeneratedColumn<bool> selfCheckedCorrect = GeneratedColumn<bool>(
      'self_checked_correct', aliasedName, true,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("self_checked_correct" IN (0, 1))'));
  static const VerificationMeta _strokeCoverageMeta =
      const VerificationMeta('strokeCoverage');
  @override
  late final GeneratedColumn<double> strokeCoverage = GeneratedColumn<double>(
      'stroke_coverage', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _localIsCorrectMeta =
      const VerificationMeta('localIsCorrect');
  @override
  late final GeneratedColumn<bool> localIsCorrect = GeneratedColumn<bool>(
      'local_is_correct', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("local_is_correct" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _localStarsMeta =
      const VerificationMeta('localStars');
  @override
  late final GeneratedColumn<int> localStars = GeneratedColumn<int>(
      'local_stars', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _syncStatusMeta =
      const VerificationMeta('syncStatus');
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
      'sync_status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _retryCountMeta =
      const VerificationMeta('retryCount');
  @override
  late final GeneratedColumn<int> retryCount = GeneratedColumn<int>(
      'retry_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _lastErrorMeta =
      const VerificationMeta('lastError');
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
      'last_error', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _attemptedAtMeta =
      const VerificationMeta('attemptedAt');
  @override
  late final GeneratedColumn<DateTime> attemptedAt = GeneratedColumn<DateTime>(
      'attempted_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _syncedAtMeta =
      const VerificationMeta('syncedAt');
  @override
  late final GeneratedColumn<DateTime> syncedAt = GeneratedColumn<DateTime>(
      'synced_at', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        clientAttemptId,
        childId,
        activityId,
        gameType,
        languageCode,
        userAnswer,
        hintsUsed,
        durationMs,
        completed,
        usedAlternativeMode,
        selfCheckedCorrect,
        strokeCoverage,
        localIsCorrect,
        localStars,
        syncStatus,
        retryCount,
        lastError,
        attemptedAt,
        syncedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_attempts_queue';
  @override
  VerificationContext validateIntegrity(
      Insertable<LocalAttemptsQueueData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('client_attempt_id')) {
      context.handle(
          _clientAttemptIdMeta,
          clientAttemptId.isAcceptableOrUnknown(
              data['client_attempt_id']!, _clientAttemptIdMeta));
    } else if (isInserting) {
      context.missing(_clientAttemptIdMeta);
    }
    if (data.containsKey('child_id')) {
      context.handle(_childIdMeta,
          childId.isAcceptableOrUnknown(data['child_id']!, _childIdMeta));
    } else if (isInserting) {
      context.missing(_childIdMeta);
    }
    if (data.containsKey('activity_id')) {
      context.handle(
          _activityIdMeta,
          activityId.isAcceptableOrUnknown(
              data['activity_id']!, _activityIdMeta));
    } else if (isInserting) {
      context.missing(_activityIdMeta);
    }
    if (data.containsKey('game_type')) {
      context.handle(_gameTypeMeta,
          gameType.isAcceptableOrUnknown(data['game_type']!, _gameTypeMeta));
    } else if (isInserting) {
      context.missing(_gameTypeMeta);
    }
    if (data.containsKey('language_code')) {
      context.handle(
          _languageCodeMeta,
          languageCode.isAcceptableOrUnknown(
              data['language_code']!, _languageCodeMeta));
    } else if (isInserting) {
      context.missing(_languageCodeMeta);
    }
    if (data.containsKey('user_answer')) {
      context.handle(
          _userAnswerMeta,
          userAnswer.isAcceptableOrUnknown(
              data['user_answer']!, _userAnswerMeta));
    }
    if (data.containsKey('hints_used')) {
      context.handle(_hintsUsedMeta,
          hintsUsed.isAcceptableOrUnknown(data['hints_used']!, _hintsUsedMeta));
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
          _durationMsMeta,
          durationMs.isAcceptableOrUnknown(
              data['duration_ms']!, _durationMsMeta));
    }
    if (data.containsKey('completed')) {
      context.handle(_completedMeta,
          completed.isAcceptableOrUnknown(data['completed']!, _completedMeta));
    }
    if (data.containsKey('used_alternative_mode')) {
      context.handle(
          _usedAlternativeModeMeta,
          usedAlternativeMode.isAcceptableOrUnknown(
              data['used_alternative_mode']!, _usedAlternativeModeMeta));
    }
    if (data.containsKey('self_checked_correct')) {
      context.handle(
          _selfCheckedCorrectMeta,
          selfCheckedCorrect.isAcceptableOrUnknown(
              data['self_checked_correct']!, _selfCheckedCorrectMeta));
    }
    if (data.containsKey('stroke_coverage')) {
      context.handle(
          _strokeCoverageMeta,
          strokeCoverage.isAcceptableOrUnknown(
              data['stroke_coverage']!, _strokeCoverageMeta));
    }
    if (data.containsKey('local_is_correct')) {
      context.handle(
          _localIsCorrectMeta,
          localIsCorrect.isAcceptableOrUnknown(
              data['local_is_correct']!, _localIsCorrectMeta));
    }
    if (data.containsKey('local_stars')) {
      context.handle(
          _localStarsMeta,
          localStars.isAcceptableOrUnknown(
              data['local_stars']!, _localStarsMeta));
    }
    if (data.containsKey('sync_status')) {
      context.handle(
          _syncStatusMeta,
          syncStatus.isAcceptableOrUnknown(
              data['sync_status']!, _syncStatusMeta));
    }
    if (data.containsKey('retry_count')) {
      context.handle(
          _retryCountMeta,
          retryCount.isAcceptableOrUnknown(
              data['retry_count']!, _retryCountMeta));
    }
    if (data.containsKey('last_error')) {
      context.handle(_lastErrorMeta,
          lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta));
    }
    if (data.containsKey('attempted_at')) {
      context.handle(
          _attemptedAtMeta,
          attemptedAt.isAcceptableOrUnknown(
              data['attempted_at']!, _attemptedAtMeta));
    } else if (isInserting) {
      context.missing(_attemptedAtMeta);
    }
    if (data.containsKey('synced_at')) {
      context.handle(_syncedAtMeta,
          syncedAt.isAcceptableOrUnknown(data['synced_at']!, _syncedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clientAttemptId};
  @override
  LocalAttemptsQueueData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalAttemptsQueueData(
      clientAttemptId: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}client_attempt_id'])!,
      childId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}child_id'])!,
      activityId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}activity_id'])!,
      gameType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}game_type'])!,
      languageCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}language_code'])!,
      userAnswer: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}user_answer'])!,
      hintsUsed: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}hints_used'])!,
      durationMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}duration_ms'])!,
      completed: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}completed'])!,
      usedAlternativeMode: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}used_alternative_mode'])!,
      selfCheckedCorrect: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}self_checked_correct']),
      strokeCoverage: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}stroke_coverage']),
      localIsCorrect: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}local_is_correct'])!,
      localStars: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}local_stars'])!,
      syncStatus: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_status'])!,
      retryCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}retry_count'])!,
      lastError: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_error']),
      attemptedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}attempted_at'])!,
      syncedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}synced_at']),
    );
  }

  @override
  $LocalAttemptsQueueTable createAlias(String alias) {
    return $LocalAttemptsQueueTable(attachedDatabase, alias);
  }
}

class LocalAttemptsQueueData extends DataClass
    implements Insertable<LocalAttemptsQueueData> {
  final String clientAttemptId;
  final String childId;
  final String activityId;
  final String gameType;
  final String languageCode;
  final String userAnswer;
  final int hintsUsed;
  final int durationMs;
  final bool completed;
  final bool usedAlternativeMode;
  final bool? selfCheckedCorrect;
  final double? strokeCoverage;
  final bool localIsCorrect;
  final int localStars;
  final String syncStatus;
  final int retryCount;
  final String? lastError;
  final DateTime attemptedAt;
  final DateTime? syncedAt;
  const LocalAttemptsQueueData(
      {required this.clientAttemptId,
      required this.childId,
      required this.activityId,
      required this.gameType,
      required this.languageCode,
      required this.userAnswer,
      required this.hintsUsed,
      required this.durationMs,
      required this.completed,
      required this.usedAlternativeMode,
      this.selfCheckedCorrect,
      this.strokeCoverage,
      required this.localIsCorrect,
      required this.localStars,
      required this.syncStatus,
      required this.retryCount,
      this.lastError,
      required this.attemptedAt,
      this.syncedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['client_attempt_id'] = Variable<String>(clientAttemptId);
    map['child_id'] = Variable<String>(childId);
    map['activity_id'] = Variable<String>(activityId);
    map['game_type'] = Variable<String>(gameType);
    map['language_code'] = Variable<String>(languageCode);
    map['user_answer'] = Variable<String>(userAnswer);
    map['hints_used'] = Variable<int>(hintsUsed);
    map['duration_ms'] = Variable<int>(durationMs);
    map['completed'] = Variable<bool>(completed);
    map['used_alternative_mode'] = Variable<bool>(usedAlternativeMode);
    if (!nullToAbsent || selfCheckedCorrect != null) {
      map['self_checked_correct'] = Variable<bool>(selfCheckedCorrect);
    }
    if (!nullToAbsent || strokeCoverage != null) {
      map['stroke_coverage'] = Variable<double>(strokeCoverage);
    }
    map['local_is_correct'] = Variable<bool>(localIsCorrect);
    map['local_stars'] = Variable<int>(localStars);
    map['sync_status'] = Variable<String>(syncStatus);
    map['retry_count'] = Variable<int>(retryCount);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    map['attempted_at'] = Variable<DateTime>(attemptedAt);
    if (!nullToAbsent || syncedAt != null) {
      map['synced_at'] = Variable<DateTime>(syncedAt);
    }
    return map;
  }

  LocalAttemptsQueueCompanion toCompanion(bool nullToAbsent) {
    return LocalAttemptsQueueCompanion(
      clientAttemptId: Value(clientAttemptId),
      childId: Value(childId),
      activityId: Value(activityId),
      gameType: Value(gameType),
      languageCode: Value(languageCode),
      userAnswer: Value(userAnswer),
      hintsUsed: Value(hintsUsed),
      durationMs: Value(durationMs),
      completed: Value(completed),
      usedAlternativeMode: Value(usedAlternativeMode),
      selfCheckedCorrect: selfCheckedCorrect == null && nullToAbsent
          ? const Value.absent()
          : Value(selfCheckedCorrect),
      strokeCoverage: strokeCoverage == null && nullToAbsent
          ? const Value.absent()
          : Value(strokeCoverage),
      localIsCorrect: Value(localIsCorrect),
      localStars: Value(localStars),
      syncStatus: Value(syncStatus),
      retryCount: Value(retryCount),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      attemptedAt: Value(attemptedAt),
      syncedAt: syncedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(syncedAt),
    );
  }

  factory LocalAttemptsQueueData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalAttemptsQueueData(
      clientAttemptId: serializer.fromJson<String>(json['clientAttemptId']),
      childId: serializer.fromJson<String>(json['childId']),
      activityId: serializer.fromJson<String>(json['activityId']),
      gameType: serializer.fromJson<String>(json['gameType']),
      languageCode: serializer.fromJson<String>(json['languageCode']),
      userAnswer: serializer.fromJson<String>(json['userAnswer']),
      hintsUsed: serializer.fromJson<int>(json['hintsUsed']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      completed: serializer.fromJson<bool>(json['completed']),
      usedAlternativeMode:
          serializer.fromJson<bool>(json['usedAlternativeMode']),
      selfCheckedCorrect:
          serializer.fromJson<bool?>(json['selfCheckedCorrect']),
      strokeCoverage: serializer.fromJson<double?>(json['strokeCoverage']),
      localIsCorrect: serializer.fromJson<bool>(json['localIsCorrect']),
      localStars: serializer.fromJson<int>(json['localStars']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
      retryCount: serializer.fromJson<int>(json['retryCount']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      attemptedAt: serializer.fromJson<DateTime>(json['attemptedAt']),
      syncedAt: serializer.fromJson<DateTime?>(json['syncedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clientAttemptId': serializer.toJson<String>(clientAttemptId),
      'childId': serializer.toJson<String>(childId),
      'activityId': serializer.toJson<String>(activityId),
      'gameType': serializer.toJson<String>(gameType),
      'languageCode': serializer.toJson<String>(languageCode),
      'userAnswer': serializer.toJson<String>(userAnswer),
      'hintsUsed': serializer.toJson<int>(hintsUsed),
      'durationMs': serializer.toJson<int>(durationMs),
      'completed': serializer.toJson<bool>(completed),
      'usedAlternativeMode': serializer.toJson<bool>(usedAlternativeMode),
      'selfCheckedCorrect': serializer.toJson<bool?>(selfCheckedCorrect),
      'strokeCoverage': serializer.toJson<double?>(strokeCoverage),
      'localIsCorrect': serializer.toJson<bool>(localIsCorrect),
      'localStars': serializer.toJson<int>(localStars),
      'syncStatus': serializer.toJson<String>(syncStatus),
      'retryCount': serializer.toJson<int>(retryCount),
      'lastError': serializer.toJson<String?>(lastError),
      'attemptedAt': serializer.toJson<DateTime>(attemptedAt),
      'syncedAt': serializer.toJson<DateTime?>(syncedAt),
    };
  }

  LocalAttemptsQueueData copyWith(
          {String? clientAttemptId,
          String? childId,
          String? activityId,
          String? gameType,
          String? languageCode,
          String? userAnswer,
          int? hintsUsed,
          int? durationMs,
          bool? completed,
          bool? usedAlternativeMode,
          Value<bool?> selfCheckedCorrect = const Value.absent(),
          Value<double?> strokeCoverage = const Value.absent(),
          bool? localIsCorrect,
          int? localStars,
          String? syncStatus,
          int? retryCount,
          Value<String?> lastError = const Value.absent(),
          DateTime? attemptedAt,
          Value<DateTime?> syncedAt = const Value.absent()}) =>
      LocalAttemptsQueueData(
        clientAttemptId: clientAttemptId ?? this.clientAttemptId,
        childId: childId ?? this.childId,
        activityId: activityId ?? this.activityId,
        gameType: gameType ?? this.gameType,
        languageCode: languageCode ?? this.languageCode,
        userAnswer: userAnswer ?? this.userAnswer,
        hintsUsed: hintsUsed ?? this.hintsUsed,
        durationMs: durationMs ?? this.durationMs,
        completed: completed ?? this.completed,
        usedAlternativeMode: usedAlternativeMode ?? this.usedAlternativeMode,
        selfCheckedCorrect: selfCheckedCorrect.present
            ? selfCheckedCorrect.value
            : this.selfCheckedCorrect,
        strokeCoverage:
            strokeCoverage.present ? strokeCoverage.value : this.strokeCoverage,
        localIsCorrect: localIsCorrect ?? this.localIsCorrect,
        localStars: localStars ?? this.localStars,
        syncStatus: syncStatus ?? this.syncStatus,
        retryCount: retryCount ?? this.retryCount,
        lastError: lastError.present ? lastError.value : this.lastError,
        attemptedAt: attemptedAt ?? this.attemptedAt,
        syncedAt: syncedAt.present ? syncedAt.value : this.syncedAt,
      );
  LocalAttemptsQueueData copyWithCompanion(LocalAttemptsQueueCompanion data) {
    return LocalAttemptsQueueData(
      clientAttemptId: data.clientAttemptId.present
          ? data.clientAttemptId.value
          : this.clientAttemptId,
      childId: data.childId.present ? data.childId.value : this.childId,
      activityId:
          data.activityId.present ? data.activityId.value : this.activityId,
      gameType: data.gameType.present ? data.gameType.value : this.gameType,
      languageCode: data.languageCode.present
          ? data.languageCode.value
          : this.languageCode,
      userAnswer:
          data.userAnswer.present ? data.userAnswer.value : this.userAnswer,
      hintsUsed: data.hintsUsed.present ? data.hintsUsed.value : this.hintsUsed,
      durationMs:
          data.durationMs.present ? data.durationMs.value : this.durationMs,
      completed: data.completed.present ? data.completed.value : this.completed,
      usedAlternativeMode: data.usedAlternativeMode.present
          ? data.usedAlternativeMode.value
          : this.usedAlternativeMode,
      selfCheckedCorrect: data.selfCheckedCorrect.present
          ? data.selfCheckedCorrect.value
          : this.selfCheckedCorrect,
      strokeCoverage: data.strokeCoverage.present
          ? data.strokeCoverage.value
          : this.strokeCoverage,
      localIsCorrect: data.localIsCorrect.present
          ? data.localIsCorrect.value
          : this.localIsCorrect,
      localStars:
          data.localStars.present ? data.localStars.value : this.localStars,
      syncStatus:
          data.syncStatus.present ? data.syncStatus.value : this.syncStatus,
      retryCount:
          data.retryCount.present ? data.retryCount.value : this.retryCount,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      attemptedAt:
          data.attemptedAt.present ? data.attemptedAt.value : this.attemptedAt,
      syncedAt: data.syncedAt.present ? data.syncedAt.value : this.syncedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalAttemptsQueueData(')
          ..write('clientAttemptId: $clientAttemptId, ')
          ..write('childId: $childId, ')
          ..write('activityId: $activityId, ')
          ..write('gameType: $gameType, ')
          ..write('languageCode: $languageCode, ')
          ..write('userAnswer: $userAnswer, ')
          ..write('hintsUsed: $hintsUsed, ')
          ..write('durationMs: $durationMs, ')
          ..write('completed: $completed, ')
          ..write('usedAlternativeMode: $usedAlternativeMode, ')
          ..write('selfCheckedCorrect: $selfCheckedCorrect, ')
          ..write('strokeCoverage: $strokeCoverage, ')
          ..write('localIsCorrect: $localIsCorrect, ')
          ..write('localStars: $localStars, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('retryCount: $retryCount, ')
          ..write('lastError: $lastError, ')
          ..write('attemptedAt: $attemptedAt, ')
          ..write('syncedAt: $syncedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      clientAttemptId,
      childId,
      activityId,
      gameType,
      languageCode,
      userAnswer,
      hintsUsed,
      durationMs,
      completed,
      usedAlternativeMode,
      selfCheckedCorrect,
      strokeCoverage,
      localIsCorrect,
      localStars,
      syncStatus,
      retryCount,
      lastError,
      attemptedAt,
      syncedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalAttemptsQueueData &&
          other.clientAttemptId == this.clientAttemptId &&
          other.childId == this.childId &&
          other.activityId == this.activityId &&
          other.gameType == this.gameType &&
          other.languageCode == this.languageCode &&
          other.userAnswer == this.userAnswer &&
          other.hintsUsed == this.hintsUsed &&
          other.durationMs == this.durationMs &&
          other.completed == this.completed &&
          other.usedAlternativeMode == this.usedAlternativeMode &&
          other.selfCheckedCorrect == this.selfCheckedCorrect &&
          other.strokeCoverage == this.strokeCoverage &&
          other.localIsCorrect == this.localIsCorrect &&
          other.localStars == this.localStars &&
          other.syncStatus == this.syncStatus &&
          other.retryCount == this.retryCount &&
          other.lastError == this.lastError &&
          other.attemptedAt == this.attemptedAt &&
          other.syncedAt == this.syncedAt);
}

class LocalAttemptsQueueCompanion
    extends UpdateCompanion<LocalAttemptsQueueData> {
  final Value<String> clientAttemptId;
  final Value<String> childId;
  final Value<String> activityId;
  final Value<String> gameType;
  final Value<String> languageCode;
  final Value<String> userAnswer;
  final Value<int> hintsUsed;
  final Value<int> durationMs;
  final Value<bool> completed;
  final Value<bool> usedAlternativeMode;
  final Value<bool?> selfCheckedCorrect;
  final Value<double?> strokeCoverage;
  final Value<bool> localIsCorrect;
  final Value<int> localStars;
  final Value<String> syncStatus;
  final Value<int> retryCount;
  final Value<String?> lastError;
  final Value<DateTime> attemptedAt;
  final Value<DateTime?> syncedAt;
  final Value<int> rowid;
  const LocalAttemptsQueueCompanion({
    this.clientAttemptId = const Value.absent(),
    this.childId = const Value.absent(),
    this.activityId = const Value.absent(),
    this.gameType = const Value.absent(),
    this.languageCode = const Value.absent(),
    this.userAnswer = const Value.absent(),
    this.hintsUsed = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.completed = const Value.absent(),
    this.usedAlternativeMode = const Value.absent(),
    this.selfCheckedCorrect = const Value.absent(),
    this.strokeCoverage = const Value.absent(),
    this.localIsCorrect = const Value.absent(),
    this.localStars = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.lastError = const Value.absent(),
    this.attemptedAt = const Value.absent(),
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalAttemptsQueueCompanion.insert({
    required String clientAttemptId,
    required String childId,
    required String activityId,
    required String gameType,
    required String languageCode,
    this.userAnswer = const Value.absent(),
    this.hintsUsed = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.completed = const Value.absent(),
    this.usedAlternativeMode = const Value.absent(),
    this.selfCheckedCorrect = const Value.absent(),
    this.strokeCoverage = const Value.absent(),
    this.localIsCorrect = const Value.absent(),
    this.localStars = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.retryCount = const Value.absent(),
    this.lastError = const Value.absent(),
    required DateTime attemptedAt,
    this.syncedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : clientAttemptId = Value(clientAttemptId),
        childId = Value(childId),
        activityId = Value(activityId),
        gameType = Value(gameType),
        languageCode = Value(languageCode),
        attemptedAt = Value(attemptedAt);
  static Insertable<LocalAttemptsQueueData> custom({
    Expression<String>? clientAttemptId,
    Expression<String>? childId,
    Expression<String>? activityId,
    Expression<String>? gameType,
    Expression<String>? languageCode,
    Expression<String>? userAnswer,
    Expression<int>? hintsUsed,
    Expression<int>? durationMs,
    Expression<bool>? completed,
    Expression<bool>? usedAlternativeMode,
    Expression<bool>? selfCheckedCorrect,
    Expression<double>? strokeCoverage,
    Expression<bool>? localIsCorrect,
    Expression<int>? localStars,
    Expression<String>? syncStatus,
    Expression<int>? retryCount,
    Expression<String>? lastError,
    Expression<DateTime>? attemptedAt,
    Expression<DateTime>? syncedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clientAttemptId != null) 'client_attempt_id': clientAttemptId,
      if (childId != null) 'child_id': childId,
      if (activityId != null) 'activity_id': activityId,
      if (gameType != null) 'game_type': gameType,
      if (languageCode != null) 'language_code': languageCode,
      if (userAnswer != null) 'user_answer': userAnswer,
      if (hintsUsed != null) 'hints_used': hintsUsed,
      if (durationMs != null) 'duration_ms': durationMs,
      if (completed != null) 'completed': completed,
      if (usedAlternativeMode != null)
        'used_alternative_mode': usedAlternativeMode,
      if (selfCheckedCorrect != null)
        'self_checked_correct': selfCheckedCorrect,
      if (strokeCoverage != null) 'stroke_coverage': strokeCoverage,
      if (localIsCorrect != null) 'local_is_correct': localIsCorrect,
      if (localStars != null) 'local_stars': localStars,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (retryCount != null) 'retry_count': retryCount,
      if (lastError != null) 'last_error': lastError,
      if (attemptedAt != null) 'attempted_at': attemptedAt,
      if (syncedAt != null) 'synced_at': syncedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalAttemptsQueueCompanion copyWith(
      {Value<String>? clientAttemptId,
      Value<String>? childId,
      Value<String>? activityId,
      Value<String>? gameType,
      Value<String>? languageCode,
      Value<String>? userAnswer,
      Value<int>? hintsUsed,
      Value<int>? durationMs,
      Value<bool>? completed,
      Value<bool>? usedAlternativeMode,
      Value<bool?>? selfCheckedCorrect,
      Value<double?>? strokeCoverage,
      Value<bool>? localIsCorrect,
      Value<int>? localStars,
      Value<String>? syncStatus,
      Value<int>? retryCount,
      Value<String?>? lastError,
      Value<DateTime>? attemptedAt,
      Value<DateTime?>? syncedAt,
      Value<int>? rowid}) {
    return LocalAttemptsQueueCompanion(
      clientAttemptId: clientAttemptId ?? this.clientAttemptId,
      childId: childId ?? this.childId,
      activityId: activityId ?? this.activityId,
      gameType: gameType ?? this.gameType,
      languageCode: languageCode ?? this.languageCode,
      userAnswer: userAnswer ?? this.userAnswer,
      hintsUsed: hintsUsed ?? this.hintsUsed,
      durationMs: durationMs ?? this.durationMs,
      completed: completed ?? this.completed,
      usedAlternativeMode: usedAlternativeMode ?? this.usedAlternativeMode,
      selfCheckedCorrect: selfCheckedCorrect ?? this.selfCheckedCorrect,
      strokeCoverage: strokeCoverage ?? this.strokeCoverage,
      localIsCorrect: localIsCorrect ?? this.localIsCorrect,
      localStars: localStars ?? this.localStars,
      syncStatus: syncStatus ?? this.syncStatus,
      retryCount: retryCount ?? this.retryCount,
      lastError: lastError ?? this.lastError,
      attemptedAt: attemptedAt ?? this.attemptedAt,
      syncedAt: syncedAt ?? this.syncedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clientAttemptId.present) {
      map['client_attempt_id'] = Variable<String>(clientAttemptId.value);
    }
    if (childId.present) {
      map['child_id'] = Variable<String>(childId.value);
    }
    if (activityId.present) {
      map['activity_id'] = Variable<String>(activityId.value);
    }
    if (gameType.present) {
      map['game_type'] = Variable<String>(gameType.value);
    }
    if (languageCode.present) {
      map['language_code'] = Variable<String>(languageCode.value);
    }
    if (userAnswer.present) {
      map['user_answer'] = Variable<String>(userAnswer.value);
    }
    if (hintsUsed.present) {
      map['hints_used'] = Variable<int>(hintsUsed.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (completed.present) {
      map['completed'] = Variable<bool>(completed.value);
    }
    if (usedAlternativeMode.present) {
      map['used_alternative_mode'] = Variable<bool>(usedAlternativeMode.value);
    }
    if (selfCheckedCorrect.present) {
      map['self_checked_correct'] = Variable<bool>(selfCheckedCorrect.value);
    }
    if (strokeCoverage.present) {
      map['stroke_coverage'] = Variable<double>(strokeCoverage.value);
    }
    if (localIsCorrect.present) {
      map['local_is_correct'] = Variable<bool>(localIsCorrect.value);
    }
    if (localStars.present) {
      map['local_stars'] = Variable<int>(localStars.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (retryCount.present) {
      map['retry_count'] = Variable<int>(retryCount.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (attemptedAt.present) {
      map['attempted_at'] = Variable<DateTime>(attemptedAt.value);
    }
    if (syncedAt.present) {
      map['synced_at'] = Variable<DateTime>(syncedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalAttemptsQueueCompanion(')
          ..write('clientAttemptId: $clientAttemptId, ')
          ..write('childId: $childId, ')
          ..write('activityId: $activityId, ')
          ..write('gameType: $gameType, ')
          ..write('languageCode: $languageCode, ')
          ..write('userAnswer: $userAnswer, ')
          ..write('hintsUsed: $hintsUsed, ')
          ..write('durationMs: $durationMs, ')
          ..write('completed: $completed, ')
          ..write('usedAlternativeMode: $usedAlternativeMode, ')
          ..write('selfCheckedCorrect: $selfCheckedCorrect, ')
          ..write('strokeCoverage: $strokeCoverage, ')
          ..write('localIsCorrect: $localIsCorrect, ')
          ..write('localStars: $localStars, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('retryCount: $retryCount, ')
          ..write('lastError: $lastError, ')
          ..write('attemptedAt: $attemptedAt, ')
          ..write('syncedAt: $syncedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedMetadataTable extends CachedMetadata
    with TableInfo<$CachedMetadataTable, CachedMetadataData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedMetadataTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
      'key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueJsonMeta =
      const VerificationMeta('valueJson');
  @override
  late final GeneratedColumn<String> valueJson = GeneratedColumn<String>(
      'value_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [key, valueJson];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_metadata';
  @override
  VerificationContext validateIntegrity(Insertable<CachedMetadataData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
          _keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value_json')) {
      context.handle(_valueJsonMeta,
          valueJson.isAcceptableOrUnknown(data['value_json']!, _valueJsonMeta));
    } else if (isInserting) {
      context.missing(_valueJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  CachedMetadataData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedMetadataData(
      key: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      valueJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}value_json'])!,
    );
  }

  @override
  $CachedMetadataTable createAlias(String alias) {
    return $CachedMetadataTable(attachedDatabase, alias);
  }
}

class CachedMetadataData extends DataClass
    implements Insertable<CachedMetadataData> {
  final String key;
  final String valueJson;
  const CachedMetadataData({required this.key, required this.valueJson});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value_json'] = Variable<String>(valueJson);
    return map;
  }

  CachedMetadataCompanion toCompanion(bool nullToAbsent) {
    return CachedMetadataCompanion(
      key: Value(key),
      valueJson: Value(valueJson),
    );
  }

  factory CachedMetadataData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedMetadataData(
      key: serializer.fromJson<String>(json['key']),
      valueJson: serializer.fromJson<String>(json['valueJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'valueJson': serializer.toJson<String>(valueJson),
    };
  }

  CachedMetadataData copyWith({String? key, String? valueJson}) =>
      CachedMetadataData(
        key: key ?? this.key,
        valueJson: valueJson ?? this.valueJson,
      );
  CachedMetadataData copyWithCompanion(CachedMetadataCompanion data) {
    return CachedMetadataData(
      key: data.key.present ? data.key.value : this.key,
      valueJson: data.valueJson.present ? data.valueJson.value : this.valueJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedMetadataData(')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, valueJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedMetadataData &&
          other.key == this.key &&
          other.valueJson == this.valueJson);
}

class CachedMetadataCompanion extends UpdateCompanion<CachedMetadataData> {
  final Value<String> key;
  final Value<String> valueJson;
  final Value<int> rowid;
  const CachedMetadataCompanion({
    this.key = const Value.absent(),
    this.valueJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedMetadataCompanion.insert({
    required String key,
    required String valueJson,
    this.rowid = const Value.absent(),
  })  : key = Value(key),
        valueJson = Value(valueJson);
  static Insertable<CachedMetadataData> custom({
    Expression<String>? key,
    Expression<String>? valueJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (valueJson != null) 'value_json': valueJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedMetadataCompanion copyWith(
      {Value<String>? key, Value<String>? valueJson, Value<int>? rowid}) {
    return CachedMetadataCompanion(
      key: key ?? this.key,
      valueJson: valueJson ?? this.valueJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (valueJson.present) {
      map['value_json'] = Variable<String>(valueJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedMetadataCompanion(')
          ..write('key: $key, ')
          ..write('valueJson: $valueJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalDatabase extends GeneratedDatabase {
  _$LocalDatabase(QueryExecutor e) : super(e);
  $LocalDatabaseManager get managers => $LocalDatabaseManager(this);
  late final $CachedActivitiesTable cachedActivities =
      $CachedActivitiesTable(this);
  late final $LocalAttemptsQueueTable localAttemptsQueue =
      $LocalAttemptsQueueTable(this);
  late final $CachedMetadataTable cachedMetadata = $CachedMetadataTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [cachedActivities, localAttemptsQueue, cachedMetadata];
}

typedef $$CachedActivitiesTableCreateCompanionBuilder
    = CachedActivitiesCompanion Function({
  required String id,
  required String languageCode,
  required String gameType,
  required String payloadJson,
  Value<int> difficulty,
  Value<int> sortOrder,
  Value<int> rowid,
});
typedef $$CachedActivitiesTableUpdateCompanionBuilder
    = CachedActivitiesCompanion Function({
  Value<String> id,
  Value<String> languageCode,
  Value<String> gameType,
  Value<String> payloadJson,
  Value<int> difficulty,
  Value<int> sortOrder,
  Value<int> rowid,
});

class $$CachedActivitiesTableFilterComposer
    extends Composer<_$LocalDatabase, $CachedActivitiesTable> {
  $$CachedActivitiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get languageCode => $composableBuilder(
      column: $table.languageCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get gameType => $composableBuilder(
      column: $table.gameType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get difficulty => $composableBuilder(
      column: $table.difficulty, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnFilters(column));
}

class $$CachedActivitiesTableOrderingComposer
    extends Composer<_$LocalDatabase, $CachedActivitiesTable> {
  $$CachedActivitiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get languageCode => $composableBuilder(
      column: $table.languageCode,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get gameType => $composableBuilder(
      column: $table.gameType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get difficulty => $composableBuilder(
      column: $table.difficulty, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnOrderings(column));
}

class $$CachedActivitiesTableAnnotationComposer
    extends Composer<_$LocalDatabase, $CachedActivitiesTable> {
  $$CachedActivitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get languageCode => $composableBuilder(
      column: $table.languageCode, builder: (column) => column);

  GeneratedColumn<String> get gameType =>
      $composableBuilder(column: $table.gameType, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => column);

  GeneratedColumn<int> get difficulty => $composableBuilder(
      column: $table.difficulty, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);
}

class $$CachedActivitiesTableTableManager extends RootTableManager<
    _$LocalDatabase,
    $CachedActivitiesTable,
    CachedActivity,
    $$CachedActivitiesTableFilterComposer,
    $$CachedActivitiesTableOrderingComposer,
    $$CachedActivitiesTableAnnotationComposer,
    $$CachedActivitiesTableCreateCompanionBuilder,
    $$CachedActivitiesTableUpdateCompanionBuilder,
    (
      CachedActivity,
      BaseReferences<_$LocalDatabase, $CachedActivitiesTable, CachedActivity>
    ),
    CachedActivity,
    PrefetchHooks Function()> {
  $$CachedActivitiesTableTableManager(
      _$LocalDatabase db, $CachedActivitiesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedActivitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedActivitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedActivitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> languageCode = const Value.absent(),
            Value<String> gameType = const Value.absent(),
            Value<String> payloadJson = const Value.absent(),
            Value<int> difficulty = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CachedActivitiesCompanion(
            id: id,
            languageCode: languageCode,
            gameType: gameType,
            payloadJson: payloadJson,
            difficulty: difficulty,
            sortOrder: sortOrder,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String languageCode,
            required String gameType,
            required String payloadJson,
            Value<int> difficulty = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CachedActivitiesCompanion.insert(
            id: id,
            languageCode: languageCode,
            gameType: gameType,
            payloadJson: payloadJson,
            difficulty: difficulty,
            sortOrder: sortOrder,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CachedActivitiesTable, CachedActivity>(table),
                    BaseReferences<_$LocalDatabase, $CachedActivitiesTable,
                        CachedActivity>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CachedActivitiesTableProcessedTableManager = ProcessedTableManager<
    _$LocalDatabase,
    $CachedActivitiesTable,
    CachedActivity,
    $$CachedActivitiesTableFilterComposer,
    $$CachedActivitiesTableOrderingComposer,
    $$CachedActivitiesTableAnnotationComposer,
    $$CachedActivitiesTableCreateCompanionBuilder,
    $$CachedActivitiesTableUpdateCompanionBuilder,
    (
      CachedActivity,
      BaseReferences<_$LocalDatabase, $CachedActivitiesTable, CachedActivity>
    ),
    CachedActivity,
    PrefetchHooks Function()>;
typedef $$LocalAttemptsQueueTableCreateCompanionBuilder
    = LocalAttemptsQueueCompanion Function({
  required String clientAttemptId,
  required String childId,
  required String activityId,
  required String gameType,
  required String languageCode,
  Value<String> userAnswer,
  Value<int> hintsUsed,
  Value<int> durationMs,
  Value<bool> completed,
  Value<bool> usedAlternativeMode,
  Value<bool?> selfCheckedCorrect,
  Value<double?> strokeCoverage,
  Value<bool> localIsCorrect,
  Value<int> localStars,
  Value<String> syncStatus,
  Value<int> retryCount,
  Value<String?> lastError,
  required DateTime attemptedAt,
  Value<DateTime?> syncedAt,
  Value<int> rowid,
});
typedef $$LocalAttemptsQueueTableUpdateCompanionBuilder
    = LocalAttemptsQueueCompanion Function({
  Value<String> clientAttemptId,
  Value<String> childId,
  Value<String> activityId,
  Value<String> gameType,
  Value<String> languageCode,
  Value<String> userAnswer,
  Value<int> hintsUsed,
  Value<int> durationMs,
  Value<bool> completed,
  Value<bool> usedAlternativeMode,
  Value<bool?> selfCheckedCorrect,
  Value<double?> strokeCoverage,
  Value<bool> localIsCorrect,
  Value<int> localStars,
  Value<String> syncStatus,
  Value<int> retryCount,
  Value<String?> lastError,
  Value<DateTime> attemptedAt,
  Value<DateTime?> syncedAt,
  Value<int> rowid,
});

class $$LocalAttemptsQueueTableFilterComposer
    extends Composer<_$LocalDatabase, $LocalAttemptsQueueTable> {
  $$LocalAttemptsQueueTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clientAttemptId => $composableBuilder(
      column: $table.clientAttemptId,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get childId => $composableBuilder(
      column: $table.childId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get activityId => $composableBuilder(
      column: $table.activityId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get gameType => $composableBuilder(
      column: $table.gameType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get languageCode => $composableBuilder(
      column: $table.languageCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get userAnswer => $composableBuilder(
      column: $table.userAnswer, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get hintsUsed => $composableBuilder(
      column: $table.hintsUsed, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get durationMs => $composableBuilder(
      column: $table.durationMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get completed => $composableBuilder(
      column: $table.completed, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get usedAlternativeMode => $composableBuilder(
      column: $table.usedAlternativeMode,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get selfCheckedCorrect => $composableBuilder(
      column: $table.selfCheckedCorrect,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get strokeCoverage => $composableBuilder(
      column: $table.strokeCoverage,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get localIsCorrect => $composableBuilder(
      column: $table.localIsCorrect,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get localStars => $composableBuilder(
      column: $table.localStars, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get attemptedAt => $composableBuilder(
      column: $table.attemptedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get syncedAt => $composableBuilder(
      column: $table.syncedAt, builder: (column) => ColumnFilters(column));
}

class $$LocalAttemptsQueueTableOrderingComposer
    extends Composer<_$LocalDatabase, $LocalAttemptsQueueTable> {
  $$LocalAttemptsQueueTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clientAttemptId => $composableBuilder(
      column: $table.clientAttemptId,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get childId => $composableBuilder(
      column: $table.childId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get activityId => $composableBuilder(
      column: $table.activityId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get gameType => $composableBuilder(
      column: $table.gameType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get languageCode => $composableBuilder(
      column: $table.languageCode,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get userAnswer => $composableBuilder(
      column: $table.userAnswer, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get hintsUsed => $composableBuilder(
      column: $table.hintsUsed, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get durationMs => $composableBuilder(
      column: $table.durationMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get completed => $composableBuilder(
      column: $table.completed, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get usedAlternativeMode => $composableBuilder(
      column: $table.usedAlternativeMode,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get selfCheckedCorrect => $composableBuilder(
      column: $table.selfCheckedCorrect,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get strokeCoverage => $composableBuilder(
      column: $table.strokeCoverage,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get localIsCorrect => $composableBuilder(
      column: $table.localIsCorrect,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get localStars => $composableBuilder(
      column: $table.localStars, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastError => $composableBuilder(
      column: $table.lastError, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get attemptedAt => $composableBuilder(
      column: $table.attemptedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get syncedAt => $composableBuilder(
      column: $table.syncedAt, builder: (column) => ColumnOrderings(column));
}

class $$LocalAttemptsQueueTableAnnotationComposer
    extends Composer<_$LocalDatabase, $LocalAttemptsQueueTable> {
  $$LocalAttemptsQueueTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clientAttemptId => $composableBuilder(
      column: $table.clientAttemptId, builder: (column) => column);

  GeneratedColumn<String> get childId =>
      $composableBuilder(column: $table.childId, builder: (column) => column);

  GeneratedColumn<String> get activityId => $composableBuilder(
      column: $table.activityId, builder: (column) => column);

  GeneratedColumn<String> get gameType =>
      $composableBuilder(column: $table.gameType, builder: (column) => column);

  GeneratedColumn<String> get languageCode => $composableBuilder(
      column: $table.languageCode, builder: (column) => column);

  GeneratedColumn<String> get userAnswer => $composableBuilder(
      column: $table.userAnswer, builder: (column) => column);

  GeneratedColumn<int> get hintsUsed =>
      $composableBuilder(column: $table.hintsUsed, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
      column: $table.durationMs, builder: (column) => column);

  GeneratedColumn<bool> get completed =>
      $composableBuilder(column: $table.completed, builder: (column) => column);

  GeneratedColumn<bool> get usedAlternativeMode => $composableBuilder(
      column: $table.usedAlternativeMode, builder: (column) => column);

  GeneratedColumn<bool> get selfCheckedCorrect => $composableBuilder(
      column: $table.selfCheckedCorrect, builder: (column) => column);

  GeneratedColumn<double> get strokeCoverage => $composableBuilder(
      column: $table.strokeCoverage, builder: (column) => column);

  GeneratedColumn<bool> get localIsCorrect => $composableBuilder(
      column: $table.localIsCorrect, builder: (column) => column);

  GeneratedColumn<int> get localStars => $composableBuilder(
      column: $table.localStars, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
      column: $table.syncStatus, builder: (column) => column);

  GeneratedColumn<int> get retryCount => $composableBuilder(
      column: $table.retryCount, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<DateTime> get attemptedAt => $composableBuilder(
      column: $table.attemptedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get syncedAt =>
      $composableBuilder(column: $table.syncedAt, builder: (column) => column);
}

class $$LocalAttemptsQueueTableTableManager extends RootTableManager<
    _$LocalDatabase,
    $LocalAttemptsQueueTable,
    LocalAttemptsQueueData,
    $$LocalAttemptsQueueTableFilterComposer,
    $$LocalAttemptsQueueTableOrderingComposer,
    $$LocalAttemptsQueueTableAnnotationComposer,
    $$LocalAttemptsQueueTableCreateCompanionBuilder,
    $$LocalAttemptsQueueTableUpdateCompanionBuilder,
    (
      LocalAttemptsQueueData,
      BaseReferences<_$LocalDatabase, $LocalAttemptsQueueTable,
          LocalAttemptsQueueData>
    ),
    LocalAttemptsQueueData,
    PrefetchHooks Function()> {
  $$LocalAttemptsQueueTableTableManager(
      _$LocalDatabase db, $LocalAttemptsQueueTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalAttemptsQueueTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalAttemptsQueueTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalAttemptsQueueTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> clientAttemptId = const Value.absent(),
            Value<String> childId = const Value.absent(),
            Value<String> activityId = const Value.absent(),
            Value<String> gameType = const Value.absent(),
            Value<String> languageCode = const Value.absent(),
            Value<String> userAnswer = const Value.absent(),
            Value<int> hintsUsed = const Value.absent(),
            Value<int> durationMs = const Value.absent(),
            Value<bool> completed = const Value.absent(),
            Value<bool> usedAlternativeMode = const Value.absent(),
            Value<bool?> selfCheckedCorrect = const Value.absent(),
            Value<double?> strokeCoverage = const Value.absent(),
            Value<bool> localIsCorrect = const Value.absent(),
            Value<int> localStars = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            Value<DateTime> attemptedAt = const Value.absent(),
            Value<DateTime?> syncedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalAttemptsQueueCompanion(
            clientAttemptId: clientAttemptId,
            childId: childId,
            activityId: activityId,
            gameType: gameType,
            languageCode: languageCode,
            userAnswer: userAnswer,
            hintsUsed: hintsUsed,
            durationMs: durationMs,
            completed: completed,
            usedAlternativeMode: usedAlternativeMode,
            selfCheckedCorrect: selfCheckedCorrect,
            strokeCoverage: strokeCoverage,
            localIsCorrect: localIsCorrect,
            localStars: localStars,
            syncStatus: syncStatus,
            retryCount: retryCount,
            lastError: lastError,
            attemptedAt: attemptedAt,
            syncedAt: syncedAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String clientAttemptId,
            required String childId,
            required String activityId,
            required String gameType,
            required String languageCode,
            Value<String> userAnswer = const Value.absent(),
            Value<int> hintsUsed = const Value.absent(),
            Value<int> durationMs = const Value.absent(),
            Value<bool> completed = const Value.absent(),
            Value<bool> usedAlternativeMode = const Value.absent(),
            Value<bool?> selfCheckedCorrect = const Value.absent(),
            Value<double?> strokeCoverage = const Value.absent(),
            Value<bool> localIsCorrect = const Value.absent(),
            Value<int> localStars = const Value.absent(),
            Value<String> syncStatus = const Value.absent(),
            Value<int> retryCount = const Value.absent(),
            Value<String?> lastError = const Value.absent(),
            required DateTime attemptedAt,
            Value<DateTime?> syncedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LocalAttemptsQueueCompanion.insert(
            clientAttemptId: clientAttemptId,
            childId: childId,
            activityId: activityId,
            gameType: gameType,
            languageCode: languageCode,
            userAnswer: userAnswer,
            hintsUsed: hintsUsed,
            durationMs: durationMs,
            completed: completed,
            usedAlternativeMode: usedAlternativeMode,
            selfCheckedCorrect: selfCheckedCorrect,
            strokeCoverage: strokeCoverage,
            localIsCorrect: localIsCorrect,
            localStars: localStars,
            syncStatus: syncStatus,
            retryCount: retryCount,
            lastError: lastError,
            attemptedAt: attemptedAt,
            syncedAt: syncedAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$LocalAttemptsQueueTable,
                        LocalAttemptsQueueData>(table),
                    BaseReferences<_$LocalDatabase, $LocalAttemptsQueueTable,
                        LocalAttemptsQueueData>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LocalAttemptsQueueTableProcessedTableManager = ProcessedTableManager<
    _$LocalDatabase,
    $LocalAttemptsQueueTable,
    LocalAttemptsQueueData,
    $$LocalAttemptsQueueTableFilterComposer,
    $$LocalAttemptsQueueTableOrderingComposer,
    $$LocalAttemptsQueueTableAnnotationComposer,
    $$LocalAttemptsQueueTableCreateCompanionBuilder,
    $$LocalAttemptsQueueTableUpdateCompanionBuilder,
    (
      LocalAttemptsQueueData,
      BaseReferences<_$LocalDatabase, $LocalAttemptsQueueTable,
          LocalAttemptsQueueData>
    ),
    LocalAttemptsQueueData,
    PrefetchHooks Function()>;
typedef $$CachedMetadataTableCreateCompanionBuilder = CachedMetadataCompanion
    Function({
  required String key,
  required String valueJson,
  Value<int> rowid,
});
typedef $$CachedMetadataTableUpdateCompanionBuilder = CachedMetadataCompanion
    Function({
  Value<String> key,
  Value<String> valueJson,
  Value<int> rowid,
});

class $$CachedMetadataTableFilterComposer
    extends Composer<_$LocalDatabase, $CachedMetadataTable> {
  $$CachedMetadataTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get valueJson => $composableBuilder(
      column: $table.valueJson, builder: (column) => ColumnFilters(column));
}

class $$CachedMetadataTableOrderingComposer
    extends Composer<_$LocalDatabase, $CachedMetadataTable> {
  $$CachedMetadataTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get valueJson => $composableBuilder(
      column: $table.valueJson, builder: (column) => ColumnOrderings(column));
}

class $$CachedMetadataTableAnnotationComposer
    extends Composer<_$LocalDatabase, $CachedMetadataTable> {
  $$CachedMetadataTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get valueJson =>
      $composableBuilder(column: $table.valueJson, builder: (column) => column);
}

class $$CachedMetadataTableTableManager extends RootTableManager<
    _$LocalDatabase,
    $CachedMetadataTable,
    CachedMetadataData,
    $$CachedMetadataTableFilterComposer,
    $$CachedMetadataTableOrderingComposer,
    $$CachedMetadataTableAnnotationComposer,
    $$CachedMetadataTableCreateCompanionBuilder,
    $$CachedMetadataTableUpdateCompanionBuilder,
    (
      CachedMetadataData,
      BaseReferences<_$LocalDatabase, $CachedMetadataTable, CachedMetadataData>
    ),
    CachedMetadataData,
    PrefetchHooks Function()> {
  $$CachedMetadataTableTableManager(
      _$LocalDatabase db, $CachedMetadataTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedMetadataTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedMetadataTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedMetadataTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> valueJson = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CachedMetadataCompanion(
            key: key,
            valueJson: valueJson,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String key,
            required String valueJson,
            Value<int> rowid = const Value.absent(),
          }) =>
              CachedMetadataCompanion.insert(
            key: key,
            valueJson: valueJson,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CachedMetadataTable, CachedMetadataData>(
                        table),
                    BaseReferences<_$LocalDatabase, $CachedMetadataTable,
                        CachedMetadataData>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CachedMetadataTableProcessedTableManager = ProcessedTableManager<
    _$LocalDatabase,
    $CachedMetadataTable,
    CachedMetadataData,
    $$CachedMetadataTableFilterComposer,
    $$CachedMetadataTableOrderingComposer,
    $$CachedMetadataTableAnnotationComposer,
    $$CachedMetadataTableCreateCompanionBuilder,
    $$CachedMetadataTableUpdateCompanionBuilder,
    (
      CachedMetadataData,
      BaseReferences<_$LocalDatabase, $CachedMetadataTable, CachedMetadataData>
    ),
    CachedMetadataData,
    PrefetchHooks Function()>;

class $LocalDatabaseManager {
  final _$LocalDatabase _db;
  $LocalDatabaseManager(this._db);
  $$CachedActivitiesTableTableManager get cachedActivities =>
      $$CachedActivitiesTableTableManager(_db, _db.cachedActivities);
  $$LocalAttemptsQueueTableTableManager get localAttemptsQueue =>
      $$LocalAttemptsQueueTableTableManager(_db, _db.localAttemptsQueue);
  $$CachedMetadataTableTableManager get cachedMetadata =>
      $$CachedMetadataTableTableManager(_db, _db.cachedMetadata);
}
