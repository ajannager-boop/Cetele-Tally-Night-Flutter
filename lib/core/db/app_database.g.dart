// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $PlayersTable extends Players with TableInfo<$PlayersTable, Player> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlayersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _firstNameMeta =
      const VerificationMeta('firstName');
  @override
  late final GeneratedColumn<String> firstName = GeneratedColumn<String>(
      'first_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _lastNameMeta =
      const VerificationMeta('lastName');
  @override
  late final GeneratedColumn<String> lastName = GeneratedColumn<String>(
      'last_name', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  static const VerificationMeta _colorIndexMeta =
      const VerificationMeta('colorIndex');
  @override
  late final GeneratedColumn<int> colorIndex = GeneratedColumn<int>(
      'color_index', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _archivedMeta =
      const VerificationMeta('archived');
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
      'archived', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("archived" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _linkedUidMeta =
      const VerificationMeta('linkedUid');
  @override
  late final GeneratedColumn<String> linkedUid = GeneratedColumn<String>(
      'linked_uid', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _linkedUsernameMeta =
      const VerificationMeta('linkedUsername');
  @override
  late final GeneratedColumn<String> linkedUsername = GeneratedColumn<String>(
      'linked_username', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _linkedCodeMeta =
      const VerificationMeta('linkedCode');
  @override
  late final GeneratedColumn<String> linkedCode = GeneratedColumn<String>(
      'linked_code', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        firstName,
        lastName,
        colorIndex,
        createdAt,
        archived,
        linkedUid,
        linkedUsername,
        linkedCode
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'players';
  @override
  VerificationContext validateIntegrity(Insertable<Player> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('first_name')) {
      context.handle(_firstNameMeta,
          firstName.isAcceptableOrUnknown(data['first_name']!, _firstNameMeta));
    } else if (isInserting) {
      context.missing(_firstNameMeta);
    }
    if (data.containsKey('last_name')) {
      context.handle(_lastNameMeta,
          lastName.isAcceptableOrUnknown(data['last_name']!, _lastNameMeta));
    }
    if (data.containsKey('color_index')) {
      context.handle(
          _colorIndexMeta,
          colorIndex.isAcceptableOrUnknown(
              data['color_index']!, _colorIndexMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('archived')) {
      context.handle(_archivedMeta,
          archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta));
    }
    if (data.containsKey('linked_uid')) {
      context.handle(_linkedUidMeta,
          linkedUid.isAcceptableOrUnknown(data['linked_uid']!, _linkedUidMeta));
    }
    if (data.containsKey('linked_username')) {
      context.handle(
          _linkedUsernameMeta,
          linkedUsername.isAcceptableOrUnknown(
              data['linked_username']!, _linkedUsernameMeta));
    }
    if (data.containsKey('linked_code')) {
      context.handle(
          _linkedCodeMeta,
          linkedCode.isAcceptableOrUnknown(
              data['linked_code']!, _linkedCodeMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Player map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Player(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      firstName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}first_name'])!,
      lastName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_name'])!,
      colorIndex: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}color_index'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      archived: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}archived'])!,
      linkedUid: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}linked_uid']),
      linkedUsername: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}linked_username']),
      linkedCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}linked_code']),
    );
  }

  @override
  $PlayersTable createAlias(String alias) {
    return $PlayersTable(attachedDatabase, alias);
  }
}

class Player extends DataClass implements Insertable<Player> {
  final int id;
  final String firstName;
  final String lastName;
  final int colorIndex;
  final int createdAt;
  final bool archived;
  final String? linkedUid;
  final String? linkedUsername;
  final String? linkedCode;
  const Player(
      {required this.id,
      required this.firstName,
      required this.lastName,
      required this.colorIndex,
      required this.createdAt,
      required this.archived,
      this.linkedUid,
      this.linkedUsername,
      this.linkedCode});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['first_name'] = Variable<String>(firstName);
    map['last_name'] = Variable<String>(lastName);
    map['color_index'] = Variable<int>(colorIndex);
    map['created_at'] = Variable<int>(createdAt);
    map['archived'] = Variable<bool>(archived);
    if (!nullToAbsent || linkedUid != null) {
      map['linked_uid'] = Variable<String>(linkedUid);
    }
    if (!nullToAbsent || linkedUsername != null) {
      map['linked_username'] = Variable<String>(linkedUsername);
    }
    if (!nullToAbsent || linkedCode != null) {
      map['linked_code'] = Variable<String>(linkedCode);
    }
    return map;
  }

  PlayersCompanion toCompanion(bool nullToAbsent) {
    return PlayersCompanion(
      id: Value(id),
      firstName: Value(firstName),
      lastName: Value(lastName),
      colorIndex: Value(colorIndex),
      createdAt: Value(createdAt),
      archived: Value(archived),
      linkedUid: linkedUid == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedUid),
      linkedUsername: linkedUsername == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedUsername),
      linkedCode: linkedCode == null && nullToAbsent
          ? const Value.absent()
          : Value(linkedCode),
    );
  }

  factory Player.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Player(
      id: serializer.fromJson<int>(json['id']),
      firstName: serializer.fromJson<String>(json['firstName']),
      lastName: serializer.fromJson<String>(json['lastName']),
      colorIndex: serializer.fromJson<int>(json['colorIndex']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      archived: serializer.fromJson<bool>(json['archived']),
      linkedUid: serializer.fromJson<String?>(json['linkedUid']),
      linkedUsername: serializer.fromJson<String?>(json['linkedUsername']),
      linkedCode: serializer.fromJson<String?>(json['linkedCode']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'firstName': serializer.toJson<String>(firstName),
      'lastName': serializer.toJson<String>(lastName),
      'colorIndex': serializer.toJson<int>(colorIndex),
      'createdAt': serializer.toJson<int>(createdAt),
      'archived': serializer.toJson<bool>(archived),
      'linkedUid': serializer.toJson<String?>(linkedUid),
      'linkedUsername': serializer.toJson<String?>(linkedUsername),
      'linkedCode': serializer.toJson<String?>(linkedCode),
    };
  }

  Player copyWith(
          {int? id,
          String? firstName,
          String? lastName,
          int? colorIndex,
          int? createdAt,
          bool? archived,
          Value<String?> linkedUid = const Value.absent(),
          Value<String?> linkedUsername = const Value.absent(),
          Value<String?> linkedCode = const Value.absent()}) =>
      Player(
        id: id ?? this.id,
        firstName: firstName ?? this.firstName,
        lastName: lastName ?? this.lastName,
        colorIndex: colorIndex ?? this.colorIndex,
        createdAt: createdAt ?? this.createdAt,
        archived: archived ?? this.archived,
        linkedUid: linkedUid.present ? linkedUid.value : this.linkedUid,
        linkedUsername:
            linkedUsername.present ? linkedUsername.value : this.linkedUsername,
        linkedCode: linkedCode.present ? linkedCode.value : this.linkedCode,
      );
  Player copyWithCompanion(PlayersCompanion data) {
    return Player(
      id: data.id.present ? data.id.value : this.id,
      firstName: data.firstName.present ? data.firstName.value : this.firstName,
      lastName: data.lastName.present ? data.lastName.value : this.lastName,
      colorIndex:
          data.colorIndex.present ? data.colorIndex.value : this.colorIndex,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      archived: data.archived.present ? data.archived.value : this.archived,
      linkedUid: data.linkedUid.present ? data.linkedUid.value : this.linkedUid,
      linkedUsername: data.linkedUsername.present
          ? data.linkedUsername.value
          : this.linkedUsername,
      linkedCode:
          data.linkedCode.present ? data.linkedCode.value : this.linkedCode,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Player(')
          ..write('id: $id, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('colorIndex: $colorIndex, ')
          ..write('createdAt: $createdAt, ')
          ..write('archived: $archived, ')
          ..write('linkedUid: $linkedUid, ')
          ..write('linkedUsername: $linkedUsername, ')
          ..write('linkedCode: $linkedCode')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, firstName, lastName, colorIndex,
      createdAt, archived, linkedUid, linkedUsername, linkedCode);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Player &&
          other.id == this.id &&
          other.firstName == this.firstName &&
          other.lastName == this.lastName &&
          other.colorIndex == this.colorIndex &&
          other.createdAt == this.createdAt &&
          other.archived == this.archived &&
          other.linkedUid == this.linkedUid &&
          other.linkedUsername == this.linkedUsername &&
          other.linkedCode == this.linkedCode);
}

class PlayersCompanion extends UpdateCompanion<Player> {
  final Value<int> id;
  final Value<String> firstName;
  final Value<String> lastName;
  final Value<int> colorIndex;
  final Value<int> createdAt;
  final Value<bool> archived;
  final Value<String?> linkedUid;
  final Value<String?> linkedUsername;
  final Value<String?> linkedCode;
  const PlayersCompanion({
    this.id = const Value.absent(),
    this.firstName = const Value.absent(),
    this.lastName = const Value.absent(),
    this.colorIndex = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.archived = const Value.absent(),
    this.linkedUid = const Value.absent(),
    this.linkedUsername = const Value.absent(),
    this.linkedCode = const Value.absent(),
  });
  PlayersCompanion.insert({
    this.id = const Value.absent(),
    required String firstName,
    this.lastName = const Value.absent(),
    this.colorIndex = const Value.absent(),
    required int createdAt,
    this.archived = const Value.absent(),
    this.linkedUid = const Value.absent(),
    this.linkedUsername = const Value.absent(),
    this.linkedCode = const Value.absent(),
  })  : firstName = Value(firstName),
        createdAt = Value(createdAt);
  static Insertable<Player> custom({
    Expression<int>? id,
    Expression<String>? firstName,
    Expression<String>? lastName,
    Expression<int>? colorIndex,
    Expression<int>? createdAt,
    Expression<bool>? archived,
    Expression<String>? linkedUid,
    Expression<String>? linkedUsername,
    Expression<String>? linkedCode,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (firstName != null) 'first_name': firstName,
      if (lastName != null) 'last_name': lastName,
      if (colorIndex != null) 'color_index': colorIndex,
      if (createdAt != null) 'created_at': createdAt,
      if (archived != null) 'archived': archived,
      if (linkedUid != null) 'linked_uid': linkedUid,
      if (linkedUsername != null) 'linked_username': linkedUsername,
      if (linkedCode != null) 'linked_code': linkedCode,
    });
  }

  PlayersCompanion copyWith(
      {Value<int>? id,
      Value<String>? firstName,
      Value<String>? lastName,
      Value<int>? colorIndex,
      Value<int>? createdAt,
      Value<bool>? archived,
      Value<String?>? linkedUid,
      Value<String?>? linkedUsername,
      Value<String?>? linkedCode}) {
    return PlayersCompanion(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      colorIndex: colorIndex ?? this.colorIndex,
      createdAt: createdAt ?? this.createdAt,
      archived: archived ?? this.archived,
      linkedUid: linkedUid ?? this.linkedUid,
      linkedUsername: linkedUsername ?? this.linkedUsername,
      linkedCode: linkedCode ?? this.linkedCode,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (firstName.present) {
      map['first_name'] = Variable<String>(firstName.value);
    }
    if (lastName.present) {
      map['last_name'] = Variable<String>(lastName.value);
    }
    if (colorIndex.present) {
      map['color_index'] = Variable<int>(colorIndex.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (linkedUid.present) {
      map['linked_uid'] = Variable<String>(linkedUid.value);
    }
    if (linkedUsername.present) {
      map['linked_username'] = Variable<String>(linkedUsername.value);
    }
    if (linkedCode.present) {
      map['linked_code'] = Variable<String>(linkedCode.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlayersCompanion(')
          ..write('id: $id, ')
          ..write('firstName: $firstName, ')
          ..write('lastName: $lastName, ')
          ..write('colorIndex: $colorIndex, ')
          ..write('createdAt: $createdAt, ')
          ..write('archived: $archived, ')
          ..write('linkedUid: $linkedUid, ')
          ..write('linkedUsername: $linkedUsername, ')
          ..write('linkedCode: $linkedCode')
          ..write(')'))
        .toString();
  }
}

class $GameSessionsTable extends GameSessions
    with TableInfo<$GameSessionsTable, GameSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GameSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _gameTypeMeta =
      const VerificationMeta('gameType');
  @override
  late final GeneratedColumn<String> gameType = GeneratedColumn<String>(
      'game_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _configJsonMeta =
      const VerificationMeta('configJson');
  @override
  late final GeneratedColumn<String> configJson = GeneratedColumn<String>(
      'config_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('{}'));
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('ACTIVE'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _finishedAtMeta =
      const VerificationMeta('finishedAt');
  @override
  late final GeneratedColumn<int> finishedAt = GeneratedColumn<int>(
      'finished_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _sharingEnabledMeta =
      const VerificationMeta('sharingEnabled');
  @override
  late final GeneratedColumn<bool> sharingEnabled = GeneratedColumn<bool>(
      'sharing_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("sharing_enabled" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _sharedOwnerUidMeta =
      const VerificationMeta('sharedOwnerUid');
  @override
  late final GeneratedColumn<String> sharedOwnerUid = GeneratedColumn<String>(
      'shared_owner_uid', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        gameType,
        configJson,
        status,
        createdAt,
        finishedAt,
        sharingEnabled,
        sharedOwnerUid
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'game_sessions';
  @override
  VerificationContext validateIntegrity(Insertable<GameSession> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('game_type')) {
      context.handle(_gameTypeMeta,
          gameType.isAcceptableOrUnknown(data['game_type']!, _gameTypeMeta));
    } else if (isInserting) {
      context.missing(_gameTypeMeta);
    }
    if (data.containsKey('config_json')) {
      context.handle(
          _configJsonMeta,
          configJson.isAcceptableOrUnknown(
              data['config_json']!, _configJsonMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('finished_at')) {
      context.handle(
          _finishedAtMeta,
          finishedAt.isAcceptableOrUnknown(
              data['finished_at']!, _finishedAtMeta));
    }
    if (data.containsKey('sharing_enabled')) {
      context.handle(
          _sharingEnabledMeta,
          sharingEnabled.isAcceptableOrUnknown(
              data['sharing_enabled']!, _sharingEnabledMeta));
    }
    if (data.containsKey('shared_owner_uid')) {
      context.handle(
          _sharedOwnerUidMeta,
          sharedOwnerUid.isAcceptableOrUnknown(
              data['shared_owner_uid']!, _sharedOwnerUidMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GameSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GameSession(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      gameType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}game_type'])!,
      configJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}config_json'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      finishedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}finished_at']),
      sharingEnabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}sharing_enabled'])!,
      sharedOwnerUid: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}shared_owner_uid']),
    );
  }

  @override
  $GameSessionsTable createAlias(String alias) {
    return $GameSessionsTable(attachedDatabase, alias);
  }
}

class GameSession extends DataClass implements Insertable<GameSession> {
  final int id;
  final String gameType;
  final String configJson;
  final String status;
  final int createdAt;
  final int? finishedAt;

  /// Paylaşım/etiketleme (şartname v2 §5): bağlı oyuncu varsa kurulumda
  /// varsayılan açık; sahip kapatabilir. [sharedOwnerUid] aynayı yazan
  /// hesabı kilitler; çıkış yapılırsa paylaşım duraklatılır (§5.4).
  final bool sharingEnabled;
  final String? sharedOwnerUid;
  const GameSession(
      {required this.id,
      required this.gameType,
      required this.configJson,
      required this.status,
      required this.createdAt,
      this.finishedAt,
      required this.sharingEnabled,
      this.sharedOwnerUid});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['game_type'] = Variable<String>(gameType);
    map['config_json'] = Variable<String>(configJson);
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<int>(createdAt);
    if (!nullToAbsent || finishedAt != null) {
      map['finished_at'] = Variable<int>(finishedAt);
    }
    map['sharing_enabled'] = Variable<bool>(sharingEnabled);
    if (!nullToAbsent || sharedOwnerUid != null) {
      map['shared_owner_uid'] = Variable<String>(sharedOwnerUid);
    }
    return map;
  }

  GameSessionsCompanion toCompanion(bool nullToAbsent) {
    return GameSessionsCompanion(
      id: Value(id),
      gameType: Value(gameType),
      configJson: Value(configJson),
      status: Value(status),
      createdAt: Value(createdAt),
      finishedAt: finishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(finishedAt),
      sharingEnabled: Value(sharingEnabled),
      sharedOwnerUid: sharedOwnerUid == null && nullToAbsent
          ? const Value.absent()
          : Value(sharedOwnerUid),
    );
  }

  factory GameSession.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GameSession(
      id: serializer.fromJson<int>(json['id']),
      gameType: serializer.fromJson<String>(json['gameType']),
      configJson: serializer.fromJson<String>(json['configJson']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      finishedAt: serializer.fromJson<int?>(json['finishedAt']),
      sharingEnabled: serializer.fromJson<bool>(json['sharingEnabled']),
      sharedOwnerUid: serializer.fromJson<String?>(json['sharedOwnerUid']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'gameType': serializer.toJson<String>(gameType),
      'configJson': serializer.toJson<String>(configJson),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<int>(createdAt),
      'finishedAt': serializer.toJson<int?>(finishedAt),
      'sharingEnabled': serializer.toJson<bool>(sharingEnabled),
      'sharedOwnerUid': serializer.toJson<String?>(sharedOwnerUid),
    };
  }

  GameSession copyWith(
          {int? id,
          String? gameType,
          String? configJson,
          String? status,
          int? createdAt,
          Value<int?> finishedAt = const Value.absent(),
          bool? sharingEnabled,
          Value<String?> sharedOwnerUid = const Value.absent()}) =>
      GameSession(
        id: id ?? this.id,
        gameType: gameType ?? this.gameType,
        configJson: configJson ?? this.configJson,
        status: status ?? this.status,
        createdAt: createdAt ?? this.createdAt,
        finishedAt: finishedAt.present ? finishedAt.value : this.finishedAt,
        sharingEnabled: sharingEnabled ?? this.sharingEnabled,
        sharedOwnerUid:
            sharedOwnerUid.present ? sharedOwnerUid.value : this.sharedOwnerUid,
      );
  GameSession copyWithCompanion(GameSessionsCompanion data) {
    return GameSession(
      id: data.id.present ? data.id.value : this.id,
      gameType: data.gameType.present ? data.gameType.value : this.gameType,
      configJson:
          data.configJson.present ? data.configJson.value : this.configJson,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      finishedAt:
          data.finishedAt.present ? data.finishedAt.value : this.finishedAt,
      sharingEnabled: data.sharingEnabled.present
          ? data.sharingEnabled.value
          : this.sharingEnabled,
      sharedOwnerUid: data.sharedOwnerUid.present
          ? data.sharedOwnerUid.value
          : this.sharedOwnerUid,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GameSession(')
          ..write('id: $id, ')
          ..write('gameType: $gameType, ')
          ..write('configJson: $configJson, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('sharingEnabled: $sharingEnabled, ')
          ..write('sharedOwnerUid: $sharedOwnerUid')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, gameType, configJson, status, createdAt,
      finishedAt, sharingEnabled, sharedOwnerUid);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GameSession &&
          other.id == this.id &&
          other.gameType == this.gameType &&
          other.configJson == this.configJson &&
          other.status == this.status &&
          other.createdAt == this.createdAt &&
          other.finishedAt == this.finishedAt &&
          other.sharingEnabled == this.sharingEnabled &&
          other.sharedOwnerUid == this.sharedOwnerUid);
}

class GameSessionsCompanion extends UpdateCompanion<GameSession> {
  final Value<int> id;
  final Value<String> gameType;
  final Value<String> configJson;
  final Value<String> status;
  final Value<int> createdAt;
  final Value<int?> finishedAt;
  final Value<bool> sharingEnabled;
  final Value<String?> sharedOwnerUid;
  const GameSessionsCompanion({
    this.id = const Value.absent(),
    this.gameType = const Value.absent(),
    this.configJson = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.sharingEnabled = const Value.absent(),
    this.sharedOwnerUid = const Value.absent(),
  });
  GameSessionsCompanion.insert({
    this.id = const Value.absent(),
    required String gameType,
    this.configJson = const Value.absent(),
    this.status = const Value.absent(),
    required int createdAt,
    this.finishedAt = const Value.absent(),
    this.sharingEnabled = const Value.absent(),
    this.sharedOwnerUid = const Value.absent(),
  })  : gameType = Value(gameType),
        createdAt = Value(createdAt);
  static Insertable<GameSession> custom({
    Expression<int>? id,
    Expression<String>? gameType,
    Expression<String>? configJson,
    Expression<String>? status,
    Expression<int>? createdAt,
    Expression<int>? finishedAt,
    Expression<bool>? sharingEnabled,
    Expression<String>? sharedOwnerUid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (gameType != null) 'game_type': gameType,
      if (configJson != null) 'config_json': configJson,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (sharingEnabled != null) 'sharing_enabled': sharingEnabled,
      if (sharedOwnerUid != null) 'shared_owner_uid': sharedOwnerUid,
    });
  }

  GameSessionsCompanion copyWith(
      {Value<int>? id,
      Value<String>? gameType,
      Value<String>? configJson,
      Value<String>? status,
      Value<int>? createdAt,
      Value<int?>? finishedAt,
      Value<bool>? sharingEnabled,
      Value<String?>? sharedOwnerUid}) {
    return GameSessionsCompanion(
      id: id ?? this.id,
      gameType: gameType ?? this.gameType,
      configJson: configJson ?? this.configJson,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      finishedAt: finishedAt ?? this.finishedAt,
      sharingEnabled: sharingEnabled ?? this.sharingEnabled,
      sharedOwnerUid: sharedOwnerUid ?? this.sharedOwnerUid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (gameType.present) {
      map['game_type'] = Variable<String>(gameType.value);
    }
    if (configJson.present) {
      map['config_json'] = Variable<String>(configJson.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<int>(finishedAt.value);
    }
    if (sharingEnabled.present) {
      map['sharing_enabled'] = Variable<bool>(sharingEnabled.value);
    }
    if (sharedOwnerUid.present) {
      map['shared_owner_uid'] = Variable<String>(sharedOwnerUid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GameSessionsCompanion(')
          ..write('id: $id, ')
          ..write('gameType: $gameType, ')
          ..write('configJson: $configJson, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('sharingEnabled: $sharingEnabled, ')
          ..write('sharedOwnerUid: $sharedOwnerUid')
          ..write(')'))
        .toString();
  }
}

class $SessionPlayersTable extends SessionPlayers
    with TableInfo<$SessionPlayersTable, SessionPlayer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionPlayersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _sessionIdMeta =
      const VerificationMeta('sessionId');
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
      'session_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES game_sessions (id) ON DELETE CASCADE'));
  static const VerificationMeta _playerIdMeta =
      const VerificationMeta('playerId');
  @override
  late final GeneratedColumn<int> playerId = GeneratedColumn<int>(
      'player_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES players (id) ON DELETE CASCADE'));
  static const VerificationMeta _seatOrderMeta =
      const VerificationMeta('seatOrder');
  @override
  late final GeneratedColumn<int> seatOrder = GeneratedColumn<int>(
      'seat_order', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _teamIndexMeta =
      const VerificationMeta('teamIndex');
  @override
  late final GeneratedColumn<int> teamIndex = GeneratedColumn<int>(
      'team_index', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, sessionId, playerId, seatOrder, teamIndex];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'session_players';
  @override
  VerificationContext validateIntegrity(Insertable<SessionPlayer> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(_sessionIdMeta,
          sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta));
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('player_id')) {
      context.handle(_playerIdMeta,
          playerId.isAcceptableOrUnknown(data['player_id']!, _playerIdMeta));
    } else if (isInserting) {
      context.missing(_playerIdMeta);
    }
    if (data.containsKey('seat_order')) {
      context.handle(_seatOrderMeta,
          seatOrder.isAcceptableOrUnknown(data['seat_order']!, _seatOrderMeta));
    } else if (isInserting) {
      context.missing(_seatOrderMeta);
    }
    if (data.containsKey('team_index')) {
      context.handle(_teamIndexMeta,
          teamIndex.isAcceptableOrUnknown(data['team_index']!, _teamIndexMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {sessionId, playerId},
      ];
  @override
  SessionPlayer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionPlayer(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      sessionId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}session_id'])!,
      playerId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}player_id'])!,
      seatOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}seat_order'])!,
      teamIndex: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}team_index']),
    );
  }

  @override
  $SessionPlayersTable createAlias(String alias) {
    return $SessionPlayersTable(attachedDatabase, alias);
  }
}

class SessionPlayer extends DataClass implements Insertable<SessionPlayer> {
  final int id;
  final int sessionId;
  final int playerId;
  final int seatOrder;
  final int? teamIndex;
  const SessionPlayer(
      {required this.id,
      required this.sessionId,
      required this.playerId,
      required this.seatOrder,
      this.teamIndex});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<int>(sessionId);
    map['player_id'] = Variable<int>(playerId);
    map['seat_order'] = Variable<int>(seatOrder);
    if (!nullToAbsent || teamIndex != null) {
      map['team_index'] = Variable<int>(teamIndex);
    }
    return map;
  }

  SessionPlayersCompanion toCompanion(bool nullToAbsent) {
    return SessionPlayersCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      playerId: Value(playerId),
      seatOrder: Value(seatOrder),
      teamIndex: teamIndex == null && nullToAbsent
          ? const Value.absent()
          : Value(teamIndex),
    );
  }

  factory SessionPlayer.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionPlayer(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<int>(json['sessionId']),
      playerId: serializer.fromJson<int>(json['playerId']),
      seatOrder: serializer.fromJson<int>(json['seatOrder']),
      teamIndex: serializer.fromJson<int?>(json['teamIndex']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<int>(sessionId),
      'playerId': serializer.toJson<int>(playerId),
      'seatOrder': serializer.toJson<int>(seatOrder),
      'teamIndex': serializer.toJson<int?>(teamIndex),
    };
  }

  SessionPlayer copyWith(
          {int? id,
          int? sessionId,
          int? playerId,
          int? seatOrder,
          Value<int?> teamIndex = const Value.absent()}) =>
      SessionPlayer(
        id: id ?? this.id,
        sessionId: sessionId ?? this.sessionId,
        playerId: playerId ?? this.playerId,
        seatOrder: seatOrder ?? this.seatOrder,
        teamIndex: teamIndex.present ? teamIndex.value : this.teamIndex,
      );
  SessionPlayer copyWithCompanion(SessionPlayersCompanion data) {
    return SessionPlayer(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      playerId: data.playerId.present ? data.playerId.value : this.playerId,
      seatOrder: data.seatOrder.present ? data.seatOrder.value : this.seatOrder,
      teamIndex: data.teamIndex.present ? data.teamIndex.value : this.teamIndex,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionPlayer(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('playerId: $playerId, ')
          ..write('seatOrder: $seatOrder, ')
          ..write('teamIndex: $teamIndex')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, sessionId, playerId, seatOrder, teamIndex);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionPlayer &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.playerId == this.playerId &&
          other.seatOrder == this.seatOrder &&
          other.teamIndex == this.teamIndex);
}

class SessionPlayersCompanion extends UpdateCompanion<SessionPlayer> {
  final Value<int> id;
  final Value<int> sessionId;
  final Value<int> playerId;
  final Value<int> seatOrder;
  final Value<int?> teamIndex;
  const SessionPlayersCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.playerId = const Value.absent(),
    this.seatOrder = const Value.absent(),
    this.teamIndex = const Value.absent(),
  });
  SessionPlayersCompanion.insert({
    this.id = const Value.absent(),
    required int sessionId,
    required int playerId,
    required int seatOrder,
    this.teamIndex = const Value.absent(),
  })  : sessionId = Value(sessionId),
        playerId = Value(playerId),
        seatOrder = Value(seatOrder);
  static Insertable<SessionPlayer> custom({
    Expression<int>? id,
    Expression<int>? sessionId,
    Expression<int>? playerId,
    Expression<int>? seatOrder,
    Expression<int>? teamIndex,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (playerId != null) 'player_id': playerId,
      if (seatOrder != null) 'seat_order': seatOrder,
      if (teamIndex != null) 'team_index': teamIndex,
    });
  }

  SessionPlayersCompanion copyWith(
      {Value<int>? id,
      Value<int>? sessionId,
      Value<int>? playerId,
      Value<int>? seatOrder,
      Value<int?>? teamIndex}) {
    return SessionPlayersCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      playerId: playerId ?? this.playerId,
      seatOrder: seatOrder ?? this.seatOrder,
      teamIndex: teamIndex ?? this.teamIndex,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (playerId.present) {
      map['player_id'] = Variable<int>(playerId.value);
    }
    if (seatOrder.present) {
      map['seat_order'] = Variable<int>(seatOrder.value);
    }
    if (teamIndex.present) {
      map['team_index'] = Variable<int>(teamIndex.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionPlayersCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('playerId: $playerId, ')
          ..write('seatOrder: $seatOrder, ')
          ..write('teamIndex: $teamIndex')
          ..write(')'))
        .toString();
  }
}

class $RoundsTable extends Rounds with TableInfo<$RoundsTable, Round> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoundsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _sessionIdMeta =
      const VerificationMeta('sessionId');
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
      'session_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES game_sessions (id) ON DELETE CASCADE'));
  static const VerificationMeta _roundIndexMeta =
      const VerificationMeta('roundIndex');
  @override
  late final GeneratedColumn<int> roundIndex = GeneratedColumn<int>(
      'round_index', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _metaJsonMeta =
      const VerificationMeta('metaJson');
  @override
  late final GeneratedColumn<String> metaJson = GeneratedColumn<String>(
      'meta_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('{}'));
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, sessionId, roundIndex, metaJson, note, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'rounds';
  @override
  VerificationContext validateIntegrity(Insertable<Round> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(_sessionIdMeta,
          sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta));
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('round_index')) {
      context.handle(
          _roundIndexMeta,
          roundIndex.isAcceptableOrUnknown(
              data['round_index']!, _roundIndexMeta));
    } else if (isInserting) {
      context.missing(_roundIndexMeta);
    }
    if (data.containsKey('meta_json')) {
      context.handle(_metaJsonMeta,
          metaJson.isAcceptableOrUnknown(data['meta_json']!, _metaJsonMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Round map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Round(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      sessionId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}session_id'])!,
      roundIndex: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}round_index'])!,
      metaJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}meta_json'])!,
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $RoundsTable createAlias(String alias) {
    return $RoundsTable(attachedDatabase, alias);
  }
}

class Round extends DataClass implements Insertable<Round> {
  final int id;
  final int sessionId;
  final int roundIndex;
  final String metaJson;
  final String? note;
  final int createdAt;
  const Round(
      {required this.id,
      required this.sessionId,
      required this.roundIndex,
      required this.metaJson,
      this.note,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<int>(sessionId);
    map['round_index'] = Variable<int>(roundIndex);
    map['meta_json'] = Variable<String>(metaJson);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  RoundsCompanion toCompanion(bool nullToAbsent) {
    return RoundsCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      roundIndex: Value(roundIndex),
      metaJson: Value(metaJson),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
    );
  }

  factory Round.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Round(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<int>(json['sessionId']),
      roundIndex: serializer.fromJson<int>(json['roundIndex']),
      metaJson: serializer.fromJson<String>(json['metaJson']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<int>(sessionId),
      'roundIndex': serializer.toJson<int>(roundIndex),
      'metaJson': serializer.toJson<String>(metaJson),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  Round copyWith(
          {int? id,
          int? sessionId,
          int? roundIndex,
          String? metaJson,
          Value<String?> note = const Value.absent(),
          int? createdAt}) =>
      Round(
        id: id ?? this.id,
        sessionId: sessionId ?? this.sessionId,
        roundIndex: roundIndex ?? this.roundIndex,
        metaJson: metaJson ?? this.metaJson,
        note: note.present ? note.value : this.note,
        createdAt: createdAt ?? this.createdAt,
      );
  Round copyWithCompanion(RoundsCompanion data) {
    return Round(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      roundIndex:
          data.roundIndex.present ? data.roundIndex.value : this.roundIndex,
      metaJson: data.metaJson.present ? data.metaJson.value : this.metaJson,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Round(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('roundIndex: $roundIndex, ')
          ..write('metaJson: $metaJson, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, sessionId, roundIndex, metaJson, note, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Round &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.roundIndex == this.roundIndex &&
          other.metaJson == this.metaJson &&
          other.note == this.note &&
          other.createdAt == this.createdAt);
}

class RoundsCompanion extends UpdateCompanion<Round> {
  final Value<int> id;
  final Value<int> sessionId;
  final Value<int> roundIndex;
  final Value<String> metaJson;
  final Value<String?> note;
  final Value<int> createdAt;
  const RoundsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.roundIndex = const Value.absent(),
    this.metaJson = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  RoundsCompanion.insert({
    this.id = const Value.absent(),
    required int sessionId,
    required int roundIndex,
    this.metaJson = const Value.absent(),
    this.note = const Value.absent(),
    required int createdAt,
  })  : sessionId = Value(sessionId),
        roundIndex = Value(roundIndex),
        createdAt = Value(createdAt);
  static Insertable<Round> custom({
    Expression<int>? id,
    Expression<int>? sessionId,
    Expression<int>? roundIndex,
    Expression<String>? metaJson,
    Expression<String>? note,
    Expression<int>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (roundIndex != null) 'round_index': roundIndex,
      if (metaJson != null) 'meta_json': metaJson,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  RoundsCompanion copyWith(
      {Value<int>? id,
      Value<int>? sessionId,
      Value<int>? roundIndex,
      Value<String>? metaJson,
      Value<String?>? note,
      Value<int>? createdAt}) {
    return RoundsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      roundIndex: roundIndex ?? this.roundIndex,
      metaJson: metaJson ?? this.metaJson,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (roundIndex.present) {
      map['round_index'] = Variable<int>(roundIndex.value);
    }
    if (metaJson.present) {
      map['meta_json'] = Variable<String>(metaJson.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoundsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('roundIndex: $roundIndex, ')
          ..write('metaJson: $metaJson, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ScoreEntriesTable extends ScoreEntries
    with TableInfo<$ScoreEntriesTable, ScoreEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScoreEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _roundIdMeta =
      const VerificationMeta('roundId');
  @override
  late final GeneratedColumn<int> roundId = GeneratedColumn<int>(
      'round_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES rounds (id) ON DELETE CASCADE'));
  static const VerificationMeta _sessionPlayerIdMeta =
      const VerificationMeta('sessionPlayerId');
  @override
  late final GeneratedColumn<int> sessionPlayerId = GeneratedColumn<int>(
      'session_player_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES session_players (id) ON DELETE CASCADE'));
  static const VerificationMeta _pointsMeta = const VerificationMeta('points');
  @override
  late final GeneratedColumn<int> points = GeneratedColumn<int>(
      'points', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _breakdownJsonMeta =
      const VerificationMeta('breakdownJson');
  @override
  late final GeneratedColumn<String> breakdownJson = GeneratedColumn<String>(
      'breakdown_json', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('{}'));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        roundId,
        sessionPlayerId,
        points,
        breakdownJson,
        createdAt,
        updatedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'score_entries';
  @override
  VerificationContext validateIntegrity(Insertable<ScoreEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('round_id')) {
      context.handle(_roundIdMeta,
          roundId.isAcceptableOrUnknown(data['round_id']!, _roundIdMeta));
    } else if (isInserting) {
      context.missing(_roundIdMeta);
    }
    if (data.containsKey('session_player_id')) {
      context.handle(
          _sessionPlayerIdMeta,
          sessionPlayerId.isAcceptableOrUnknown(
              data['session_player_id']!, _sessionPlayerIdMeta));
    } else if (isInserting) {
      context.missing(_sessionPlayerIdMeta);
    }
    if (data.containsKey('points')) {
      context.handle(_pointsMeta,
          points.isAcceptableOrUnknown(data['points']!, _pointsMeta));
    } else if (isInserting) {
      context.missing(_pointsMeta);
    }
    if (data.containsKey('breakdown_json')) {
      context.handle(
          _breakdownJsonMeta,
          breakdownJson.isAcceptableOrUnknown(
              data['breakdown_json']!, _breakdownJsonMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {roundId, sessionPlayerId},
      ];
  @override
  ScoreEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScoreEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      roundId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}round_id'])!,
      sessionPlayerId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}session_player_id'])!,
      points: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}points'])!,
      breakdownJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}breakdown_json'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
    );
  }

  @override
  $ScoreEntriesTable createAlias(String alias) {
    return $ScoreEntriesTable(attachedDatabase, alias);
  }
}

class ScoreEntry extends DataClass implements Insertable<ScoreEntry> {
  final int id;
  final int roundId;
  final int sessionPlayerId;
  final int points;
  final String breakdownJson;
  final int createdAt;
  final int updatedAt;
  const ScoreEntry(
      {required this.id,
      required this.roundId,
      required this.sessionPlayerId,
      required this.points,
      required this.breakdownJson,
      required this.createdAt,
      required this.updatedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['round_id'] = Variable<int>(roundId);
    map['session_player_id'] = Variable<int>(sessionPlayerId);
    map['points'] = Variable<int>(points);
    map['breakdown_json'] = Variable<String>(breakdownJson);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  ScoreEntriesCompanion toCompanion(bool nullToAbsent) {
    return ScoreEntriesCompanion(
      id: Value(id),
      roundId: Value(roundId),
      sessionPlayerId: Value(sessionPlayerId),
      points: Value(points),
      breakdownJson: Value(breakdownJson),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ScoreEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScoreEntry(
      id: serializer.fromJson<int>(json['id']),
      roundId: serializer.fromJson<int>(json['roundId']),
      sessionPlayerId: serializer.fromJson<int>(json['sessionPlayerId']),
      points: serializer.fromJson<int>(json['points']),
      breakdownJson: serializer.fromJson<String>(json['breakdownJson']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'roundId': serializer.toJson<int>(roundId),
      'sessionPlayerId': serializer.toJson<int>(sessionPlayerId),
      'points': serializer.toJson<int>(points),
      'breakdownJson': serializer.toJson<String>(breakdownJson),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  ScoreEntry copyWith(
          {int? id,
          int? roundId,
          int? sessionPlayerId,
          int? points,
          String? breakdownJson,
          int? createdAt,
          int? updatedAt}) =>
      ScoreEntry(
        id: id ?? this.id,
        roundId: roundId ?? this.roundId,
        sessionPlayerId: sessionPlayerId ?? this.sessionPlayerId,
        points: points ?? this.points,
        breakdownJson: breakdownJson ?? this.breakdownJson,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  ScoreEntry copyWithCompanion(ScoreEntriesCompanion data) {
    return ScoreEntry(
      id: data.id.present ? data.id.value : this.id,
      roundId: data.roundId.present ? data.roundId.value : this.roundId,
      sessionPlayerId: data.sessionPlayerId.present
          ? data.sessionPlayerId.value
          : this.sessionPlayerId,
      points: data.points.present ? data.points.value : this.points,
      breakdownJson: data.breakdownJson.present
          ? data.breakdownJson.value
          : this.breakdownJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScoreEntry(')
          ..write('id: $id, ')
          ..write('roundId: $roundId, ')
          ..write('sessionPlayerId: $sessionPlayerId, ')
          ..write('points: $points, ')
          ..write('breakdownJson: $breakdownJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, roundId, sessionPlayerId, points,
      breakdownJson, createdAt, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScoreEntry &&
          other.id == this.id &&
          other.roundId == this.roundId &&
          other.sessionPlayerId == this.sessionPlayerId &&
          other.points == this.points &&
          other.breakdownJson == this.breakdownJson &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ScoreEntriesCompanion extends UpdateCompanion<ScoreEntry> {
  final Value<int> id;
  final Value<int> roundId;
  final Value<int> sessionPlayerId;
  final Value<int> points;
  final Value<String> breakdownJson;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  const ScoreEntriesCompanion({
    this.id = const Value.absent(),
    this.roundId = const Value.absent(),
    this.sessionPlayerId = const Value.absent(),
    this.points = const Value.absent(),
    this.breakdownJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ScoreEntriesCompanion.insert({
    this.id = const Value.absent(),
    required int roundId,
    required int sessionPlayerId,
    required int points,
    this.breakdownJson = const Value.absent(),
    required int createdAt,
    required int updatedAt,
  })  : roundId = Value(roundId),
        sessionPlayerId = Value(sessionPlayerId),
        points = Value(points),
        createdAt = Value(createdAt),
        updatedAt = Value(updatedAt);
  static Insertable<ScoreEntry> custom({
    Expression<int>? id,
    Expression<int>? roundId,
    Expression<int>? sessionPlayerId,
    Expression<int>? points,
    Expression<String>? breakdownJson,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (roundId != null) 'round_id': roundId,
      if (sessionPlayerId != null) 'session_player_id': sessionPlayerId,
      if (points != null) 'points': points,
      if (breakdownJson != null) 'breakdown_json': breakdownJson,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ScoreEntriesCompanion copyWith(
      {Value<int>? id,
      Value<int>? roundId,
      Value<int>? sessionPlayerId,
      Value<int>? points,
      Value<String>? breakdownJson,
      Value<int>? createdAt,
      Value<int>? updatedAt}) {
    return ScoreEntriesCompanion(
      id: id ?? this.id,
      roundId: roundId ?? this.roundId,
      sessionPlayerId: sessionPlayerId ?? this.sessionPlayerId,
      points: points ?? this.points,
      breakdownJson: breakdownJson ?? this.breakdownJson,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (roundId.present) {
      map['round_id'] = Variable<int>(roundId.value);
    }
    if (sessionPlayerId.present) {
      map['session_player_id'] = Variable<int>(sessionPlayerId.value);
    }
    if (points.present) {
      map['points'] = Variable<int>(points.value);
    }
    if (breakdownJson.present) {
      map['breakdown_json'] = Variable<String>(breakdownJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScoreEntriesCompanion(')
          ..write('id: $id, ')
          ..write('roundId: $roundId, ')
          ..write('sessionPlayerId: $sessionPlayerId, ')
          ..write('points: $points, ')
          ..write('breakdownJson: $breakdownJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $PenaltyEntriesTable extends PenaltyEntries
    with TableInfo<$PenaltyEntriesTable, PenaltyEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PenaltyEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _roundIdMeta =
      const VerificationMeta('roundId');
  @override
  late final GeneratedColumn<int> roundId = GeneratedColumn<int>(
      'round_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES rounds (id) ON DELETE CASCADE'));
  static const VerificationMeta _sessionPlayerIdMeta =
      const VerificationMeta('sessionPlayerId');
  @override
  late final GeneratedColumn<int> sessionPlayerId = GeneratedColumn<int>(
      'session_player_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES session_players (id) ON DELETE CASCADE'));
  static const VerificationMeta _typeKeyMeta =
      const VerificationMeta('typeKey');
  @override
  late final GeneratedColumn<String> typeKey = GeneratedColumn<String>(
      'type_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
      'label', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _pointsMeta = const VerificationMeta('points');
  @override
  late final GeneratedColumn<int> points = GeneratedColumn<int>(
      'points', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, roundId, sessionPlayerId, typeKey, label, points, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'penalty_entries';
  @override
  VerificationContext validateIntegrity(Insertable<PenaltyEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('round_id')) {
      context.handle(_roundIdMeta,
          roundId.isAcceptableOrUnknown(data['round_id']!, _roundIdMeta));
    } else if (isInserting) {
      context.missing(_roundIdMeta);
    }
    if (data.containsKey('session_player_id')) {
      context.handle(
          _sessionPlayerIdMeta,
          sessionPlayerId.isAcceptableOrUnknown(
              data['session_player_id']!, _sessionPlayerIdMeta));
    } else if (isInserting) {
      context.missing(_sessionPlayerIdMeta);
    }
    if (data.containsKey('type_key')) {
      context.handle(_typeKeyMeta,
          typeKey.isAcceptableOrUnknown(data['type_key']!, _typeKeyMeta));
    } else if (isInserting) {
      context.missing(_typeKeyMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
          _labelMeta, label.isAcceptableOrUnknown(data['label']!, _labelMeta));
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('points')) {
      context.handle(_pointsMeta,
          points.isAcceptableOrUnknown(data['points']!, _pointsMeta));
    } else if (isInserting) {
      context.missing(_pointsMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PenaltyEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PenaltyEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      roundId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}round_id'])!,
      sessionPlayerId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}session_player_id'])!,
      typeKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type_key'])!,
      label: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}label'])!,
      points: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}points'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $PenaltyEntriesTable createAlias(String alias) {
    return $PenaltyEntriesTable(attachedDatabase, alias);
  }
}

class PenaltyEntry extends DataClass implements Insertable<PenaltyEntry> {
  final int id;
  final int roundId;
  final int sessionPlayerId;
  final String typeKey;
  final String label;
  final int points;
  final int createdAt;
  const PenaltyEntry(
      {required this.id,
      required this.roundId,
      required this.sessionPlayerId,
      required this.typeKey,
      required this.label,
      required this.points,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['round_id'] = Variable<int>(roundId);
    map['session_player_id'] = Variable<int>(sessionPlayerId);
    map['type_key'] = Variable<String>(typeKey);
    map['label'] = Variable<String>(label);
    map['points'] = Variable<int>(points);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  PenaltyEntriesCompanion toCompanion(bool nullToAbsent) {
    return PenaltyEntriesCompanion(
      id: Value(id),
      roundId: Value(roundId),
      sessionPlayerId: Value(sessionPlayerId),
      typeKey: Value(typeKey),
      label: Value(label),
      points: Value(points),
      createdAt: Value(createdAt),
    );
  }

  factory PenaltyEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PenaltyEntry(
      id: serializer.fromJson<int>(json['id']),
      roundId: serializer.fromJson<int>(json['roundId']),
      sessionPlayerId: serializer.fromJson<int>(json['sessionPlayerId']),
      typeKey: serializer.fromJson<String>(json['typeKey']),
      label: serializer.fromJson<String>(json['label']),
      points: serializer.fromJson<int>(json['points']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'roundId': serializer.toJson<int>(roundId),
      'sessionPlayerId': serializer.toJson<int>(sessionPlayerId),
      'typeKey': serializer.toJson<String>(typeKey),
      'label': serializer.toJson<String>(label),
      'points': serializer.toJson<int>(points),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  PenaltyEntry copyWith(
          {int? id,
          int? roundId,
          int? sessionPlayerId,
          String? typeKey,
          String? label,
          int? points,
          int? createdAt}) =>
      PenaltyEntry(
        id: id ?? this.id,
        roundId: roundId ?? this.roundId,
        sessionPlayerId: sessionPlayerId ?? this.sessionPlayerId,
        typeKey: typeKey ?? this.typeKey,
        label: label ?? this.label,
        points: points ?? this.points,
        createdAt: createdAt ?? this.createdAt,
      );
  PenaltyEntry copyWithCompanion(PenaltyEntriesCompanion data) {
    return PenaltyEntry(
      id: data.id.present ? data.id.value : this.id,
      roundId: data.roundId.present ? data.roundId.value : this.roundId,
      sessionPlayerId: data.sessionPlayerId.present
          ? data.sessionPlayerId.value
          : this.sessionPlayerId,
      typeKey: data.typeKey.present ? data.typeKey.value : this.typeKey,
      label: data.label.present ? data.label.value : this.label,
      points: data.points.present ? data.points.value : this.points,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PenaltyEntry(')
          ..write('id: $id, ')
          ..write('roundId: $roundId, ')
          ..write('sessionPlayerId: $sessionPlayerId, ')
          ..write('typeKey: $typeKey, ')
          ..write('label: $label, ')
          ..write('points: $points, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, roundId, sessionPlayerId, typeKey, label, points, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PenaltyEntry &&
          other.id == this.id &&
          other.roundId == this.roundId &&
          other.sessionPlayerId == this.sessionPlayerId &&
          other.typeKey == this.typeKey &&
          other.label == this.label &&
          other.points == this.points &&
          other.createdAt == this.createdAt);
}

class PenaltyEntriesCompanion extends UpdateCompanion<PenaltyEntry> {
  final Value<int> id;
  final Value<int> roundId;
  final Value<int> sessionPlayerId;
  final Value<String> typeKey;
  final Value<String> label;
  final Value<int> points;
  final Value<int> createdAt;
  const PenaltyEntriesCompanion({
    this.id = const Value.absent(),
    this.roundId = const Value.absent(),
    this.sessionPlayerId = const Value.absent(),
    this.typeKey = const Value.absent(),
    this.label = const Value.absent(),
    this.points = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  PenaltyEntriesCompanion.insert({
    this.id = const Value.absent(),
    required int roundId,
    required int sessionPlayerId,
    required String typeKey,
    required String label,
    required int points,
    required int createdAt,
  })  : roundId = Value(roundId),
        sessionPlayerId = Value(sessionPlayerId),
        typeKey = Value(typeKey),
        label = Value(label),
        points = Value(points),
        createdAt = Value(createdAt);
  static Insertable<PenaltyEntry> custom({
    Expression<int>? id,
    Expression<int>? roundId,
    Expression<int>? sessionPlayerId,
    Expression<String>? typeKey,
    Expression<String>? label,
    Expression<int>? points,
    Expression<int>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (roundId != null) 'round_id': roundId,
      if (sessionPlayerId != null) 'session_player_id': sessionPlayerId,
      if (typeKey != null) 'type_key': typeKey,
      if (label != null) 'label': label,
      if (points != null) 'points': points,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  PenaltyEntriesCompanion copyWith(
      {Value<int>? id,
      Value<int>? roundId,
      Value<int>? sessionPlayerId,
      Value<String>? typeKey,
      Value<String>? label,
      Value<int>? points,
      Value<int>? createdAt}) {
    return PenaltyEntriesCompanion(
      id: id ?? this.id,
      roundId: roundId ?? this.roundId,
      sessionPlayerId: sessionPlayerId ?? this.sessionPlayerId,
      typeKey: typeKey ?? this.typeKey,
      label: label ?? this.label,
      points: points ?? this.points,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (roundId.present) {
      map['round_id'] = Variable<int>(roundId.value);
    }
    if (sessionPlayerId.present) {
      map['session_player_id'] = Variable<int>(sessionPlayerId.value);
    }
    if (typeKey.present) {
      map['type_key'] = Variable<String>(typeKey.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (points.present) {
      map['points'] = Variable<int>(points.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PenaltyEntriesCompanion(')
          ..write('id: $id, ')
          ..write('roundId: $roundId, ')
          ..write('sessionPlayerId: $sessionPlayerId, ')
          ..write('typeKey: $typeKey, ')
          ..write('label: $label, ')
          ..write('points: $points, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $CustomSeriesTable extends CustomSeries
    with TableInfo<$CustomSeriesTable, CustomSery> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomSeriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _taskKeysJsonMeta =
      const VerificationMeta('taskKeysJson');
  @override
  late final GeneratedColumn<String> taskKeysJson = GeneratedColumn<String>(
      'task_keys_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, name, taskKeysJson, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_series';
  @override
  VerificationContext validateIntegrity(Insertable<CustomSery> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('task_keys_json')) {
      context.handle(
          _taskKeysJsonMeta,
          taskKeysJson.isAcceptableOrUnknown(
              data['task_keys_json']!, _taskKeysJsonMeta));
    } else if (isInserting) {
      context.missing(_taskKeysJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomSery map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomSery(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      taskKeysJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}task_keys_json'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $CustomSeriesTable createAlias(String alias) {
    return $CustomSeriesTable(attachedDatabase, alias);
  }
}

class CustomSery extends DataClass implements Insertable<CustomSery> {
  final int id;
  final String name;
  final String taskKeysJson;
  final int createdAt;
  const CustomSery(
      {required this.id,
      required this.name,
      required this.taskKeysJson,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['task_keys_json'] = Variable<String>(taskKeysJson);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  CustomSeriesCompanion toCompanion(bool nullToAbsent) {
    return CustomSeriesCompanion(
      id: Value(id),
      name: Value(name),
      taskKeysJson: Value(taskKeysJson),
      createdAt: Value(createdAt),
    );
  }

  factory CustomSery.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomSery(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      taskKeysJson: serializer.fromJson<String>(json['taskKeysJson']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'taskKeysJson': serializer.toJson<String>(taskKeysJson),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  CustomSery copyWith(
          {int? id, String? name, String? taskKeysJson, int? createdAt}) =>
      CustomSery(
        id: id ?? this.id,
        name: name ?? this.name,
        taskKeysJson: taskKeysJson ?? this.taskKeysJson,
        createdAt: createdAt ?? this.createdAt,
      );
  CustomSery copyWithCompanion(CustomSeriesCompanion data) {
    return CustomSery(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      taskKeysJson: data.taskKeysJson.present
          ? data.taskKeysJson.value
          : this.taskKeysJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomSery(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('taskKeysJson: $taskKeysJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, taskKeysJson, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomSery &&
          other.id == this.id &&
          other.name == this.name &&
          other.taskKeysJson == this.taskKeysJson &&
          other.createdAt == this.createdAt);
}

class CustomSeriesCompanion extends UpdateCompanion<CustomSery> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> taskKeysJson;
  final Value<int> createdAt;
  const CustomSeriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.taskKeysJson = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  CustomSeriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String taskKeysJson,
    required int createdAt,
  })  : name = Value(name),
        taskKeysJson = Value(taskKeysJson),
        createdAt = Value(createdAt);
  static Insertable<CustomSery> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? taskKeysJson,
    Expression<int>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (taskKeysJson != null) 'task_keys_json': taskKeysJson,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  CustomSeriesCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String>? taskKeysJson,
      Value<int>? createdAt}) {
    return CustomSeriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      taskKeysJson: taskKeysJson ?? this.taskKeysJson,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (taskKeysJson.present) {
      map['task_keys_json'] = Variable<String>(taskKeysJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomSeriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('taskKeysJson: $taskKeysJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $CustomGamesTable extends CustomGames
    with TableInfo<$CustomGamesTable, CustomGame> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomGamesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _configJsonMeta =
      const VerificationMeta('configJson');
  @override
  late final GeneratedColumn<String> configJson = GeneratedColumn<String>(
      'config_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, name, configJson, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'custom_games';
  @override
  VerificationContext validateIntegrity(Insertable<CustomGame> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('config_json')) {
      context.handle(
          _configJsonMeta,
          configJson.isAcceptableOrUnknown(
              data['config_json']!, _configJsonMeta));
    } else if (isInserting) {
      context.missing(_configJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CustomGame map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CustomGame(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      configJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}config_json'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $CustomGamesTable createAlias(String alias) {
    return $CustomGamesTable(attachedDatabase, alias);
  }
}

class CustomGame extends DataClass implements Insertable<CustomGame> {
  final int id;
  final String name;
  final String configJson;
  final int createdAt;
  const CustomGame(
      {required this.id,
      required this.name,
      required this.configJson,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['config_json'] = Variable<String>(configJson);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  CustomGamesCompanion toCompanion(bool nullToAbsent) {
    return CustomGamesCompanion(
      id: Value(id),
      name: Value(name),
      configJson: Value(configJson),
      createdAt: Value(createdAt),
    );
  }

  factory CustomGame.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CustomGame(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      configJson: serializer.fromJson<String>(json['configJson']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'configJson': serializer.toJson<String>(configJson),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  CustomGame copyWith(
          {int? id, String? name, String? configJson, int? createdAt}) =>
      CustomGame(
        id: id ?? this.id,
        name: name ?? this.name,
        configJson: configJson ?? this.configJson,
        createdAt: createdAt ?? this.createdAt,
      );
  CustomGame copyWithCompanion(CustomGamesCompanion data) {
    return CustomGame(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      configJson:
          data.configJson.present ? data.configJson.value : this.configJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CustomGame(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('configJson: $configJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, configJson, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CustomGame &&
          other.id == this.id &&
          other.name == this.name &&
          other.configJson == this.configJson &&
          other.createdAt == this.createdAt);
}

class CustomGamesCompanion extends UpdateCompanion<CustomGame> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> configJson;
  final Value<int> createdAt;
  const CustomGamesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.configJson = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  CustomGamesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String configJson,
    required int createdAt,
  })  : name = Value(name),
        configJson = Value(configJson),
        createdAt = Value(createdAt);
  static Insertable<CustomGame> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? configJson,
    Expression<int>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (configJson != null) 'config_json': configJson,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  CustomGamesCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String>? configJson,
      Value<int>? createdAt}) {
    return CustomGamesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      configJson: configJson ?? this.configJson,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (configJson.present) {
      map['config_json'] = Variable<String>(configJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomGamesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('configJson: $configJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $AuditLogsTable extends AuditLogs
    with TableInfo<$AuditLogsTable, AuditLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AuditLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _sessionIdMeta =
      const VerificationMeta('sessionId');
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
      'session_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES game_sessions (id) ON DELETE CASCADE'));
  static const VerificationMeta _roundIndexMeta =
      const VerificationMeta('roundIndex');
  @override
  late final GeneratedColumn<int> roundIndex = GeneratedColumn<int>(
      'round_index', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _playerIdMeta =
      const VerificationMeta('playerId');
  @override
  late final GeneratedColumn<int> playerId = GeneratedColumn<int>(
      'player_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _fieldMeta = const VerificationMeta('field');
  @override
  late final GeneratedColumn<String> field = GeneratedColumn<String>(
      'field', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _oldPointsMeta =
      const VerificationMeta('oldPoints');
  @override
  late final GeneratedColumn<int> oldPoints = GeneratedColumn<int>(
      'old_points', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _newPointsMeta =
      const VerificationMeta('newPoints');
  @override
  late final GeneratedColumn<int> newPoints = GeneratedColumn<int>(
      'new_points', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        sessionId,
        roundIndex,
        playerId,
        field,
        oldPoints,
        newPoints,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audit_logs';
  @override
  VerificationContext validateIntegrity(Insertable<AuditLog> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(_sessionIdMeta,
          sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta));
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('round_index')) {
      context.handle(
          _roundIndexMeta,
          roundIndex.isAcceptableOrUnknown(
              data['round_index']!, _roundIndexMeta));
    } else if (isInserting) {
      context.missing(_roundIndexMeta);
    }
    if (data.containsKey('player_id')) {
      context.handle(_playerIdMeta,
          playerId.isAcceptableOrUnknown(data['player_id']!, _playerIdMeta));
    } else if (isInserting) {
      context.missing(_playerIdMeta);
    }
    if (data.containsKey('field')) {
      context.handle(
          _fieldMeta, field.isAcceptableOrUnknown(data['field']!, _fieldMeta));
    } else if (isInserting) {
      context.missing(_fieldMeta);
    }
    if (data.containsKey('old_points')) {
      context.handle(_oldPointsMeta,
          oldPoints.isAcceptableOrUnknown(data['old_points']!, _oldPointsMeta));
    } else if (isInserting) {
      context.missing(_oldPointsMeta);
    }
    if (data.containsKey('new_points')) {
      context.handle(_newPointsMeta,
          newPoints.isAcceptableOrUnknown(data['new_points']!, _newPointsMeta));
    } else if (isInserting) {
      context.missing(_newPointsMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AuditLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AuditLog(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      sessionId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}session_id'])!,
      roundIndex: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}round_index'])!,
      playerId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}player_id'])!,
      field: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}field'])!,
      oldPoints: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}old_points'])!,
      newPoints: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}new_points'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $AuditLogsTable createAlias(String alias) {
    return $AuditLogsTable(attachedDatabase, alias);
  }
}

class AuditLog extends DataClass implements Insertable<AuditLog> {
  final int id;
  final int sessionId;
  final int roundIndex;
  final int playerId;
  final String field;
  final int oldPoints;
  final int newPoints;
  final int createdAt;
  const AuditLog(
      {required this.id,
      required this.sessionId,
      required this.roundIndex,
      required this.playerId,
      required this.field,
      required this.oldPoints,
      required this.newPoints,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<int>(sessionId);
    map['round_index'] = Variable<int>(roundIndex);
    map['player_id'] = Variable<int>(playerId);
    map['field'] = Variable<String>(field);
    map['old_points'] = Variable<int>(oldPoints);
    map['new_points'] = Variable<int>(newPoints);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  AuditLogsCompanion toCompanion(bool nullToAbsent) {
    return AuditLogsCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      roundIndex: Value(roundIndex),
      playerId: Value(playerId),
      field: Value(field),
      oldPoints: Value(oldPoints),
      newPoints: Value(newPoints),
      createdAt: Value(createdAt),
    );
  }

  factory AuditLog.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AuditLog(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<int>(json['sessionId']),
      roundIndex: serializer.fromJson<int>(json['roundIndex']),
      playerId: serializer.fromJson<int>(json['playerId']),
      field: serializer.fromJson<String>(json['field']),
      oldPoints: serializer.fromJson<int>(json['oldPoints']),
      newPoints: serializer.fromJson<int>(json['newPoints']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<int>(sessionId),
      'roundIndex': serializer.toJson<int>(roundIndex),
      'playerId': serializer.toJson<int>(playerId),
      'field': serializer.toJson<String>(field),
      'oldPoints': serializer.toJson<int>(oldPoints),
      'newPoints': serializer.toJson<int>(newPoints),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  AuditLog copyWith(
          {int? id,
          int? sessionId,
          int? roundIndex,
          int? playerId,
          String? field,
          int? oldPoints,
          int? newPoints,
          int? createdAt}) =>
      AuditLog(
        id: id ?? this.id,
        sessionId: sessionId ?? this.sessionId,
        roundIndex: roundIndex ?? this.roundIndex,
        playerId: playerId ?? this.playerId,
        field: field ?? this.field,
        oldPoints: oldPoints ?? this.oldPoints,
        newPoints: newPoints ?? this.newPoints,
        createdAt: createdAt ?? this.createdAt,
      );
  AuditLog copyWithCompanion(AuditLogsCompanion data) {
    return AuditLog(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      roundIndex:
          data.roundIndex.present ? data.roundIndex.value : this.roundIndex,
      playerId: data.playerId.present ? data.playerId.value : this.playerId,
      field: data.field.present ? data.field.value : this.field,
      oldPoints: data.oldPoints.present ? data.oldPoints.value : this.oldPoints,
      newPoints: data.newPoints.present ? data.newPoints.value : this.newPoints,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AuditLog(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('roundIndex: $roundIndex, ')
          ..write('playerId: $playerId, ')
          ..write('field: $field, ')
          ..write('oldPoints: $oldPoints, ')
          ..write('newPoints: $newPoints, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, sessionId, roundIndex, playerId, field,
      oldPoints, newPoints, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AuditLog &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.roundIndex == this.roundIndex &&
          other.playerId == this.playerId &&
          other.field == this.field &&
          other.oldPoints == this.oldPoints &&
          other.newPoints == this.newPoints &&
          other.createdAt == this.createdAt);
}

class AuditLogsCompanion extends UpdateCompanion<AuditLog> {
  final Value<int> id;
  final Value<int> sessionId;
  final Value<int> roundIndex;
  final Value<int> playerId;
  final Value<String> field;
  final Value<int> oldPoints;
  final Value<int> newPoints;
  final Value<int> createdAt;
  const AuditLogsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.roundIndex = const Value.absent(),
    this.playerId = const Value.absent(),
    this.field = const Value.absent(),
    this.oldPoints = const Value.absent(),
    this.newPoints = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  AuditLogsCompanion.insert({
    this.id = const Value.absent(),
    required int sessionId,
    required int roundIndex,
    required int playerId,
    required String field,
    required int oldPoints,
    required int newPoints,
    required int createdAt,
  })  : sessionId = Value(sessionId),
        roundIndex = Value(roundIndex),
        playerId = Value(playerId),
        field = Value(field),
        oldPoints = Value(oldPoints),
        newPoints = Value(newPoints),
        createdAt = Value(createdAt);
  static Insertable<AuditLog> custom({
    Expression<int>? id,
    Expression<int>? sessionId,
    Expression<int>? roundIndex,
    Expression<int>? playerId,
    Expression<String>? field,
    Expression<int>? oldPoints,
    Expression<int>? newPoints,
    Expression<int>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (roundIndex != null) 'round_index': roundIndex,
      if (playerId != null) 'player_id': playerId,
      if (field != null) 'field': field,
      if (oldPoints != null) 'old_points': oldPoints,
      if (newPoints != null) 'new_points': newPoints,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  AuditLogsCompanion copyWith(
      {Value<int>? id,
      Value<int>? sessionId,
      Value<int>? roundIndex,
      Value<int>? playerId,
      Value<String>? field,
      Value<int>? oldPoints,
      Value<int>? newPoints,
      Value<int>? createdAt}) {
    return AuditLogsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      roundIndex: roundIndex ?? this.roundIndex,
      playerId: playerId ?? this.playerId,
      field: field ?? this.field,
      oldPoints: oldPoints ?? this.oldPoints,
      newPoints: newPoints ?? this.newPoints,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (roundIndex.present) {
      map['round_index'] = Variable<int>(roundIndex.value);
    }
    if (playerId.present) {
      map['player_id'] = Variable<int>(playerId.value);
    }
    if (field.present) {
      map['field'] = Variable<String>(field.value);
    }
    if (oldPoints.present) {
      map['old_points'] = Variable<int>(oldPoints.value);
    }
    if (newPoints.present) {
      map['new_points'] = Variable<int>(newPoints.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AuditLogsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('roundIndex: $roundIndex, ')
          ..write('playerId: $playerId, ')
          ..write('field: $field, ')
          ..write('oldPoints: $oldPoints, ')
          ..write('newPoints: $newPoints, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SyncMapTable extends SyncMap with TableInfo<$SyncMapTable, SyncMapData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncMapTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _syncIdMeta = const VerificationMeta('syncId');
  @override
  late final GeneratedColumn<String> syncId = GeneratedColumn<String>(
      'sync_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityTypeMeta =
      const VerificationMeta('entityType');
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
      'entity_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _localIdMeta =
      const VerificationMeta('localId');
  @override
  late final GeneratedColumn<int> localId = GeneratedColumn<int>(
      'local_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _updatedAtMeta =
      const VerificationMeta('updatedAt');
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
      'updated_at', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _deletedMeta =
      const VerificationMeta('deleted');
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
      'deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _contentHashMeta =
      const VerificationMeta('contentHash');
  @override
  late final GeneratedColumn<String> contentHash = GeneratedColumn<String>(
      'content_hash', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [syncId, entityType, localId, updatedAt, deleted, contentHash];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_map';
  @override
  VerificationContext validateIntegrity(Insertable<SyncMapData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('sync_id')) {
      context.handle(_syncIdMeta,
          syncId.isAcceptableOrUnknown(data['sync_id']!, _syncIdMeta));
    } else if (isInserting) {
      context.missing(_syncIdMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
          _entityTypeMeta,
          entityType.isAcceptableOrUnknown(
              data['entity_type']!, _entityTypeMeta));
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('local_id')) {
      context.handle(_localIdMeta,
          localId.isAcceptableOrUnknown(data['local_id']!, _localIdMeta));
    } else if (isInserting) {
      context.missing(_localIdMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(_updatedAtMeta,
          updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta));
    }
    if (data.containsKey('deleted')) {
      context.handle(_deletedMeta,
          deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta));
    }
    if (data.containsKey('content_hash')) {
      context.handle(
          _contentHashMeta,
          contentHash.isAcceptableOrUnknown(
              data['content_hash']!, _contentHashMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {syncId};
  @override
  SyncMapData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncMapData(
      syncId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_id'])!,
      entityType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_type'])!,
      localId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}local_id'])!,
      updatedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}updated_at'])!,
      deleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}deleted'])!,
      contentHash: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}content_hash']),
    );
  }

  @override
  $SyncMapTable createAlias(String alias) {
    return $SyncMapTable(attachedDatabase, alias);
  }
}

class SyncMapData extends DataClass implements Insertable<SyncMapData> {
  final String syncId;
  final String entityType;
  final int localId;
  final int updatedAt;
  final bool deleted;
  final String? contentHash;
  const SyncMapData(
      {required this.syncId,
      required this.entityType,
      required this.localId,
      required this.updatedAt,
      required this.deleted,
      this.contentHash});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['sync_id'] = Variable<String>(syncId);
    map['entity_type'] = Variable<String>(entityType);
    map['local_id'] = Variable<int>(localId);
    map['updated_at'] = Variable<int>(updatedAt);
    map['deleted'] = Variable<bool>(deleted);
    if (!nullToAbsent || contentHash != null) {
      map['content_hash'] = Variable<String>(contentHash);
    }
    return map;
  }

  SyncMapCompanion toCompanion(bool nullToAbsent) {
    return SyncMapCompanion(
      syncId: Value(syncId),
      entityType: Value(entityType),
      localId: Value(localId),
      updatedAt: Value(updatedAt),
      deleted: Value(deleted),
      contentHash: contentHash == null && nullToAbsent
          ? const Value.absent()
          : Value(contentHash),
    );
  }

  factory SyncMapData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncMapData(
      syncId: serializer.fromJson<String>(json['syncId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      localId: serializer.fromJson<int>(json['localId']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      contentHash: serializer.fromJson<String?>(json['contentHash']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'syncId': serializer.toJson<String>(syncId),
      'entityType': serializer.toJson<String>(entityType),
      'localId': serializer.toJson<int>(localId),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'deleted': serializer.toJson<bool>(deleted),
      'contentHash': serializer.toJson<String?>(contentHash),
    };
  }

  SyncMapData copyWith(
          {String? syncId,
          String? entityType,
          int? localId,
          int? updatedAt,
          bool? deleted,
          Value<String?> contentHash = const Value.absent()}) =>
      SyncMapData(
        syncId: syncId ?? this.syncId,
        entityType: entityType ?? this.entityType,
        localId: localId ?? this.localId,
        updatedAt: updatedAt ?? this.updatedAt,
        deleted: deleted ?? this.deleted,
        contentHash: contentHash.present ? contentHash.value : this.contentHash,
      );
  SyncMapData copyWithCompanion(SyncMapCompanion data) {
    return SyncMapData(
      syncId: data.syncId.present ? data.syncId.value : this.syncId,
      entityType:
          data.entityType.present ? data.entityType.value : this.entityType,
      localId: data.localId.present ? data.localId.value : this.localId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      contentHash:
          data.contentHash.present ? data.contentHash.value : this.contentHash,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncMapData(')
          ..write('syncId: $syncId, ')
          ..write('entityType: $entityType, ')
          ..write('localId: $localId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('contentHash: $contentHash')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(syncId, entityType, localId, updatedAt, deleted, contentHash);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncMapData &&
          other.syncId == this.syncId &&
          other.entityType == this.entityType &&
          other.localId == this.localId &&
          other.updatedAt == this.updatedAt &&
          other.deleted == this.deleted &&
          other.contentHash == this.contentHash);
}

class SyncMapCompanion extends UpdateCompanion<SyncMapData> {
  final Value<String> syncId;
  final Value<String> entityType;
  final Value<int> localId;
  final Value<int> updatedAt;
  final Value<bool> deleted;
  final Value<String?> contentHash;
  final Value<int> rowid;
  const SyncMapCompanion({
    this.syncId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.localId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncMapCompanion.insert({
    required String syncId,
    required String entityType,
    required int localId,
    this.updatedAt = const Value.absent(),
    this.deleted = const Value.absent(),
    this.contentHash = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : syncId = Value(syncId),
        entityType = Value(entityType),
        localId = Value(localId);
  static Insertable<SyncMapData> custom({
    Expression<String>? syncId,
    Expression<String>? entityType,
    Expression<int>? localId,
    Expression<int>? updatedAt,
    Expression<bool>? deleted,
    Expression<String>? contentHash,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (syncId != null) 'sync_id': syncId,
      if (entityType != null) 'entity_type': entityType,
      if (localId != null) 'local_id': localId,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deleted != null) 'deleted': deleted,
      if (contentHash != null) 'content_hash': contentHash,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncMapCompanion copyWith(
      {Value<String>? syncId,
      Value<String>? entityType,
      Value<int>? localId,
      Value<int>? updatedAt,
      Value<bool>? deleted,
      Value<String?>? contentHash,
      Value<int>? rowid}) {
    return SyncMapCompanion(
      syncId: syncId ?? this.syncId,
      entityType: entityType ?? this.entityType,
      localId: localId ?? this.localId,
      updatedAt: updatedAt ?? this.updatedAt,
      deleted: deleted ?? this.deleted,
      contentHash: contentHash ?? this.contentHash,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (syncId.present) {
      map['sync_id'] = Variable<String>(syncId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (localId.present) {
      map['local_id'] = Variable<int>(localId.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (contentHash.present) {
      map['content_hash'] = Variable<String>(contentHash.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncMapCompanion(')
          ..write('syncId: $syncId, ')
          ..write('entityType: $entityType, ')
          ..write('localId: $localId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deleted: $deleted, ')
          ..write('contentHash: $contentHash, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncOutboxTable extends SyncOutbox
    with TableInfo<$SyncOutboxTable, SyncOutboxData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncOutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _syncIdMeta = const VerificationMeta('syncId');
  @override
  late final GeneratedColumn<String> syncId = GeneratedColumn<String>(
      'sync_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _entityTypeMeta =
      const VerificationMeta('entityType');
  @override
  late final GeneratedColumn<String> entityType = GeneratedColumn<String>(
      'entity_type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _payloadJsonMeta =
      const VerificationMeta('payloadJson');
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
      'payload_json', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
      'created_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _attemptsMeta =
      const VerificationMeta('attempts');
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
      'attempts', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _ownerUidMeta =
      const VerificationMeta('ownerUid');
  @override
  late final GeneratedColumn<String> ownerUid = GeneratedColumn<String>(
      'owner_uid', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, syncId, entityType, payloadJson, createdAt, attempts, ownerUid];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_outbox';
  @override
  VerificationContext validateIntegrity(Insertable<SyncOutboxData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('sync_id')) {
      context.handle(_syncIdMeta,
          syncId.isAcceptableOrUnknown(data['sync_id']!, _syncIdMeta));
    } else if (isInserting) {
      context.missing(_syncIdMeta);
    }
    if (data.containsKey('entity_type')) {
      context.handle(
          _entityTypeMeta,
          entityType.isAcceptableOrUnknown(
              data['entity_type']!, _entityTypeMeta));
    } else if (isInserting) {
      context.missing(_entityTypeMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
          _payloadJsonMeta,
          payloadJson.isAcceptableOrUnknown(
              data['payload_json']!, _payloadJsonMeta));
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(_attemptsMeta,
          attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta));
    }
    if (data.containsKey('owner_uid')) {
      context.handle(_ownerUidMeta,
          ownerUid.isAcceptableOrUnknown(data['owner_uid']!, _ownerUidMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncOutboxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncOutboxData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      syncId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sync_id'])!,
      entityType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entity_type'])!,
      payloadJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload_json'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at'])!,
      attempts: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}attempts'])!,
      ownerUid: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}owner_uid']),
    );
  }

  @override
  $SyncOutboxTable createAlias(String alias) {
    return $SyncOutboxTable(attachedDatabase, alias);
  }
}

class SyncOutboxData extends DataClass implements Insertable<SyncOutboxData> {
  final int id;
  final String syncId;
  final String entityType;
  final String payloadJson;
  final int createdAt;
  final int attempts;
  final String? ownerUid;
  const SyncOutboxData(
      {required this.id,
      required this.syncId,
      required this.entityType,
      required this.payloadJson,
      required this.createdAt,
      required this.attempts,
      this.ownerUid});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['sync_id'] = Variable<String>(syncId);
    map['entity_type'] = Variable<String>(entityType);
    map['payload_json'] = Variable<String>(payloadJson);
    map['created_at'] = Variable<int>(createdAt);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || ownerUid != null) {
      map['owner_uid'] = Variable<String>(ownerUid);
    }
    return map;
  }

  SyncOutboxCompanion toCompanion(bool nullToAbsent) {
    return SyncOutboxCompanion(
      id: Value(id),
      syncId: Value(syncId),
      entityType: Value(entityType),
      payloadJson: Value(payloadJson),
      createdAt: Value(createdAt),
      attempts: Value(attempts),
      ownerUid: ownerUid == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerUid),
    );
  }

  factory SyncOutboxData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncOutboxData(
      id: serializer.fromJson<int>(json['id']),
      syncId: serializer.fromJson<String>(json['syncId']),
      entityType: serializer.fromJson<String>(json['entityType']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      attempts: serializer.fromJson<int>(json['attempts']),
      ownerUid: serializer.fromJson<String?>(json['ownerUid']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'syncId': serializer.toJson<String>(syncId),
      'entityType': serializer.toJson<String>(entityType),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'createdAt': serializer.toJson<int>(createdAt),
      'attempts': serializer.toJson<int>(attempts),
      'ownerUid': serializer.toJson<String?>(ownerUid),
    };
  }

  SyncOutboxData copyWith(
          {int? id,
          String? syncId,
          String? entityType,
          String? payloadJson,
          int? createdAt,
          int? attempts,
          Value<String?> ownerUid = const Value.absent()}) =>
      SyncOutboxData(
        id: id ?? this.id,
        syncId: syncId ?? this.syncId,
        entityType: entityType ?? this.entityType,
        payloadJson: payloadJson ?? this.payloadJson,
        createdAt: createdAt ?? this.createdAt,
        attempts: attempts ?? this.attempts,
        ownerUid: ownerUid.present ? ownerUid.value : this.ownerUid,
      );
  SyncOutboxData copyWithCompanion(SyncOutboxCompanion data) {
    return SyncOutboxData(
      id: data.id.present ? data.id.value : this.id,
      syncId: data.syncId.present ? data.syncId.value : this.syncId,
      entityType:
          data.entityType.present ? data.entityType.value : this.entityType,
      payloadJson:
          data.payloadJson.present ? data.payloadJson.value : this.payloadJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      ownerUid: data.ownerUid.present ? data.ownerUid.value : this.ownerUid,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxData(')
          ..write('id: $id, ')
          ..write('syncId: $syncId, ')
          ..write('entityType: $entityType, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('attempts: $attempts, ')
          ..write('ownerUid: $ownerUid')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, syncId, entityType, payloadJson, createdAt, attempts, ownerUid);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncOutboxData &&
          other.id == this.id &&
          other.syncId == this.syncId &&
          other.entityType == this.entityType &&
          other.payloadJson == this.payloadJson &&
          other.createdAt == this.createdAt &&
          other.attempts == this.attempts &&
          other.ownerUid == this.ownerUid);
}

class SyncOutboxCompanion extends UpdateCompanion<SyncOutboxData> {
  final Value<int> id;
  final Value<String> syncId;
  final Value<String> entityType;
  final Value<String> payloadJson;
  final Value<int> createdAt;
  final Value<int> attempts;
  final Value<String?> ownerUid;
  const SyncOutboxCompanion({
    this.id = const Value.absent(),
    this.syncId = const Value.absent(),
    this.entityType = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.attempts = const Value.absent(),
    this.ownerUid = const Value.absent(),
  });
  SyncOutboxCompanion.insert({
    this.id = const Value.absent(),
    required String syncId,
    required String entityType,
    required String payloadJson,
    required int createdAt,
    this.attempts = const Value.absent(),
    this.ownerUid = const Value.absent(),
  })  : syncId = Value(syncId),
        entityType = Value(entityType),
        payloadJson = Value(payloadJson),
        createdAt = Value(createdAt);
  static Insertable<SyncOutboxData> custom({
    Expression<int>? id,
    Expression<String>? syncId,
    Expression<String>? entityType,
    Expression<String>? payloadJson,
    Expression<int>? createdAt,
    Expression<int>? attempts,
    Expression<String>? ownerUid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (syncId != null) 'sync_id': syncId,
      if (entityType != null) 'entity_type': entityType,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (createdAt != null) 'created_at': createdAt,
      if (attempts != null) 'attempts': attempts,
      if (ownerUid != null) 'owner_uid': ownerUid,
    });
  }

  SyncOutboxCompanion copyWith(
      {Value<int>? id,
      Value<String>? syncId,
      Value<String>? entityType,
      Value<String>? payloadJson,
      Value<int>? createdAt,
      Value<int>? attempts,
      Value<String?>? ownerUid}) {
    return SyncOutboxCompanion(
      id: id ?? this.id,
      syncId: syncId ?? this.syncId,
      entityType: entityType ?? this.entityType,
      payloadJson: payloadJson ?? this.payloadJson,
      createdAt: createdAt ?? this.createdAt,
      attempts: attempts ?? this.attempts,
      ownerUid: ownerUid ?? this.ownerUid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (syncId.present) {
      map['sync_id'] = Variable<String>(syncId.value);
    }
    if (entityType.present) {
      map['entity_type'] = Variable<String>(entityType.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (ownerUid.present) {
      map['owner_uid'] = Variable<String>(ownerUid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncOutboxCompanion(')
          ..write('id: $id, ')
          ..write('syncId: $syncId, ')
          ..write('entityType: $entityType, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('attempts: $attempts, ')
          ..write('ownerUid: $ownerUid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PlayersTable players = $PlayersTable(this);
  late final $GameSessionsTable gameSessions = $GameSessionsTable(this);
  late final $SessionPlayersTable sessionPlayers = $SessionPlayersTable(this);
  late final $RoundsTable rounds = $RoundsTable(this);
  late final $ScoreEntriesTable scoreEntries = $ScoreEntriesTable(this);
  late final $PenaltyEntriesTable penaltyEntries = $PenaltyEntriesTable(this);
  late final $CustomSeriesTable customSeries = $CustomSeriesTable(this);
  late final $CustomGamesTable customGames = $CustomGamesTable(this);
  late final $AuditLogsTable auditLogs = $AuditLogsTable(this);
  late final $SyncMapTable syncMap = $SyncMapTable(this);
  late final $SyncOutboxTable syncOutbox = $SyncOutboxTable(this);
  late final Index sessionPlayersPlayerIdIdx = Index(
      'session_players_player_id_idx',
      'CREATE INDEX session_players_player_id_idx ON session_players (player_id)');
  late final Index roundsSessionRoundIdx = Index('rounds_session_round_idx',
      'CREATE UNIQUE INDEX rounds_session_round_idx ON rounds (session_id, round_index)');
  late final Index scoreEntriesSessionPlayerIdx = Index(
      'score_entries_session_player_idx',
      'CREATE INDEX score_entries_session_player_idx ON score_entries (session_player_id)');
  late final Index penaltyEntriesRoundIdx = Index('penalty_entries_round_idx',
      'CREATE INDEX penalty_entries_round_idx ON penalty_entries (round_id)');
  late final Index penaltyEntriesSessionPlayerIdx = Index(
      'penalty_entries_session_player_idx',
      'CREATE INDEX penalty_entries_session_player_idx ON penalty_entries (session_player_id)');
  late final Index auditLogsSessionIdx = Index('audit_logs_session_idx',
      'CREATE INDEX audit_logs_session_idx ON audit_logs (session_id)');
  late final PlayerDao playerDao = PlayerDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        players,
        gameSessions,
        sessionPlayers,
        rounds,
        scoreEntries,
        penaltyEntries,
        customSeries,
        customGames,
        auditLogs,
        syncMap,
        syncOutbox,
        sessionPlayersPlayerIdIdx,
        roundsSessionRoundIdx,
        scoreEntriesSessionPlayerIdx,
        penaltyEntriesRoundIdx,
        penaltyEntriesSessionPlayerIdx,
        auditLogsSessionIdx
      ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules(
        [
          WritePropagation(
            on: TableUpdateQuery.onTableName('game_sessions',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('session_players', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('players',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('session_players', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('game_sessions',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('rounds', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('rounds',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('score_entries', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('session_players',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('score_entries', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('rounds',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('penalty_entries', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('session_players',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('penalty_entries', kind: UpdateKind.delete),
            ],
          ),
          WritePropagation(
            on: TableUpdateQuery.onTableName('game_sessions',
                limitUpdateKind: UpdateKind.delete),
            result: [
              TableUpdate('audit_logs', kind: UpdateKind.delete),
            ],
          ),
        ],
      );
}

typedef $$PlayersTableCreateCompanionBuilder = PlayersCompanion Function({
  Value<int> id,
  required String firstName,
  Value<String> lastName,
  Value<int> colorIndex,
  required int createdAt,
  Value<bool> archived,
  Value<String?> linkedUid,
  Value<String?> linkedUsername,
  Value<String?> linkedCode,
});
typedef $$PlayersTableUpdateCompanionBuilder = PlayersCompanion Function({
  Value<int> id,
  Value<String> firstName,
  Value<String> lastName,
  Value<int> colorIndex,
  Value<int> createdAt,
  Value<bool> archived,
  Value<String?> linkedUid,
  Value<String?> linkedUsername,
  Value<String?> linkedCode,
});

final class $$PlayersTableReferences
    extends BaseReferences<_$AppDatabase, $PlayersTable, Player> {
  $$PlayersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SessionPlayersTable, List<SessionPlayer>>
      _sessionPlayersRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.sessionPlayers,
              aliasName: 'players__id__session_players__player_id');

  $$SessionPlayersTableProcessedTableManager get sessionPlayersRefs {
    final manager = $$SessionPlayersTableTableManager($_db, $_db.sessionPlayers)
        .filter((f) => f.playerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_sessionPlayersRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$PlayersTableFilterComposer
    extends Composer<_$AppDatabase, $PlayersTable> {
  $$PlayersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get firstName => $composableBuilder(
      column: $table.firstName, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get lastName => $composableBuilder(
      column: $table.lastName, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get colorIndex => $composableBuilder(
      column: $table.colorIndex, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get archived => $composableBuilder(
      column: $table.archived, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get linkedUid => $composableBuilder(
      column: $table.linkedUid, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get linkedUsername => $composableBuilder(
      column: $table.linkedUsername,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get linkedCode => $composableBuilder(
      column: $table.linkedCode, builder: (column) => ColumnFilters(column));

  Expression<bool> sessionPlayersRefs(
      Expression<bool> Function($$SessionPlayersTableFilterComposer f) f) {
    final $$SessionPlayersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.sessionPlayers,
        getReferencedColumn: (t) => t.playerId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SessionPlayersTableFilterComposer(
              $db: $db,
              $table: $db.sessionPlayers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$PlayersTableOrderingComposer
    extends Composer<_$AppDatabase, $PlayersTable> {
  $$PlayersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get firstName => $composableBuilder(
      column: $table.firstName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastName => $composableBuilder(
      column: $table.lastName, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get colorIndex => $composableBuilder(
      column: $table.colorIndex, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get archived => $composableBuilder(
      column: $table.archived, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get linkedUid => $composableBuilder(
      column: $table.linkedUid, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get linkedUsername => $composableBuilder(
      column: $table.linkedUsername,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get linkedCode => $composableBuilder(
      column: $table.linkedCode, builder: (column) => ColumnOrderings(column));
}

class $$PlayersTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlayersTable> {
  $$PlayersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get firstName =>
      $composableBuilder(column: $table.firstName, builder: (column) => column);

  GeneratedColumn<String> get lastName =>
      $composableBuilder(column: $table.lastName, builder: (column) => column);

  GeneratedColumn<int> get colorIndex => $composableBuilder(
      column: $table.colorIndex, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<String> get linkedUid =>
      $composableBuilder(column: $table.linkedUid, builder: (column) => column);

  GeneratedColumn<String> get linkedUsername => $composableBuilder(
      column: $table.linkedUsername, builder: (column) => column);

  GeneratedColumn<String> get linkedCode => $composableBuilder(
      column: $table.linkedCode, builder: (column) => column);

  Expression<T> sessionPlayersRefs<T extends Object>(
      Expression<T> Function($$SessionPlayersTableAnnotationComposer a) f) {
    final $$SessionPlayersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.sessionPlayers,
        getReferencedColumn: (t) => t.playerId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SessionPlayersTableAnnotationComposer(
              $db: $db,
              $table: $db.sessionPlayers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$PlayersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PlayersTable,
    Player,
    $$PlayersTableFilterComposer,
    $$PlayersTableOrderingComposer,
    $$PlayersTableAnnotationComposer,
    $$PlayersTableCreateCompanionBuilder,
    $$PlayersTableUpdateCompanionBuilder,
    (Player, $$PlayersTableReferences),
    Player,
    PrefetchHooks Function({bool sessionPlayersRefs})> {
  $$PlayersTableTableManager(_$AppDatabase db, $PlayersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlayersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlayersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlayersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> firstName = const Value.absent(),
            Value<String> lastName = const Value.absent(),
            Value<int> colorIndex = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<bool> archived = const Value.absent(),
            Value<String?> linkedUid = const Value.absent(),
            Value<String?> linkedUsername = const Value.absent(),
            Value<String?> linkedCode = const Value.absent(),
          }) =>
              PlayersCompanion(
            id: id,
            firstName: firstName,
            lastName: lastName,
            colorIndex: colorIndex,
            createdAt: createdAt,
            archived: archived,
            linkedUid: linkedUid,
            linkedUsername: linkedUsername,
            linkedCode: linkedCode,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String firstName,
            Value<String> lastName = const Value.absent(),
            Value<int> colorIndex = const Value.absent(),
            required int createdAt,
            Value<bool> archived = const Value.absent(),
            Value<String?> linkedUid = const Value.absent(),
            Value<String?> linkedUsername = const Value.absent(),
            Value<String?> linkedCode = const Value.absent(),
          }) =>
              PlayersCompanion.insert(
            id: id,
            firstName: firstName,
            lastName: lastName,
            colorIndex: colorIndex,
            createdAt: createdAt,
            archived: archived,
            linkedUid: linkedUid,
            linkedUsername: linkedUsername,
            linkedCode: linkedCode,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$PlayersTable, Player>(table),
                    $$PlayersTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({sessionPlayersRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (sessionPlayersRefs) db.sessionPlayers
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (sessionPlayersRefs)
                    await $_getPrefetchedDataByColumns<Player, $PlayersTable,
                            SessionPlayer, $SessionPlayersTable>(
                        currentTable: table,
                        referencedTable: $$PlayersTableReferences
                            ._sessionPlayersRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$PlayersTableReferences(db, table, p0)
                                .sessionPlayersRefs,
                        currentColumn: 'id',
                        referencedColumn: 'player_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$PlayersTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PlayersTable,
    Player,
    $$PlayersTableFilterComposer,
    $$PlayersTableOrderingComposer,
    $$PlayersTableAnnotationComposer,
    $$PlayersTableCreateCompanionBuilder,
    $$PlayersTableUpdateCompanionBuilder,
    (Player, $$PlayersTableReferences),
    Player,
    PrefetchHooks Function({bool sessionPlayersRefs})>;
typedef $$GameSessionsTableCreateCompanionBuilder = GameSessionsCompanion
    Function({
  Value<int> id,
  required String gameType,
  Value<String> configJson,
  Value<String> status,
  required int createdAt,
  Value<int?> finishedAt,
  Value<bool> sharingEnabled,
  Value<String?> sharedOwnerUid,
});
typedef $$GameSessionsTableUpdateCompanionBuilder = GameSessionsCompanion
    Function({
  Value<int> id,
  Value<String> gameType,
  Value<String> configJson,
  Value<String> status,
  Value<int> createdAt,
  Value<int?> finishedAt,
  Value<bool> sharingEnabled,
  Value<String?> sharedOwnerUid,
});

final class $$GameSessionsTableReferences
    extends BaseReferences<_$AppDatabase, $GameSessionsTable, GameSession> {
  $$GameSessionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SessionPlayersTable, List<SessionPlayer>>
      _sessionPlayersRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.sessionPlayers,
              aliasName: 'game_sessions__id__session_players__session_id');

  $$SessionPlayersTableProcessedTableManager get sessionPlayersRefs {
    final manager = $$SessionPlayersTableTableManager($_db, $_db.sessionPlayers)
        .filter((f) => f.sessionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_sessionPlayersRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$RoundsTable, List<Round>> _roundsRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.rounds,
          aliasName: 'game_sessions__id__rounds__session_id');

  $$RoundsTableProcessedTableManager get roundsRefs {
    final manager = $$RoundsTableTableManager($_db, $_db.rounds)
        .filter((f) => f.sessionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_roundsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$AuditLogsTable, List<AuditLog>>
      _auditLogsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.auditLogs,
              aliasName: 'game_sessions__id__audit_logs__session_id');

  $$AuditLogsTableProcessedTableManager get auditLogsRefs {
    final manager = $$AuditLogsTableTableManager($_db, $_db.auditLogs)
        .filter((f) => f.sessionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_auditLogsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$GameSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $GameSessionsTable> {
  $$GameSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get gameType => $composableBuilder(
      column: $table.gameType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get configJson => $composableBuilder(
      column: $table.configJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get finishedAt => $composableBuilder(
      column: $table.finishedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get sharingEnabled => $composableBuilder(
      column: $table.sharingEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sharedOwnerUid => $composableBuilder(
      column: $table.sharedOwnerUid,
      builder: (column) => ColumnFilters(column));

  Expression<bool> sessionPlayersRefs(
      Expression<bool> Function($$SessionPlayersTableFilterComposer f) f) {
    final $$SessionPlayersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.sessionPlayers,
        getReferencedColumn: (t) => t.sessionId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SessionPlayersTableFilterComposer(
              $db: $db,
              $table: $db.sessionPlayers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> roundsRefs(
      Expression<bool> Function($$RoundsTableFilterComposer f) f) {
    final $$RoundsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.rounds,
        getReferencedColumn: (t) => t.sessionId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RoundsTableFilterComposer(
              $db: $db,
              $table: $db.rounds,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> auditLogsRefs(
      Expression<bool> Function($$AuditLogsTableFilterComposer f) f) {
    final $$AuditLogsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.auditLogs,
        getReferencedColumn: (t) => t.sessionId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AuditLogsTableFilterComposer(
              $db: $db,
              $table: $db.auditLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$GameSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $GameSessionsTable> {
  $$GameSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get gameType => $composableBuilder(
      column: $table.gameType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get configJson => $composableBuilder(
      column: $table.configJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get finishedAt => $composableBuilder(
      column: $table.finishedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get sharingEnabled => $composableBuilder(
      column: $table.sharingEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sharedOwnerUid => $composableBuilder(
      column: $table.sharedOwnerUid,
      builder: (column) => ColumnOrderings(column));
}

class $$GameSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GameSessionsTable> {
  $$GameSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get gameType =>
      $composableBuilder(column: $table.gameType, builder: (column) => column);

  GeneratedColumn<String> get configJson => $composableBuilder(
      column: $table.configJson, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get finishedAt => $composableBuilder(
      column: $table.finishedAt, builder: (column) => column);

  GeneratedColumn<bool> get sharingEnabled => $composableBuilder(
      column: $table.sharingEnabled, builder: (column) => column);

  GeneratedColumn<String> get sharedOwnerUid => $composableBuilder(
      column: $table.sharedOwnerUid, builder: (column) => column);

  Expression<T> sessionPlayersRefs<T extends Object>(
      Expression<T> Function($$SessionPlayersTableAnnotationComposer a) f) {
    final $$SessionPlayersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.sessionPlayers,
        getReferencedColumn: (t) => t.sessionId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SessionPlayersTableAnnotationComposer(
              $db: $db,
              $table: $db.sessionPlayers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> roundsRefs<T extends Object>(
      Expression<T> Function($$RoundsTableAnnotationComposer a) f) {
    final $$RoundsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.rounds,
        getReferencedColumn: (t) => t.sessionId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RoundsTableAnnotationComposer(
              $db: $db,
              $table: $db.rounds,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> auditLogsRefs<T extends Object>(
      Expression<T> Function($$AuditLogsTableAnnotationComposer a) f) {
    final $$AuditLogsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.auditLogs,
        getReferencedColumn: (t) => t.sessionId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$AuditLogsTableAnnotationComposer(
              $db: $db,
              $table: $db.auditLogs,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$GameSessionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $GameSessionsTable,
    GameSession,
    $$GameSessionsTableFilterComposer,
    $$GameSessionsTableOrderingComposer,
    $$GameSessionsTableAnnotationComposer,
    $$GameSessionsTableCreateCompanionBuilder,
    $$GameSessionsTableUpdateCompanionBuilder,
    (GameSession, $$GameSessionsTableReferences),
    GameSession,
    PrefetchHooks Function(
        {bool sessionPlayersRefs, bool roundsRefs, bool auditLogsRefs})> {
  $$GameSessionsTableTableManager(_$AppDatabase db, $GameSessionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GameSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GameSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GameSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> gameType = const Value.absent(),
            Value<String> configJson = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int?> finishedAt = const Value.absent(),
            Value<bool> sharingEnabled = const Value.absent(),
            Value<String?> sharedOwnerUid = const Value.absent(),
          }) =>
              GameSessionsCompanion(
            id: id,
            gameType: gameType,
            configJson: configJson,
            status: status,
            createdAt: createdAt,
            finishedAt: finishedAt,
            sharingEnabled: sharingEnabled,
            sharedOwnerUid: sharedOwnerUid,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String gameType,
            Value<String> configJson = const Value.absent(),
            Value<String> status = const Value.absent(),
            required int createdAt,
            Value<int?> finishedAt = const Value.absent(),
            Value<bool> sharingEnabled = const Value.absent(),
            Value<String?> sharedOwnerUid = const Value.absent(),
          }) =>
              GameSessionsCompanion.insert(
            id: id,
            gameType: gameType,
            configJson: configJson,
            status: status,
            createdAt: createdAt,
            finishedAt: finishedAt,
            sharingEnabled: sharingEnabled,
            sharedOwnerUid: sharedOwnerUid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$GameSessionsTable, GameSession>(table),
                    $$GameSessionsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {sessionPlayersRefs = false,
              roundsRefs = false,
              auditLogsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (sessionPlayersRefs) db.sessionPlayers,
                if (roundsRefs) db.rounds,
                if (auditLogsRefs) db.auditLogs
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (sessionPlayersRefs)
                    await $_getPrefetchedDataByColumns<
                            GameSession,
                            $GameSessionsTable,
                            SessionPlayer,
                            $SessionPlayersTable>(
                        currentTable: table,
                        referencedTable: $$GameSessionsTableReferences
                            ._sessionPlayersRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$GameSessionsTableReferences(db, table, p0)
                                .sessionPlayersRefs,
                        currentColumn: 'id',
                        referencedColumn: 'session_id',
                        typedResults: items),
                  if (roundsRefs)
                    await $_getPrefetchedDataByColumns<GameSession,
                            $GameSessionsTable, Round, $RoundsTable>(
                        currentTable: table,
                        referencedTable:
                            $$GameSessionsTableReferences._roundsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$GameSessionsTableReferences(db, table, p0)
                                .roundsRefs,
                        currentColumn: 'id',
                        referencedColumn: 'session_id',
                        typedResults: items),
                  if (auditLogsRefs)
                    await $_getPrefetchedDataByColumns<GameSession,
                            $GameSessionsTable, AuditLog, $AuditLogsTable>(
                        currentTable: table,
                        referencedTable: $$GameSessionsTableReferences
                            ._auditLogsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$GameSessionsTableReferences(db, table, p0)
                                .auditLogsRefs,
                        currentColumn: 'id',
                        referencedColumn: 'session_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$GameSessionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $GameSessionsTable,
    GameSession,
    $$GameSessionsTableFilterComposer,
    $$GameSessionsTableOrderingComposer,
    $$GameSessionsTableAnnotationComposer,
    $$GameSessionsTableCreateCompanionBuilder,
    $$GameSessionsTableUpdateCompanionBuilder,
    (GameSession, $$GameSessionsTableReferences),
    GameSession,
    PrefetchHooks Function(
        {bool sessionPlayersRefs, bool roundsRefs, bool auditLogsRefs})>;
typedef $$SessionPlayersTableCreateCompanionBuilder = SessionPlayersCompanion
    Function({
  Value<int> id,
  required int sessionId,
  required int playerId,
  required int seatOrder,
  Value<int?> teamIndex,
});
typedef $$SessionPlayersTableUpdateCompanionBuilder = SessionPlayersCompanion
    Function({
  Value<int> id,
  Value<int> sessionId,
  Value<int> playerId,
  Value<int> seatOrder,
  Value<int?> teamIndex,
});

final class $$SessionPlayersTableReferences
    extends BaseReferences<_$AppDatabase, $SessionPlayersTable, SessionPlayer> {
  $$SessionPlayersTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $GameSessionsTable _sessionIdTable(_$AppDatabase db) => db.gameSessions
      .createAlias('session_players__session_id__game_sessions__id');

  $$GameSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<int>('session_id')!;

    final manager = $$GameSessionsTableTableManager($_db, $_db.gameSessions)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $PlayersTable _playerIdTable(_$AppDatabase db) =>
      db.players.createAlias('session_players__player_id__players__id');

  $$PlayersTableProcessedTableManager get playerId {
    final $_column = $_itemColumn<int>('player_id')!;

    final manager = $$PlayersTableTableManager($_db, $_db.players)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_playerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$ScoreEntriesTable, List<ScoreEntry>>
      _scoreEntriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
          db.scoreEntries,
          aliasName: 'session_players__id__score_entries__session_player_id');

  $$ScoreEntriesTableProcessedTableManager get scoreEntriesRefs {
    final manager = $$ScoreEntriesTableTableManager($_db, $_db.scoreEntries)
        .filter(
            (f) => f.sessionPlayerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_scoreEntriesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$PenaltyEntriesTable, List<PenaltyEntry>>
      _penaltyEntriesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.penaltyEntries,
              aliasName:
                  'session_players__id__penalty_entries__session_player_id');

  $$PenaltyEntriesTableProcessedTableManager get penaltyEntriesRefs {
    final manager = $$PenaltyEntriesTableTableManager($_db, $_db.penaltyEntries)
        .filter(
            (f) => f.sessionPlayerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_penaltyEntriesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$SessionPlayersTableFilterComposer
    extends Composer<_$AppDatabase, $SessionPlayersTable> {
  $$SessionPlayersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get seatOrder => $composableBuilder(
      column: $table.seatOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get teamIndex => $composableBuilder(
      column: $table.teamIndex, builder: (column) => ColumnFilters(column));

  $$GameSessionsTableFilterComposer get sessionId {
    final $$GameSessionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sessionId,
        referencedTable: $db.gameSessions,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GameSessionsTableFilterComposer(
              $db: $db,
              $table: $db.gameSessions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$PlayersTableFilterComposer get playerId {
    final $$PlayersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.playerId,
        referencedTable: $db.players,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PlayersTableFilterComposer(
              $db: $db,
              $table: $db.players,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> scoreEntriesRefs(
      Expression<bool> Function($$ScoreEntriesTableFilterComposer f) f) {
    final $$ScoreEntriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.scoreEntries,
        getReferencedColumn: (t) => t.sessionPlayerId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ScoreEntriesTableFilterComposer(
              $db: $db,
              $table: $db.scoreEntries,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> penaltyEntriesRefs(
      Expression<bool> Function($$PenaltyEntriesTableFilterComposer f) f) {
    final $$PenaltyEntriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.penaltyEntries,
        getReferencedColumn: (t) => t.sessionPlayerId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PenaltyEntriesTableFilterComposer(
              $db: $db,
              $table: $db.penaltyEntries,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$SessionPlayersTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionPlayersTable> {
  $$SessionPlayersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get seatOrder => $composableBuilder(
      column: $table.seatOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get teamIndex => $composableBuilder(
      column: $table.teamIndex, builder: (column) => ColumnOrderings(column));

  $$GameSessionsTableOrderingComposer get sessionId {
    final $$GameSessionsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sessionId,
        referencedTable: $db.gameSessions,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GameSessionsTableOrderingComposer(
              $db: $db,
              $table: $db.gameSessions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$PlayersTableOrderingComposer get playerId {
    final $$PlayersTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.playerId,
        referencedTable: $db.players,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PlayersTableOrderingComposer(
              $db: $db,
              $table: $db.players,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$SessionPlayersTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionPlayersTable> {
  $$SessionPlayersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get seatOrder =>
      $composableBuilder(column: $table.seatOrder, builder: (column) => column);

  GeneratedColumn<int> get teamIndex =>
      $composableBuilder(column: $table.teamIndex, builder: (column) => column);

  $$GameSessionsTableAnnotationComposer get sessionId {
    final $$GameSessionsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sessionId,
        referencedTable: $db.gameSessions,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GameSessionsTableAnnotationComposer(
              $db: $db,
              $table: $db.gameSessions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$PlayersTableAnnotationComposer get playerId {
    final $$PlayersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.playerId,
        referencedTable: $db.players,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PlayersTableAnnotationComposer(
              $db: $db,
              $table: $db.players,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> scoreEntriesRefs<T extends Object>(
      Expression<T> Function($$ScoreEntriesTableAnnotationComposer a) f) {
    final $$ScoreEntriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.scoreEntries,
        getReferencedColumn: (t) => t.sessionPlayerId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ScoreEntriesTableAnnotationComposer(
              $db: $db,
              $table: $db.scoreEntries,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> penaltyEntriesRefs<T extends Object>(
      Expression<T> Function($$PenaltyEntriesTableAnnotationComposer a) f) {
    final $$PenaltyEntriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.penaltyEntries,
        getReferencedColumn: (t) => t.sessionPlayerId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PenaltyEntriesTableAnnotationComposer(
              $db: $db,
              $table: $db.penaltyEntries,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$SessionPlayersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SessionPlayersTable,
    SessionPlayer,
    $$SessionPlayersTableFilterComposer,
    $$SessionPlayersTableOrderingComposer,
    $$SessionPlayersTableAnnotationComposer,
    $$SessionPlayersTableCreateCompanionBuilder,
    $$SessionPlayersTableUpdateCompanionBuilder,
    (SessionPlayer, $$SessionPlayersTableReferences),
    SessionPlayer,
    PrefetchHooks Function(
        {bool sessionId,
        bool playerId,
        bool scoreEntriesRefs,
        bool penaltyEntriesRefs})> {
  $$SessionPlayersTableTableManager(
      _$AppDatabase db, $SessionPlayersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionPlayersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionPlayersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionPlayersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> sessionId = const Value.absent(),
            Value<int> playerId = const Value.absent(),
            Value<int> seatOrder = const Value.absent(),
            Value<int?> teamIndex = const Value.absent(),
          }) =>
              SessionPlayersCompanion(
            id: id,
            sessionId: sessionId,
            playerId: playerId,
            seatOrder: seatOrder,
            teamIndex: teamIndex,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int sessionId,
            required int playerId,
            required int seatOrder,
            Value<int?> teamIndex = const Value.absent(),
          }) =>
              SessionPlayersCompanion.insert(
            id: id,
            sessionId: sessionId,
            playerId: playerId,
            seatOrder: seatOrder,
            teamIndex: teamIndex,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$SessionPlayersTable, SessionPlayer>(table),
                    $$SessionPlayersTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {sessionId = false,
              playerId = false,
              scoreEntriesRefs = false,
              penaltyEntriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (scoreEntriesRefs) db.scoreEntries,
                if (penaltyEntriesRefs) db.penaltyEntries
              ],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (sessionId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.sessionId,
                    referencedTable:
                        $$SessionPlayersTableReferences._sessionIdTable(db),
                    referencedColumn:
                        $$SessionPlayersTableReferences._sessionIdTable(db).id,
                  ) as T;
                }
                if (playerId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.playerId,
                    referencedTable:
                        $$SessionPlayersTableReferences._playerIdTable(db),
                    referencedColumn:
                        $$SessionPlayersTableReferences._playerIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (scoreEntriesRefs)
                    await $_getPrefetchedDataByColumns<
                            SessionPlayer,
                            $SessionPlayersTable,
                            ScoreEntry,
                            $ScoreEntriesTable>(
                        currentTable: table,
                        referencedTable: $$SessionPlayersTableReferences
                            ._scoreEntriesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$SessionPlayersTableReferences(db, table, p0)
                                .scoreEntriesRefs,
                        currentColumn: 'id',
                        referencedColumn: 'session_player_id',
                        typedResults: items),
                  if (penaltyEntriesRefs)
                    await $_getPrefetchedDataByColumns<
                            SessionPlayer,
                            $SessionPlayersTable,
                            PenaltyEntry,
                            $PenaltyEntriesTable>(
                        currentTable: table,
                        referencedTable: $$SessionPlayersTableReferences
                            ._penaltyEntriesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$SessionPlayersTableReferences(db, table, p0)
                                .penaltyEntriesRefs,
                        currentColumn: 'id',
                        referencedColumn: 'session_player_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$SessionPlayersTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SessionPlayersTable,
    SessionPlayer,
    $$SessionPlayersTableFilterComposer,
    $$SessionPlayersTableOrderingComposer,
    $$SessionPlayersTableAnnotationComposer,
    $$SessionPlayersTableCreateCompanionBuilder,
    $$SessionPlayersTableUpdateCompanionBuilder,
    (SessionPlayer, $$SessionPlayersTableReferences),
    SessionPlayer,
    PrefetchHooks Function(
        {bool sessionId,
        bool playerId,
        bool scoreEntriesRefs,
        bool penaltyEntriesRefs})>;
typedef $$RoundsTableCreateCompanionBuilder = RoundsCompanion Function({
  Value<int> id,
  required int sessionId,
  required int roundIndex,
  Value<String> metaJson,
  Value<String?> note,
  required int createdAt,
});
typedef $$RoundsTableUpdateCompanionBuilder = RoundsCompanion Function({
  Value<int> id,
  Value<int> sessionId,
  Value<int> roundIndex,
  Value<String> metaJson,
  Value<String?> note,
  Value<int> createdAt,
});

final class $$RoundsTableReferences
    extends BaseReferences<_$AppDatabase, $RoundsTable, Round> {
  $$RoundsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $GameSessionsTable _sessionIdTable(_$AppDatabase db) =>
      db.gameSessions.createAlias('rounds__session_id__game_sessions__id');

  $$GameSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<int>('session_id')!;

    final manager = $$GameSessionsTableTableManager($_db, $_db.gameSessions)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$ScoreEntriesTable, List<ScoreEntry>>
      _scoreEntriesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.scoreEntries,
              aliasName: 'rounds__id__score_entries__round_id');

  $$ScoreEntriesTableProcessedTableManager get scoreEntriesRefs {
    final manager = $$ScoreEntriesTableTableManager($_db, $_db.scoreEntries)
        .filter((f) => f.roundId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_scoreEntriesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$PenaltyEntriesTable, List<PenaltyEntry>>
      _penaltyEntriesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.penaltyEntries,
              aliasName: 'rounds__id__penalty_entries__round_id');

  $$PenaltyEntriesTableProcessedTableManager get penaltyEntriesRefs {
    final manager = $$PenaltyEntriesTableTableManager($_db, $_db.penaltyEntries)
        .filter((f) => f.roundId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_penaltyEntriesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$RoundsTableFilterComposer
    extends Composer<_$AppDatabase, $RoundsTable> {
  $$RoundsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get roundIndex => $composableBuilder(
      column: $table.roundIndex, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get metaJson => $composableBuilder(
      column: $table.metaJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $$GameSessionsTableFilterComposer get sessionId {
    final $$GameSessionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sessionId,
        referencedTable: $db.gameSessions,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GameSessionsTableFilterComposer(
              $db: $db,
              $table: $db.gameSessions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> scoreEntriesRefs(
      Expression<bool> Function($$ScoreEntriesTableFilterComposer f) f) {
    final $$ScoreEntriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.scoreEntries,
        getReferencedColumn: (t) => t.roundId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ScoreEntriesTableFilterComposer(
              $db: $db,
              $table: $db.scoreEntries,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> penaltyEntriesRefs(
      Expression<bool> Function($$PenaltyEntriesTableFilterComposer f) f) {
    final $$PenaltyEntriesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.penaltyEntries,
        getReferencedColumn: (t) => t.roundId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PenaltyEntriesTableFilterComposer(
              $db: $db,
              $table: $db.penaltyEntries,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$RoundsTableOrderingComposer
    extends Composer<_$AppDatabase, $RoundsTable> {
  $$RoundsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get roundIndex => $composableBuilder(
      column: $table.roundIndex, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get metaJson => $composableBuilder(
      column: $table.metaJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $$GameSessionsTableOrderingComposer get sessionId {
    final $$GameSessionsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sessionId,
        referencedTable: $db.gameSessions,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GameSessionsTableOrderingComposer(
              $db: $db,
              $table: $db.gameSessions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$RoundsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoundsTable> {
  $$RoundsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get roundIndex => $composableBuilder(
      column: $table.roundIndex, builder: (column) => column);

  GeneratedColumn<String> get metaJson =>
      $composableBuilder(column: $table.metaJson, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$GameSessionsTableAnnotationComposer get sessionId {
    final $$GameSessionsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sessionId,
        referencedTable: $db.gameSessions,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GameSessionsTableAnnotationComposer(
              $db: $db,
              $table: $db.gameSessions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> scoreEntriesRefs<T extends Object>(
      Expression<T> Function($$ScoreEntriesTableAnnotationComposer a) f) {
    final $$ScoreEntriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.scoreEntries,
        getReferencedColumn: (t) => t.roundId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$ScoreEntriesTableAnnotationComposer(
              $db: $db,
              $table: $db.scoreEntries,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> penaltyEntriesRefs<T extends Object>(
      Expression<T> Function($$PenaltyEntriesTableAnnotationComposer a) f) {
    final $$PenaltyEntriesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.penaltyEntries,
        getReferencedColumn: (t) => t.roundId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PenaltyEntriesTableAnnotationComposer(
              $db: $db,
              $table: $db.penaltyEntries,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$RoundsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RoundsTable,
    Round,
    $$RoundsTableFilterComposer,
    $$RoundsTableOrderingComposer,
    $$RoundsTableAnnotationComposer,
    $$RoundsTableCreateCompanionBuilder,
    $$RoundsTableUpdateCompanionBuilder,
    (Round, $$RoundsTableReferences),
    Round,
    PrefetchHooks Function(
        {bool sessionId, bool scoreEntriesRefs, bool penaltyEntriesRefs})> {
  $$RoundsTableTableManager(_$AppDatabase db, $RoundsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoundsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoundsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoundsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> sessionId = const Value.absent(),
            Value<int> roundIndex = const Value.absent(),
            Value<String> metaJson = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
          }) =>
              RoundsCompanion(
            id: id,
            sessionId: sessionId,
            roundIndex: roundIndex,
            metaJson: metaJson,
            note: note,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int sessionId,
            required int roundIndex,
            Value<String> metaJson = const Value.absent(),
            Value<String?> note = const Value.absent(),
            required int createdAt,
          }) =>
              RoundsCompanion.insert(
            id: id,
            sessionId: sessionId,
            roundIndex: roundIndex,
            metaJson: metaJson,
            note: note,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$RoundsTable, Round>(table),
                    $$RoundsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {sessionId = false,
              scoreEntriesRefs = false,
              penaltyEntriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (scoreEntriesRefs) db.scoreEntries,
                if (penaltyEntriesRefs) db.penaltyEntries
              ],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (sessionId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.sessionId,
                    referencedTable:
                        $$RoundsTableReferences._sessionIdTable(db),
                    referencedColumn:
                        $$RoundsTableReferences._sessionIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (scoreEntriesRefs)
                    await $_getPrefetchedDataByColumns<Round, $RoundsTable,
                            ScoreEntry, $ScoreEntriesTable>(
                        currentTable: table,
                        referencedTable:
                            $$RoundsTableReferences._scoreEntriesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$RoundsTableReferences(db, table, p0)
                                .scoreEntriesRefs,
                        currentColumn: 'id',
                        referencedColumn: 'round_id',
                        typedResults: items),
                  if (penaltyEntriesRefs)
                    await $_getPrefetchedDataByColumns<Round, $RoundsTable,
                            PenaltyEntry, $PenaltyEntriesTable>(
                        currentTable: table,
                        referencedTable: $$RoundsTableReferences
                            ._penaltyEntriesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$RoundsTableReferences(db, table, p0)
                                .penaltyEntriesRefs,
                        currentColumn: 'id',
                        referencedColumn: 'round_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$RoundsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $RoundsTable,
    Round,
    $$RoundsTableFilterComposer,
    $$RoundsTableOrderingComposer,
    $$RoundsTableAnnotationComposer,
    $$RoundsTableCreateCompanionBuilder,
    $$RoundsTableUpdateCompanionBuilder,
    (Round, $$RoundsTableReferences),
    Round,
    PrefetchHooks Function(
        {bool sessionId, bool scoreEntriesRefs, bool penaltyEntriesRefs})>;
typedef $$ScoreEntriesTableCreateCompanionBuilder = ScoreEntriesCompanion
    Function({
  Value<int> id,
  required int roundId,
  required int sessionPlayerId,
  required int points,
  Value<String> breakdownJson,
  required int createdAt,
  required int updatedAt,
});
typedef $$ScoreEntriesTableUpdateCompanionBuilder = ScoreEntriesCompanion
    Function({
  Value<int> id,
  Value<int> roundId,
  Value<int> sessionPlayerId,
  Value<int> points,
  Value<String> breakdownJson,
  Value<int> createdAt,
  Value<int> updatedAt,
});

final class $$ScoreEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $ScoreEntriesTable, ScoreEntry> {
  $$ScoreEntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RoundsTable _roundIdTable(_$AppDatabase db) =>
      db.rounds.createAlias('score_entries__round_id__rounds__id');

  $$RoundsTableProcessedTableManager get roundId {
    final $_column = $_itemColumn<int>('round_id')!;

    final manager = $$RoundsTableTableManager($_db, $_db.rounds)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_roundIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $SessionPlayersTable _sessionPlayerIdTable(_$AppDatabase db) =>
      db.sessionPlayers
          .createAlias('score_entries__session_player_id__session_players__id');

  $$SessionPlayersTableProcessedTableManager get sessionPlayerId {
    final $_column = $_itemColumn<int>('session_player_id')!;

    final manager = $$SessionPlayersTableTableManager($_db, $_db.sessionPlayers)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionPlayerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$ScoreEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $ScoreEntriesTable> {
  $$ScoreEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get points => $composableBuilder(
      column: $table.points, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get breakdownJson => $composableBuilder(
      column: $table.breakdownJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  $$RoundsTableFilterComposer get roundId {
    final $$RoundsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.roundId,
        referencedTable: $db.rounds,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RoundsTableFilterComposer(
              $db: $db,
              $table: $db.rounds,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SessionPlayersTableFilterComposer get sessionPlayerId {
    final $$SessionPlayersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sessionPlayerId,
        referencedTable: $db.sessionPlayers,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SessionPlayersTableFilterComposer(
              $db: $db,
              $table: $db.sessionPlayers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ScoreEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ScoreEntriesTable> {
  $$ScoreEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get points => $composableBuilder(
      column: $table.points, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get breakdownJson => $composableBuilder(
      column: $table.breakdownJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  $$RoundsTableOrderingComposer get roundId {
    final $$RoundsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.roundId,
        referencedTable: $db.rounds,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RoundsTableOrderingComposer(
              $db: $db,
              $table: $db.rounds,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SessionPlayersTableOrderingComposer get sessionPlayerId {
    final $$SessionPlayersTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sessionPlayerId,
        referencedTable: $db.sessionPlayers,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SessionPlayersTableOrderingComposer(
              $db: $db,
              $table: $db.sessionPlayers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ScoreEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScoreEntriesTable> {
  $$ScoreEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get points =>
      $composableBuilder(column: $table.points, builder: (column) => column);

  GeneratedColumn<String> get breakdownJson => $composableBuilder(
      column: $table.breakdownJson, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$RoundsTableAnnotationComposer get roundId {
    final $$RoundsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.roundId,
        referencedTable: $db.rounds,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RoundsTableAnnotationComposer(
              $db: $db,
              $table: $db.rounds,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SessionPlayersTableAnnotationComposer get sessionPlayerId {
    final $$SessionPlayersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sessionPlayerId,
        referencedTable: $db.sessionPlayers,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SessionPlayersTableAnnotationComposer(
              $db: $db,
              $table: $db.sessionPlayers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$ScoreEntriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ScoreEntriesTable,
    ScoreEntry,
    $$ScoreEntriesTableFilterComposer,
    $$ScoreEntriesTableOrderingComposer,
    $$ScoreEntriesTableAnnotationComposer,
    $$ScoreEntriesTableCreateCompanionBuilder,
    $$ScoreEntriesTableUpdateCompanionBuilder,
    (ScoreEntry, $$ScoreEntriesTableReferences),
    ScoreEntry,
    PrefetchHooks Function({bool roundId, bool sessionPlayerId})> {
  $$ScoreEntriesTableTableManager(_$AppDatabase db, $ScoreEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScoreEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScoreEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ScoreEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> roundId = const Value.absent(),
            Value<int> sessionPlayerId = const Value.absent(),
            Value<int> points = const Value.absent(),
            Value<String> breakdownJson = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
          }) =>
              ScoreEntriesCompanion(
            id: id,
            roundId: roundId,
            sessionPlayerId: sessionPlayerId,
            points: points,
            breakdownJson: breakdownJson,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int roundId,
            required int sessionPlayerId,
            required int points,
            Value<String> breakdownJson = const Value.absent(),
            required int createdAt,
            required int updatedAt,
          }) =>
              ScoreEntriesCompanion.insert(
            id: id,
            roundId: roundId,
            sessionPlayerId: sessionPlayerId,
            points: points,
            breakdownJson: breakdownJson,
            createdAt: createdAt,
            updatedAt: updatedAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$ScoreEntriesTable, ScoreEntry>(table),
                    $$ScoreEntriesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({roundId = false, sessionPlayerId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (roundId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.roundId,
                    referencedTable:
                        $$ScoreEntriesTableReferences._roundIdTable(db),
                    referencedColumn:
                        $$ScoreEntriesTableReferences._roundIdTable(db).id,
                  ) as T;
                }
                if (sessionPlayerId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.sessionPlayerId,
                    referencedTable:
                        $$ScoreEntriesTableReferences._sessionPlayerIdTable(db),
                    referencedColumn: $$ScoreEntriesTableReferences
                        ._sessionPlayerIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$ScoreEntriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ScoreEntriesTable,
    ScoreEntry,
    $$ScoreEntriesTableFilterComposer,
    $$ScoreEntriesTableOrderingComposer,
    $$ScoreEntriesTableAnnotationComposer,
    $$ScoreEntriesTableCreateCompanionBuilder,
    $$ScoreEntriesTableUpdateCompanionBuilder,
    (ScoreEntry, $$ScoreEntriesTableReferences),
    ScoreEntry,
    PrefetchHooks Function({bool roundId, bool sessionPlayerId})>;
typedef $$PenaltyEntriesTableCreateCompanionBuilder = PenaltyEntriesCompanion
    Function({
  Value<int> id,
  required int roundId,
  required int sessionPlayerId,
  required String typeKey,
  required String label,
  required int points,
  required int createdAt,
});
typedef $$PenaltyEntriesTableUpdateCompanionBuilder = PenaltyEntriesCompanion
    Function({
  Value<int> id,
  Value<int> roundId,
  Value<int> sessionPlayerId,
  Value<String> typeKey,
  Value<String> label,
  Value<int> points,
  Value<int> createdAt,
});

final class $$PenaltyEntriesTableReferences
    extends BaseReferences<_$AppDatabase, $PenaltyEntriesTable, PenaltyEntry> {
  $$PenaltyEntriesTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $RoundsTable _roundIdTable(_$AppDatabase db) =>
      db.rounds.createAlias('penalty_entries__round_id__rounds__id');

  $$RoundsTableProcessedTableManager get roundId {
    final $_column = $_itemColumn<int>('round_id')!;

    final manager = $$RoundsTableTableManager($_db, $_db.rounds)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_roundIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $SessionPlayersTable _sessionPlayerIdTable(_$AppDatabase db) => db
      .sessionPlayers
      .createAlias('penalty_entries__session_player_id__session_players__id');

  $$SessionPlayersTableProcessedTableManager get sessionPlayerId {
    final $_column = $_itemColumn<int>('session_player_id')!;

    final manager = $$SessionPlayersTableTableManager($_db, $_db.sessionPlayers)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionPlayerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$PenaltyEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $PenaltyEntriesTable> {
  $$PenaltyEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get typeKey => $composableBuilder(
      column: $table.typeKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get label => $composableBuilder(
      column: $table.label, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get points => $composableBuilder(
      column: $table.points, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $$RoundsTableFilterComposer get roundId {
    final $$RoundsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.roundId,
        referencedTable: $db.rounds,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RoundsTableFilterComposer(
              $db: $db,
              $table: $db.rounds,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SessionPlayersTableFilterComposer get sessionPlayerId {
    final $$SessionPlayersTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sessionPlayerId,
        referencedTable: $db.sessionPlayers,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SessionPlayersTableFilterComposer(
              $db: $db,
              $table: $db.sessionPlayers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PenaltyEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $PenaltyEntriesTable> {
  $$PenaltyEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get typeKey => $composableBuilder(
      column: $table.typeKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get label => $composableBuilder(
      column: $table.label, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get points => $composableBuilder(
      column: $table.points, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $$RoundsTableOrderingComposer get roundId {
    final $$RoundsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.roundId,
        referencedTable: $db.rounds,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RoundsTableOrderingComposer(
              $db: $db,
              $table: $db.rounds,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SessionPlayersTableOrderingComposer get sessionPlayerId {
    final $$SessionPlayersTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sessionPlayerId,
        referencedTable: $db.sessionPlayers,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SessionPlayersTableOrderingComposer(
              $db: $db,
              $table: $db.sessionPlayers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PenaltyEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PenaltyEntriesTable> {
  $$PenaltyEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get typeKey =>
      $composableBuilder(column: $table.typeKey, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get points =>
      $composableBuilder(column: $table.points, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$RoundsTableAnnotationComposer get roundId {
    final $$RoundsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.roundId,
        referencedTable: $db.rounds,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RoundsTableAnnotationComposer(
              $db: $db,
              $table: $db.rounds,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$SessionPlayersTableAnnotationComposer get sessionPlayerId {
    final $$SessionPlayersTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sessionPlayerId,
        referencedTable: $db.sessionPlayers,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$SessionPlayersTableAnnotationComposer(
              $db: $db,
              $table: $db.sessionPlayers,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PenaltyEntriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PenaltyEntriesTable,
    PenaltyEntry,
    $$PenaltyEntriesTableFilterComposer,
    $$PenaltyEntriesTableOrderingComposer,
    $$PenaltyEntriesTableAnnotationComposer,
    $$PenaltyEntriesTableCreateCompanionBuilder,
    $$PenaltyEntriesTableUpdateCompanionBuilder,
    (PenaltyEntry, $$PenaltyEntriesTableReferences),
    PenaltyEntry,
    PrefetchHooks Function({bool roundId, bool sessionPlayerId})> {
  $$PenaltyEntriesTableTableManager(
      _$AppDatabase db, $PenaltyEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PenaltyEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PenaltyEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PenaltyEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> roundId = const Value.absent(),
            Value<int> sessionPlayerId = const Value.absent(),
            Value<String> typeKey = const Value.absent(),
            Value<String> label = const Value.absent(),
            Value<int> points = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
          }) =>
              PenaltyEntriesCompanion(
            id: id,
            roundId: roundId,
            sessionPlayerId: sessionPlayerId,
            typeKey: typeKey,
            label: label,
            points: points,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int roundId,
            required int sessionPlayerId,
            required String typeKey,
            required String label,
            required int points,
            required int createdAt,
          }) =>
              PenaltyEntriesCompanion.insert(
            id: id,
            roundId: roundId,
            sessionPlayerId: sessionPlayerId,
            typeKey: typeKey,
            label: label,
            points: points,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$PenaltyEntriesTable, PenaltyEntry>(table),
                    $$PenaltyEntriesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({roundId = false, sessionPlayerId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (roundId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.roundId,
                    referencedTable:
                        $$PenaltyEntriesTableReferences._roundIdTable(db),
                    referencedColumn:
                        $$PenaltyEntriesTableReferences._roundIdTable(db).id,
                  ) as T;
                }
                if (sessionPlayerId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.sessionPlayerId,
                    referencedTable: $$PenaltyEntriesTableReferences
                        ._sessionPlayerIdTable(db),
                    referencedColumn: $$PenaltyEntriesTableReferences
                        ._sessionPlayerIdTable(db)
                        .id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$PenaltyEntriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PenaltyEntriesTable,
    PenaltyEntry,
    $$PenaltyEntriesTableFilterComposer,
    $$PenaltyEntriesTableOrderingComposer,
    $$PenaltyEntriesTableAnnotationComposer,
    $$PenaltyEntriesTableCreateCompanionBuilder,
    $$PenaltyEntriesTableUpdateCompanionBuilder,
    (PenaltyEntry, $$PenaltyEntriesTableReferences),
    PenaltyEntry,
    PrefetchHooks Function({bool roundId, bool sessionPlayerId})>;
typedef $$CustomSeriesTableCreateCompanionBuilder = CustomSeriesCompanion
    Function({
  Value<int> id,
  required String name,
  required String taskKeysJson,
  required int createdAt,
});
typedef $$CustomSeriesTableUpdateCompanionBuilder = CustomSeriesCompanion
    Function({
  Value<int> id,
  Value<String> name,
  Value<String> taskKeysJson,
  Value<int> createdAt,
});

class $$CustomSeriesTableFilterComposer
    extends Composer<_$AppDatabase, $CustomSeriesTable> {
  $$CustomSeriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get taskKeysJson => $composableBuilder(
      column: $table.taskKeysJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$CustomSeriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomSeriesTable> {
  $$CustomSeriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get taskKeysJson => $composableBuilder(
      column: $table.taskKeysJson,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$CustomSeriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomSeriesTable> {
  $$CustomSeriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get taskKeysJson => $composableBuilder(
      column: $table.taskKeysJson, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CustomSeriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CustomSeriesTable,
    CustomSery,
    $$CustomSeriesTableFilterComposer,
    $$CustomSeriesTableOrderingComposer,
    $$CustomSeriesTableAnnotationComposer,
    $$CustomSeriesTableCreateCompanionBuilder,
    $$CustomSeriesTableUpdateCompanionBuilder,
    (CustomSery, BaseReferences<_$AppDatabase, $CustomSeriesTable, CustomSery>),
    CustomSery,
    PrefetchHooks Function()> {
  $$CustomSeriesTableTableManager(_$AppDatabase db, $CustomSeriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomSeriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomSeriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomSeriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> taskKeysJson = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
          }) =>
              CustomSeriesCompanion(
            id: id,
            name: name,
            taskKeysJson: taskKeysJson,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            required String taskKeysJson,
            required int createdAt,
          }) =>
              CustomSeriesCompanion.insert(
            id: id,
            name: name,
            taskKeysJson: taskKeysJson,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CustomSeriesTable, CustomSery>(table),
                    BaseReferences<_$AppDatabase, $CustomSeriesTable,
                        CustomSery>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CustomSeriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CustomSeriesTable,
    CustomSery,
    $$CustomSeriesTableFilterComposer,
    $$CustomSeriesTableOrderingComposer,
    $$CustomSeriesTableAnnotationComposer,
    $$CustomSeriesTableCreateCompanionBuilder,
    $$CustomSeriesTableUpdateCompanionBuilder,
    (CustomSery, BaseReferences<_$AppDatabase, $CustomSeriesTable, CustomSery>),
    CustomSery,
    PrefetchHooks Function()>;
typedef $$CustomGamesTableCreateCompanionBuilder = CustomGamesCompanion
    Function({
  Value<int> id,
  required String name,
  required String configJson,
  required int createdAt,
});
typedef $$CustomGamesTableUpdateCompanionBuilder = CustomGamesCompanion
    Function({
  Value<int> id,
  Value<String> name,
  Value<String> configJson,
  Value<int> createdAt,
});

class $$CustomGamesTableFilterComposer
    extends Composer<_$AppDatabase, $CustomGamesTable> {
  $$CustomGamesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get configJson => $composableBuilder(
      column: $table.configJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$CustomGamesTableOrderingComposer
    extends Composer<_$AppDatabase, $CustomGamesTable> {
  $$CustomGamesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get configJson => $composableBuilder(
      column: $table.configJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$CustomGamesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CustomGamesTable> {
  $$CustomGamesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get configJson => $composableBuilder(
      column: $table.configJson, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$CustomGamesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CustomGamesTable,
    CustomGame,
    $$CustomGamesTableFilterComposer,
    $$CustomGamesTableOrderingComposer,
    $$CustomGamesTableAnnotationComposer,
    $$CustomGamesTableCreateCompanionBuilder,
    $$CustomGamesTableUpdateCompanionBuilder,
    (CustomGame, BaseReferences<_$AppDatabase, $CustomGamesTable, CustomGame>),
    CustomGame,
    PrefetchHooks Function()> {
  $$CustomGamesTableTableManager(_$AppDatabase db, $CustomGamesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomGamesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomGamesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomGamesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> configJson = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
          }) =>
              CustomGamesCompanion(
            id: id,
            name: name,
            configJson: configJson,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            required String configJson,
            required int createdAt,
          }) =>
              CustomGamesCompanion.insert(
            id: id,
            name: name,
            configJson: configJson,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CustomGamesTable, CustomGame>(table),
                    BaseReferences<_$AppDatabase, $CustomGamesTable,
                        CustomGame>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CustomGamesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CustomGamesTable,
    CustomGame,
    $$CustomGamesTableFilterComposer,
    $$CustomGamesTableOrderingComposer,
    $$CustomGamesTableAnnotationComposer,
    $$CustomGamesTableCreateCompanionBuilder,
    $$CustomGamesTableUpdateCompanionBuilder,
    (CustomGame, BaseReferences<_$AppDatabase, $CustomGamesTable, CustomGame>),
    CustomGame,
    PrefetchHooks Function()>;
typedef $$AuditLogsTableCreateCompanionBuilder = AuditLogsCompanion Function({
  Value<int> id,
  required int sessionId,
  required int roundIndex,
  required int playerId,
  required String field,
  required int oldPoints,
  required int newPoints,
  required int createdAt,
});
typedef $$AuditLogsTableUpdateCompanionBuilder = AuditLogsCompanion Function({
  Value<int> id,
  Value<int> sessionId,
  Value<int> roundIndex,
  Value<int> playerId,
  Value<String> field,
  Value<int> oldPoints,
  Value<int> newPoints,
  Value<int> createdAt,
});

final class $$AuditLogsTableReferences
    extends BaseReferences<_$AppDatabase, $AuditLogsTable, AuditLog> {
  $$AuditLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $GameSessionsTable _sessionIdTable(_$AppDatabase db) =>
      db.gameSessions.createAlias('audit_logs__session_id__game_sessions__id');

  $$GameSessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<int>('session_id')!;

    final manager = $$GameSessionsTableTableManager($_db, $_db.gameSessions)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$AuditLogsTableFilterComposer
    extends Composer<_$AppDatabase, $AuditLogsTable> {
  $$AuditLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get roundIndex => $composableBuilder(
      column: $table.roundIndex, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get playerId => $composableBuilder(
      column: $table.playerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get field => $composableBuilder(
      column: $table.field, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get oldPoints => $composableBuilder(
      column: $table.oldPoints, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get newPoints => $composableBuilder(
      column: $table.newPoints, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  $$GameSessionsTableFilterComposer get sessionId {
    final $$GameSessionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sessionId,
        referencedTable: $db.gameSessions,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GameSessionsTableFilterComposer(
              $db: $db,
              $table: $db.gameSessions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$AuditLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $AuditLogsTable> {
  $$AuditLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get roundIndex => $composableBuilder(
      column: $table.roundIndex, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get playerId => $composableBuilder(
      column: $table.playerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get field => $composableBuilder(
      column: $table.field, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get oldPoints => $composableBuilder(
      column: $table.oldPoints, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get newPoints => $composableBuilder(
      column: $table.newPoints, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  $$GameSessionsTableOrderingComposer get sessionId {
    final $$GameSessionsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sessionId,
        referencedTable: $db.gameSessions,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GameSessionsTableOrderingComposer(
              $db: $db,
              $table: $db.gameSessions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$AuditLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AuditLogsTable> {
  $$AuditLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get roundIndex => $composableBuilder(
      column: $table.roundIndex, builder: (column) => column);

  GeneratedColumn<int> get playerId =>
      $composableBuilder(column: $table.playerId, builder: (column) => column);

  GeneratedColumn<String> get field =>
      $composableBuilder(column: $table.field, builder: (column) => column);

  GeneratedColumn<int> get oldPoints =>
      $composableBuilder(column: $table.oldPoints, builder: (column) => column);

  GeneratedColumn<int> get newPoints =>
      $composableBuilder(column: $table.newPoints, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$GameSessionsTableAnnotationComposer get sessionId {
    final $$GameSessionsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.sessionId,
        referencedTable: $db.gameSessions,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$GameSessionsTableAnnotationComposer(
              $db: $db,
              $table: $db.gameSessions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$AuditLogsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AuditLogsTable,
    AuditLog,
    $$AuditLogsTableFilterComposer,
    $$AuditLogsTableOrderingComposer,
    $$AuditLogsTableAnnotationComposer,
    $$AuditLogsTableCreateCompanionBuilder,
    $$AuditLogsTableUpdateCompanionBuilder,
    (AuditLog, $$AuditLogsTableReferences),
    AuditLog,
    PrefetchHooks Function({bool sessionId})> {
  $$AuditLogsTableTableManager(_$AppDatabase db, $AuditLogsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AuditLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AuditLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AuditLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> sessionId = const Value.absent(),
            Value<int> roundIndex = const Value.absent(),
            Value<int> playerId = const Value.absent(),
            Value<String> field = const Value.absent(),
            Value<int> oldPoints = const Value.absent(),
            Value<int> newPoints = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
          }) =>
              AuditLogsCompanion(
            id: id,
            sessionId: sessionId,
            roundIndex: roundIndex,
            playerId: playerId,
            field: field,
            oldPoints: oldPoints,
            newPoints: newPoints,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int sessionId,
            required int roundIndex,
            required int playerId,
            required String field,
            required int oldPoints,
            required int newPoints,
            required int createdAt,
          }) =>
              AuditLogsCompanion.insert(
            id: id,
            sessionId: sessionId,
            roundIndex: roundIndex,
            playerId: playerId,
            field: field,
            oldPoints: oldPoints,
            newPoints: newPoints,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$AuditLogsTable, AuditLog>(table),
                    $$AuditLogsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (sessionId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.sessionId,
                    referencedTable:
                        $$AuditLogsTableReferences._sessionIdTable(db),
                    referencedColumn:
                        $$AuditLogsTableReferences._sessionIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$AuditLogsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AuditLogsTable,
    AuditLog,
    $$AuditLogsTableFilterComposer,
    $$AuditLogsTableOrderingComposer,
    $$AuditLogsTableAnnotationComposer,
    $$AuditLogsTableCreateCompanionBuilder,
    $$AuditLogsTableUpdateCompanionBuilder,
    (AuditLog, $$AuditLogsTableReferences),
    AuditLog,
    PrefetchHooks Function({bool sessionId})>;
typedef $$SyncMapTableCreateCompanionBuilder = SyncMapCompanion Function({
  required String syncId,
  required String entityType,
  required int localId,
  Value<int> updatedAt,
  Value<bool> deleted,
  Value<String?> contentHash,
  Value<int> rowid,
});
typedef $$SyncMapTableUpdateCompanionBuilder = SyncMapCompanion Function({
  Value<String> syncId,
  Value<String> entityType,
  Value<int> localId,
  Value<int> updatedAt,
  Value<bool> deleted,
  Value<String?> contentHash,
  Value<int> rowid,
});

class $$SyncMapTableFilterComposer
    extends Composer<_$AppDatabase, $SyncMapTable> {
  $$SyncMapTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get localId => $composableBuilder(
      column: $table.localId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get deleted => $composableBuilder(
      column: $table.deleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contentHash => $composableBuilder(
      column: $table.contentHash, builder: (column) => ColumnFilters(column));
}

class $$SyncMapTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncMapTable> {
  $$SyncMapTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get localId => $composableBuilder(
      column: $table.localId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get updatedAt => $composableBuilder(
      column: $table.updatedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get deleted => $composableBuilder(
      column: $table.deleted, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contentHash => $composableBuilder(
      column: $table.contentHash, builder: (column) => ColumnOrderings(column));
}

class $$SyncMapTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncMapTable> {
  $$SyncMapTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get syncId =>
      $composableBuilder(column: $table.syncId, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => column);

  GeneratedColumn<int> get localId =>
      $composableBuilder(column: $table.localId, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get contentHash => $composableBuilder(
      column: $table.contentHash, builder: (column) => column);
}

class $$SyncMapTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SyncMapTable,
    SyncMapData,
    $$SyncMapTableFilterComposer,
    $$SyncMapTableOrderingComposer,
    $$SyncMapTableAnnotationComposer,
    $$SyncMapTableCreateCompanionBuilder,
    $$SyncMapTableUpdateCompanionBuilder,
    (SyncMapData, BaseReferences<_$AppDatabase, $SyncMapTable, SyncMapData>),
    SyncMapData,
    PrefetchHooks Function()> {
  $$SyncMapTableTableManager(_$AppDatabase db, $SyncMapTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncMapTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncMapTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncMapTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> syncId = const Value.absent(),
            Value<String> entityType = const Value.absent(),
            Value<int> localId = const Value.absent(),
            Value<int> updatedAt = const Value.absent(),
            Value<bool> deleted = const Value.absent(),
            Value<String?> contentHash = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncMapCompanion(
            syncId: syncId,
            entityType: entityType,
            localId: localId,
            updatedAt: updatedAt,
            deleted: deleted,
            contentHash: contentHash,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String syncId,
            required String entityType,
            required int localId,
            Value<int> updatedAt = const Value.absent(),
            Value<bool> deleted = const Value.absent(),
            Value<String?> contentHash = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncMapCompanion.insert(
            syncId: syncId,
            entityType: entityType,
            localId: localId,
            updatedAt: updatedAt,
            deleted: deleted,
            contentHash: contentHash,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$SyncMapTable, SyncMapData>(table),
                    BaseReferences<_$AppDatabase, $SyncMapTable, SyncMapData>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncMapTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SyncMapTable,
    SyncMapData,
    $$SyncMapTableFilterComposer,
    $$SyncMapTableOrderingComposer,
    $$SyncMapTableAnnotationComposer,
    $$SyncMapTableCreateCompanionBuilder,
    $$SyncMapTableUpdateCompanionBuilder,
    (SyncMapData, BaseReferences<_$AppDatabase, $SyncMapTable, SyncMapData>),
    SyncMapData,
    PrefetchHooks Function()>;
typedef $$SyncOutboxTableCreateCompanionBuilder = SyncOutboxCompanion Function({
  Value<int> id,
  required String syncId,
  required String entityType,
  required String payloadJson,
  required int createdAt,
  Value<int> attempts,
  Value<String?> ownerUid,
});
typedef $$SyncOutboxTableUpdateCompanionBuilder = SyncOutboxCompanion Function({
  Value<int> id,
  Value<String> syncId,
  Value<String> entityType,
  Value<String> payloadJson,
  Value<int> createdAt,
  Value<int> attempts,
  Value<String?> ownerUid,
});

class $$SyncOutboxTableFilterComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get attempts => $composableBuilder(
      column: $table.attempts, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ownerUid => $composableBuilder(
      column: $table.ownerUid, builder: (column) => ColumnFilters(column));
}

class $$SyncOutboxTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get syncId => $composableBuilder(
      column: $table.syncId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get attempts => $composableBuilder(
      column: $table.attempts, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ownerUid => $composableBuilder(
      column: $table.ownerUid, builder: (column) => ColumnOrderings(column));
}

class $$SyncOutboxTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncOutboxTable> {
  $$SyncOutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get syncId =>
      $composableBuilder(column: $table.syncId, builder: (column) => column);

  GeneratedColumn<String> get entityType => $composableBuilder(
      column: $table.entityType, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
      column: $table.payloadJson, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get ownerUid =>
      $composableBuilder(column: $table.ownerUid, builder: (column) => column);
}

class $$SyncOutboxTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SyncOutboxTable,
    SyncOutboxData,
    $$SyncOutboxTableFilterComposer,
    $$SyncOutboxTableOrderingComposer,
    $$SyncOutboxTableAnnotationComposer,
    $$SyncOutboxTableCreateCompanionBuilder,
    $$SyncOutboxTableUpdateCompanionBuilder,
    (
      SyncOutboxData,
      BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxData>
    ),
    SyncOutboxData,
    PrefetchHooks Function()> {
  $$SyncOutboxTableTableManager(_$AppDatabase db, $SyncOutboxTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncOutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncOutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncOutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> syncId = const Value.absent(),
            Value<String> entityType = const Value.absent(),
            Value<String> payloadJson = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> attempts = const Value.absent(),
            Value<String?> ownerUid = const Value.absent(),
          }) =>
              SyncOutboxCompanion(
            id: id,
            syncId: syncId,
            entityType: entityType,
            payloadJson: payloadJson,
            createdAt: createdAt,
            attempts: attempts,
            ownerUid: ownerUid,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String syncId,
            required String entityType,
            required String payloadJson,
            required int createdAt,
            Value<int> attempts = const Value.absent(),
            Value<String?> ownerUid = const Value.absent(),
          }) =>
              SyncOutboxCompanion.insert(
            id: id,
            syncId: syncId,
            entityType: entityType,
            payloadJson: payloadJson,
            createdAt: createdAt,
            attempts: attempts,
            ownerUid: ownerUid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$SyncOutboxTable, SyncOutboxData>(table),
                    BaseReferences<_$AppDatabase, $SyncOutboxTable,
                        SyncOutboxData>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncOutboxTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SyncOutboxTable,
    SyncOutboxData,
    $$SyncOutboxTableFilterComposer,
    $$SyncOutboxTableOrderingComposer,
    $$SyncOutboxTableAnnotationComposer,
    $$SyncOutboxTableCreateCompanionBuilder,
    $$SyncOutboxTableUpdateCompanionBuilder,
    (
      SyncOutboxData,
      BaseReferences<_$AppDatabase, $SyncOutboxTable, SyncOutboxData>
    ),
    SyncOutboxData,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PlayersTableTableManager get players =>
      $$PlayersTableTableManager(_db, _db.players);
  $$GameSessionsTableTableManager get gameSessions =>
      $$GameSessionsTableTableManager(_db, _db.gameSessions);
  $$SessionPlayersTableTableManager get sessionPlayers =>
      $$SessionPlayersTableTableManager(_db, _db.sessionPlayers);
  $$RoundsTableTableManager get rounds =>
      $$RoundsTableTableManager(_db, _db.rounds);
  $$ScoreEntriesTableTableManager get scoreEntries =>
      $$ScoreEntriesTableTableManager(_db, _db.scoreEntries);
  $$PenaltyEntriesTableTableManager get penaltyEntries =>
      $$PenaltyEntriesTableTableManager(_db, _db.penaltyEntries);
  $$CustomSeriesTableTableManager get customSeries =>
      $$CustomSeriesTableTableManager(_db, _db.customSeries);
  $$CustomGamesTableTableManager get customGames =>
      $$CustomGamesTableTableManager(_db, _db.customGames);
  $$AuditLogsTableTableManager get auditLogs =>
      $$AuditLogsTableTableManager(_db, _db.auditLogs);
  $$SyncMapTableTableManager get syncMap =>
      $$SyncMapTableTableManager(_db, _db.syncMap);
  $$SyncOutboxTableTableManager get syncOutbox =>
      $$SyncOutboxTableTableManager(_db, _db.syncOutbox);
}

mixin _$PlayerDaoMixin on DatabaseAccessor<AppDatabase> {
  $PlayersTable get players => attachedDatabase.players;
  PlayerDaoManager get managers => PlayerDaoManager(this);
}

class PlayerDaoManager {
  final _$PlayerDaoMixin _db;
  PlayerDaoManager(this._db);
  $$PlayersTableTableManager get players =>
      $$PlayersTableTableManager(_db.attachedDatabase, _db.players);
}
