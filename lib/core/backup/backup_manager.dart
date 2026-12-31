import 'dart:convert';

import 'package:drift/drift.dart';

import '../db/app_database.dart';

const maxBackupBytes = 10 * 1024 * 1024;
const _backupVersion = 1;

/// Zaman damgası üst sınırı (2100-01-01 UTC, ms). Daha büyüğü gerçek bir
/// kayıt olamaz; tarih ekranlarında `DateTime` aralığını aşıp çökertir.
const _maxTimestampMs = 4102444800000;
const _tableNames = [
  'players',
  'sessions',
  'sessionPlayers',
  'rounds',
  'scores',
  'penalties',
  'customSeries',
  'customGames',
  'auditLogs',
];

class BackupPreview {
  const BackupPreview({
    required this.playerCount,
    required this.gameCount,
    required this.activeGameCount,
    required this.roundCount,
  });

  final int playerCount;
  final int gameCount;
  final int activeGameCount;
  final int roundCount;
}

class BackupDocument {
  const BackupDocument(this.tables);

  final Map<String, List<Map<String, Object?>>> tables;

  Map<String, Object?> toJson() => {
        'version': _backupVersion,
        'app': 'cetele',
        for (final name in _tableNames) name: tables[name],
      };

  BackupPreview get preview => BackupPreview(
        playerCount: tables['players']!.length,
        gameCount: tables['sessions']!.length,
        activeGameCount: tables['sessions']!
            .where((row) => row['status'] == 'ACTIVE')
            .length,
        roundCount: tables['rounds']!.length,
      );
}

abstract final class BackupManager {
  static Future<String> exportJson(AppDatabase db) async {
    final document = await db.transaction(() async {
      final tables = <String, List<Map<String, Object?>>>{
        'players':
            (await db.select(db.players).get()).map(_playerJson).toList(),
        'sessions':
            (await db.select(db.gameSessions).get()).map(_sessionJson).toList(),
        'sessionPlayers': (await db.select(db.sessionPlayers).get())
            .map(_sessionPlayerJson)
            .toList(),
        'rounds': (await db.select(db.rounds).get()).map(_roundJson).toList(),
        'scores':
            (await db.select(db.scoreEntries).get()).map(_scoreJson).toList(),
        'penalties': (await db.select(db.penaltyEntries).get())
            .map(_penaltyJson)
            .toList(),
        'customSeries': (await db.select(db.customSeries).get())
            .map(_customSeriesJson)
            .toList(),
        'customGames': (await db.select(db.customGames).get())
            .map(_customGameJson)
            .toList(),
        'auditLogs':
            (await db.select(db.auditLogs).get()).map(_auditJson).toList(),
      };
      return BackupDocument(tables);
    });
    return const JsonEncoder.withIndent('  ').convert(document.toJson());
  }

  static BackupDocument? parseAndValidate(String rawText) {
    // Windows düzenleyicileri dosyanın başına BOM koyabilir; jsonDecode
    // bunu kabul etmez, geçerli yedek reddedilmesin.
    final text = rawText.startsWith('\uFEFF') ? rawText.substring(1) : rawText;
    // Android paritesi: sınır bayt değil karakter (UTF-16 code unit) sayısı.
    if (text.length > maxBackupBytes || _exceedsMaxDepth(text)) {
      return null;
    }
    try {
      final decoded = jsonDecode(text);
      if (decoded is! Map<String, dynamic> ||
          decoded['app'] != 'cetele' ||
          decoded['version'] is! int ||
          decoded['version'] != _backupVersion) {
        return null;
      }

      final tables = <String, List<Map<String, Object?>>>{};
      for (final name in _tableNames) {
        final value = decoded[name];
        if (value is! List) return null;
        final rows = <Map<String, Object?>>[];
        for (final item in value) {
          if (item is! Map<String, dynamic>) return null;
          rows.add(_normalizeRow(name, item));
        }
        tables[name] = rows;
      }
      final backup = BackupDocument(tables);
      return _validate(backup) ? backup : null;
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    } on ArgumentError {
      return null;
    }
  }

  static BackupPreview? previewJson(String text) =>
      parseAndValidate(text)?.preview;

  static Future<bool> importJson(AppDatabase db, String text) async {
    final backup = parseAndValidate(text);
    if (backup == null) return false;
    return importDocument(db, backup);
  }

  /// Önceden ayrıştırılmış yedeği yazar (ikinci ayrıştırma yok).
  static Future<bool> importDocument(
      AppDatabase db, BackupDocument backup) async {
    try {
      await db.transaction(() async {
        // Eski senkron eşlemesi/kuyruğu yeni veriye ait değildir:
        // import sonrası ilk senkronda taze kimlikler üretilir,
        // eski kuyruk yanlış hesabın verisini itemez.
        await db.delete(db.syncOutbox).go();
        await db.delete(db.syncMap).go();
        await db.delete(db.auditLogs).go();
        await db.delete(db.penaltyEntries).go();
        await db.delete(db.scoreEntries).go();
        await db.delete(db.rounds).go();
        await db.delete(db.sessionPlayers).go();
        await db.delete(db.gameSessions).go();
        await db.delete(db.customSeries).go();
        await db.delete(db.customGames).go();
        await db.delete(db.players).go();

        // Toplu yazım: büyük yedekte satır satır await import'u
        // dakikalarca kilitler; batch tek geçişte yazar.
        await db.batch((batch) {
          batch.insertAll(db.players, [
            for (final row in backup.tables['players']!) _playerCompanion(row),
          ]);
          batch.insertAll(db.gameSessions, [
            for (final row in backup.tables['sessions']!)
              _sessionCompanion(row),
          ]);
          batch.insertAll(db.sessionPlayers, [
            for (final row in backup.tables['sessionPlayers']!)
              _sessionPlayerCompanion(row),
          ]);
          batch.insertAll(db.rounds, [
            for (final row in backup.tables['rounds']!) _roundCompanion(row),
          ]);
          batch.insertAll(db.scoreEntries, [
            for (final row in backup.tables['scores']!) _scoreCompanion(row),
          ]);
          batch.insertAll(db.penaltyEntries, [
            for (final row in backup.tables['penalties']!)
              _penaltyCompanion(row),
          ]);
          batch.insertAll(db.customSeries, [
            for (final row in backup.tables['customSeries']!)
              _customSeriesCompanion(row),
          ]);
          batch.insertAll(db.customGames, [
            for (final row in backup.tables['customGames']!)
              _customGameCompanion(row),
          ]);
          batch.insertAll(db.auditLogs, [
            for (final row in backup.tables['auditLogs']!) _auditCompanion(row),
          ]);
        });
      });
      return true;
    } on Exception {
      return false;
    }
  }

  static Map<String, Object?> _normalizeRow(
    String table,
    Map<String, dynamic> input,
  ) {
    final row = <String, Object?>{};
    int integer(String key) => _requiredIntDynamic(input, key);
    int int32(String key) => _requiredInt32Dynamic(input, key);
    String string(String key) => _requiredStringDynamic(input, key);
    int? nullableInteger(String key) => _optionalNullableInt(input, key);
    String? nullableString(String key) => _optionalNullableString(input, key);
    switch (table) {
      case 'players':
        row['id'] = integer('id');
        row['firstName'] = string('firstName');
        row['lastName'] = _optionalString(input, 'lastName', '');
        row['colorIndex'] = _optionalInt32(input, 'colorIndex', 0);
        row['createdAt'] = _optionalInt(input, 'createdAt', 0);
        row['archived'] = _optionalBool(input, 'archived', false);
        // Boş kimlik "bağlı değil" demektir: '' saklanırsa oyuncu bağlı
        // sanılır ve iki boş kimlik tekillik indeksine takılıp import'u
        // önizleme sonrası düşürür. Kimlik yoksa ad/kod da temizlenir.
        final linkedUid = _emptyToNull(nullableString('linkedUid'));
        row['linkedUid'] = linkedUid;
        row['linkedUsername'] = linkedUid == null
            ? null
            : _emptyToNull(nullableString('linkedUsername'));
        row['linkedCode'] = linkedUid == null
            ? null
            : _emptyToNull(nullableString('linkedCode'));
      case 'sessions':
        row['id'] = integer('id');
        row['gameType'] = string('gameType');
        row['configJson'] = _optionalString(input, 'configJson', '{}');
        row['status'] = _optionalString(input, 'status', 'ACTIVE');
        row['createdAt'] = _optionalInt(input, 'createdAt', 0);
        row['finishedAt'] = nullableInteger('finishedAt');
        row['sharingEnabled'] = _optionalBool(input, 'sharingEnabled', false);
        row['sharedOwnerUid'] = _emptyToNull(nullableString('sharedOwnerUid'));
      case 'sessionPlayers':
        row['id'] = integer('id');
        row['sessionId'] = integer('sessionId');
        row['playerId'] = integer('playerId');
        row['seatOrder'] = int32('seatOrder');
        row['teamIndex'] = _optionalNullableInt32(input, 'teamIndex');
      case 'rounds':
        row['id'] = integer('id');
        row['sessionId'] = integer('sessionId');
        row['roundIndex'] = int32('roundIndex');
        row['metaJson'] = _optionalString(input, 'metaJson', '{}');
        row['note'] = nullableString('note');
        row['createdAt'] = _optionalInt(input, 'createdAt', 0);
      case 'scores':
        row['id'] = integer('id');
        row['roundId'] = integer('roundId');
        row['sessionPlayerId'] = integer('sessionPlayerId');
        row['points'] = int32('points');
        row['breakdownJson'] = _optionalString(input, 'breakdownJson', '{}');
        row['createdAt'] = _optionalInt(input, 'createdAt', 0);
        row['updatedAt'] = _optionalInt(input, 'updatedAt', 0);
      case 'penalties':
        row['id'] = integer('id');
        row['roundId'] = integer('roundId');
        row['sessionPlayerId'] = integer('sessionPlayerId');
        row['typeKey'] = string('typeKey');
        row['label'] = string('label');
        row['points'] = int32('points');
        row['createdAt'] = _optionalInt(input, 'createdAt', 0);
      case 'customSeries':
        row['id'] = integer('id');
        row['name'] = string('name');
        row['taskKeysJson'] = _optionalString(input, 'taskKeysJson', '');
        row['createdAt'] = _optionalInt(input, 'createdAt', 0);
      case 'customGames':
        row['id'] = integer('id');
        row['name'] = string('name');
        row['configJson'] = _optionalString(input, 'configJson', '');
        row['createdAt'] = _optionalInt(input, 'createdAt', 0);
      case 'auditLogs':
        row['id'] = integer('id');
        row['sessionId'] = integer('sessionId');
        row['roundIndex'] = int32('roundIndex');
        row['playerId'] = integer('playerId');
        row['field'] = _optionalString(input, 'field', 'score');
        row['oldPoints'] = int32('oldPoints');
        row['newPoints'] = int32('newPoints');
        row['createdAt'] = _optionalInt(input, 'createdAt', 0);
    }
    return row;
  }

  static bool _validate(BackupDocument backup) {
    final players = backup.tables['players']!;
    final sessions = backup.tables['sessions']!;
    final members = backup.tables['sessionPlayers']!;
    final rounds = backup.tables['rounds']!;
    final scores = backup.tables['scores']!;
    final penalties = backup.tables['penalties']!;
    final series = backup.tables['customSeries']!;
    final games = backup.tables['customGames']!;
    final audit = backup.tables['auditLogs']!;

    for (final name in _tableNames) {
      final seen = <int>{};
      for (final row in backup.tables[name]!) {
        final id = _requiredInt(row, 'id');
        if (id <= 0 || !seen.add(id)) {
          return false;
        }
      }
    }
    // Tüm zaman damgaları makul aralıkta olmalı (negatifler aşağıda
    // tablo bazında da denetlenir); aşırı büyük değer tarih
    // ekranlarını çökertir.
    for (final name in _tableNames) {
      for (final row in backup.tables[name]!) {
        for (final key in const ['createdAt', 'updatedAt', 'finishedAt']) {
          final value = row[key];
          if (value is int && value > _maxTimestampMs) return false;
        }
      }
    }
    bool tooLong(Map<String, Object?> row, String key, int max) =>
        (row[key] as String? ?? '').length > max;
    if (players.any((row) =>
        _requiredString(row, 'firstName').trim().isEmpty ||
        tooLong(row, 'firstName', 80) ||
        tooLong(row, 'lastName', 80) ||
        tooLong(row, 'linkedUid', 128) ||
        tooLong(row, 'linkedUsername', 20) ||
        tooLong(row, 'linkedCode', 16) ||
        _requiredInt(row, 'colorIndex') < 0 ||
        _requiredInt(row, 'colorIndex') > 63 ||
        _requiredInt(row, 'createdAt') < 0)) {
      return false;
    }
    // linkedUid tekilliği yedekte de geçerli.
    final linkedUids = <String>{};
    for (final row in players) {
      final uid = row['linkedUid'] as String?;
      if (uid != null && uid.isNotEmpty && !linkedUids.add(uid)) {
        return false;
      }
    }
    if (sessions.any((row) =>
        _requiredString(row, 'gameType').trim().isEmpty ||
        tooLong(row, 'gameType', 32) ||
        tooLong(row, 'configJson', 20000) ||
        tooLong(row, 'sharedOwnerUid', 128) ||
        !const {'ACTIVE', 'FINISHED'}
            .contains(_requiredString(row, 'status')) ||
        _requiredInt(row, 'createdAt') < 0 ||
        (_nullableInt(row['finishedAt']) ?? 0) < 0 ||
        ((row['finishedAt'] as int?) != null &&
            (row['finishedAt'] as int) < _requiredInt(row, 'createdAt')))) {
      return false;
    }
    if (rounds.any((row) =>
        tooLong(row, 'metaJson', 20000) || tooLong(row, 'note', 500))) {
      return false;
    }
    if (scores.any((row) => tooLong(row, 'breakdownJson', 20000))) {
      return false;
    }
    if (penalties.any(
        (row) => tooLong(row, 'typeKey', 64) || tooLong(row, 'label', 120))) {
      return false;
    }
    if (series.any((row) =>
            tooLong(row, 'name', 80) || tooLong(row, 'taskKeysJson', 20000)) ||
        games.any((row) =>
            tooLong(row, 'name', 80) || tooLong(row, 'configJson', 20000))) {
      return false;
    }
    // Tablo boyutu üst sınırları: şişirilmiş yedek import'u kilitlemez.
    if (players.length > 10000 ||
        sessions.length > 10000 ||
        members.length > 120000 ||
        rounds.length > 200000 ||
        scores.length > 1000000 ||
        penalties.length > 1000000 ||
        audit.length > 1000000 ||
        series.length > 10000 ||
        games.length > 10000) {
      return false;
    }
    // Durum/bitiş tutarlılığı.
    if (sessions.any((row) =>
        (_requiredString(row, 'status') == 'FINISHED' &&
            row['finishedAt'] == null) ||
        (_requiredString(row, 'status') == 'ACTIVE' &&
            row['finishedAt'] != null))) {
      return false;
    }
    if (series.any((row) =>
        _requiredString(row, 'name').trim().isEmpty ||
        _requiredInt(row, 'createdAt') < 0)) {
      return false;
    }
    if (games.any((row) =>
        _requiredString(row, 'name').trim().isEmpty ||
        _requiredInt(row, 'createdAt') < 0)) {
      return false;
    }

    final playerIds = players.map((row) => _requiredInt(row, 'id')).toSet();
    final sessionIds = sessions.map((row) => _requiredInt(row, 'id')).toSet();
    final membersById = {
      for (final row in members) _requiredInt(row, 'id'): row
    };
    final roundsById = {for (final row in rounds) _requiredInt(row, 'id'): row};
    final memberKeys = <String>{};
    final seatKeys = <String>{};
    for (final row in members) {
      final sessionId = _requiredInt(row, 'sessionId');
      final playerId = _requiredInt(row, 'playerId');
      final seat = _requiredInt(row, 'seatOrder');
      final team = _nullableInt(row['teamIndex']);
      if (!sessionIds.contains(sessionId) ||
          !playerIds.contains(playerId) ||
          seat < 0 ||
          seat > 11 ||
          (team != null && (team < 0 || team > 3)) ||
          !memberKeys.add('$sessionId:$playerId') ||
          !seatKeys.add('$sessionId:$seat')) {
        return false;
      }
    }
    final roundKeys = <String>{};
    for (final row in rounds) {
      final sessionId = _requiredInt(row, 'sessionId');
      final index = _requiredInt(row, 'roundIndex');
      if (!sessionIds.contains(sessionId) ||
          index < 0 ||
          index > 10000 ||
          _requiredInt(row, 'createdAt') < 0 ||
          !roundKeys.add('$sessionId:$index')) {
        return false;
      }
    }
    final scoreKeys = <String>{};
    for (final row in scores) {
      final round = roundsById[_requiredInt(row, 'roundId')];
      final member = membersById[_requiredInt(row, 'sessionPlayerId')];
      if (round == null ||
          member == null ||
          _requiredInt(round, 'sessionId') !=
              _requiredInt(member, 'sessionId') ||
          _requiredInt(row, 'createdAt') < 0 ||
          _requiredInt(row, 'updatedAt') < 0 ||
          !scoreKeys.add('${row['roundId']}:${row['sessionPlayerId']}')) {
        return false;
      }
    }
    for (final row in penalties) {
      final round = roundsById[_requiredInt(row, 'roundId')];
      final member = membersById[_requiredInt(row, 'sessionPlayerId')];
      if (round == null ||
          member == null ||
          _requiredInt(round, 'sessionId') !=
              _requiredInt(member, 'sessionId') ||
          _requiredInt(row, 'createdAt') < 0) {
        return false;
      }
    }
    for (final row in audit) {
      if (!sessionIds.contains(_requiredInt(row, 'sessionId')) ||
          _requiredInt(row, 'roundIndex') < 0 ||
          _requiredInt(row, 'createdAt') < 0) {
        return false;
      }
    }
    return true;
  }

  static bool _exceedsMaxDepth(String text, [int maxDepth = 100]) {
    var depth = 0;
    var inString = false;
    var escaped = false;
    for (final char in text.codeUnits) {
      final code = String.fromCharCode(char);
      if (inString) {
        if (escaped) {
          escaped = false;
        } else if (code == r'\') {
          escaped = true;
        } else if (code == '"') {
          inString = false;
        }
      } else if (code == '"') {
        inString = true;
      } else if (code == '{' || code == '[') {
        if (++depth > maxDepth) return true;
      } else if ((code == '}' || code == ']') && depth > 0) {
        depth--;
      }
    }
    return false;
  }

  static int _requiredInt(Map<String, Object?> row, String key) {
    final value = row[key];
    if (value is! int) throw FormatException('Expected integer: $key');
    return value;
  }

  static int _requiredIntDynamic(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value is! int) throw FormatException('Expected integer: $key');
    // Web'de JSON sayıları çift duyarlıklı; 2^53 üstü Long değerler sessizce
    // bozulur, Android'deki gibi kayıpsız temsil edilemeyeni reddet.
    if (value.abs() > 9007199254740991) {
      throw FormatException('Long out of safe range: $key');
    }
    return value;
  }

  static int _requiredInt32Dynamic(Map<String, dynamic> row, String key) {
    final value = _requiredIntDynamic(row, key);
    if (value < -2147483648 || value > 2147483647) {
      throw FormatException('Int out of range: $key');
    }
    return value;
  }

  static int _optionalInt32(
      Map<String, dynamic> row, String key, int fallback) {
    if (!row.containsKey(key) || row[key] == null) return fallback;
    return _requiredInt32Dynamic(row, key);
  }

  static int? _optionalNullableInt32(Map<String, dynamic> row, String key) {
    if (!row.containsKey(key) || row[key] == null) return null;
    return _requiredInt32Dynamic(row, key);
  }

  static String _requiredStringDynamic(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value is! String) throw FormatException('Expected string: $key');
    return value;
  }

  static String _requiredString(Map<String, Object?> row, String key) {
    final value = row[key];
    if (value is! String) throw FormatException('Expected string: $key');
    return value;
  }

  static String _optionalString(
      Map<String, dynamic> row, String key, String fallback) {
    if (!row.containsKey(key) || row[key] == null) return fallback;
    final value = row[key];
    if (value is! String) throw FormatException('Expected string: $key');
    return value;
  }

  static int _optionalInt(Map<String, dynamic> row, String key, int fallback) {
    if (!row.containsKey(key) || row[key] == null) return fallback;
    return _requiredIntDynamic(row, key);
  }

  static bool _optionalBool(
      Map<String, dynamic> row, String key, bool fallback) {
    if (!row.containsKey(key) || row[key] == null) return fallback;
    final value = row[key];
    if (value is! bool) throw FormatException('Expected boolean: $key');
    return value;
  }

  static int? _optionalNullableInt(Map<String, dynamic> row, String key) {
    if (!row.containsKey(key) || row[key] == null) return null;
    return _requiredIntDynamic(row, key);
  }

  static String? _optionalNullableString(Map<String, dynamic> row, String key) {
    if (!row.containsKey(key) || row[key] == null) return null;
    final value = row[key];
    if (value is! String) throw FormatException('Expected string: $key');
    return value;
  }

  static int? _nullableInt(Object? value) =>
      value == null ? null : value as int;

  static String? _emptyToNull(String? value) =>
      (value == null || value.trim().isEmpty) ? null : value;

  static Map<String, Object?> _playerJson(Player row) => {
        'id': row.id,
        'firstName':
            row.linkedUid != null && (row.linkedUsername?.isNotEmpty ?? false)
                ? row.linkedUsername
                : row.firstName,
        'lastName': row.linkedUid != null ? '' : row.lastName,
        'colorIndex': row.colorIndex,
        'createdAt': row.createdAt,
        'archived': row.archived,
        'linkedUid': row.linkedUid,
        'linkedUsername': row.linkedUsername,
        'linkedCode': row.linkedCode,
      };
  static Map<String, Object?> _sessionJson(GameSession row) => {
        'id': row.id,
        'gameType': row.gameType,
        'configJson': row.configJson,
        'status': row.status,
        'createdAt': row.createdAt,
        'finishedAt': row.finishedAt,
        'sharingEnabled': row.sharingEnabled,
        'sharedOwnerUid': row.sharedOwnerUid,
      };
  static Map<String, Object?> _sessionPlayerJson(SessionPlayer row) => {
        'id': row.id,
        'sessionId': row.sessionId,
        'playerId': row.playerId,
        'seatOrder': row.seatOrder,
        'teamIndex': row.teamIndex,
      };
  static Map<String, Object?> _roundJson(Round row) => {
        'id': row.id,
        'sessionId': row.sessionId,
        'roundIndex': row.roundIndex,
        'metaJson': row.metaJson,
        'note': row.note,
        'createdAt': row.createdAt,
      };
  static Map<String, Object?> _scoreJson(ScoreEntry row) => {
        'id': row.id,
        'roundId': row.roundId,
        'sessionPlayerId': row.sessionPlayerId,
        'points': row.points,
        'breakdownJson': row.breakdownJson,
        'createdAt': row.createdAt,
        'updatedAt': row.updatedAt,
      };
  static Map<String, Object?> _penaltyJson(PenaltyEntry row) => {
        'id': row.id,
        'roundId': row.roundId,
        'sessionPlayerId': row.sessionPlayerId,
        'typeKey': row.typeKey,
        'label': row.label,
        'points': row.points,
        'createdAt': row.createdAt,
      };
  static Map<String, Object?> _customSeriesJson(CustomSery row) => {
        'id': row.id,
        'name': row.name,
        'taskKeysJson': row.taskKeysJson,
        'createdAt': row.createdAt,
      };
  static Map<String, Object?> _customGameJson(CustomGame row) => {
        'id': row.id,
        'name': row.name,
        'configJson': row.configJson,
        'createdAt': row.createdAt,
      };
  static Map<String, Object?> _auditJson(AuditLog row) => {
        'id': row.id,
        'sessionId': row.sessionId,
        'roundIndex': row.roundIndex,
        'playerId': row.playerId,
        'field': row.field,
        'oldPoints': row.oldPoints,
        'newPoints': row.newPoints,
        'createdAt': row.createdAt,
      };

  static PlayersCompanion _playerCompanion(Map<String, Object?> r) =>
      PlayersCompanion.insert(
        id: Value(_requiredInt(r, 'id')),
        firstName: _requiredString(r, 'firstName'),
        lastName: Value(_requiredString(r, 'lastName')),
        colorIndex: Value(_requiredInt(r, 'colorIndex')),
        createdAt: _requiredInt(r, 'createdAt'),
        archived: Value(r['archived']! as bool),
        linkedUid: Value(r['linkedUid'] as String?),
        linkedUsername: Value(r['linkedUsername'] as String?),
        linkedCode: Value(r['linkedCode'] as String?),
      );
  static GameSessionsCompanion _sessionCompanion(Map<String, Object?> r) =>
      GameSessionsCompanion.insert(
        id: Value(_requiredInt(r, 'id')),
        gameType: _requiredString(r, 'gameType'),
        configJson: Value(_requiredString(r, 'configJson')),
        status: Value(_requiredString(r, 'status')),
        createdAt: _requiredInt(r, 'createdAt'),
        finishedAt: Value(_nullableInt(r['finishedAt'])),
        sharingEnabled: Value(r['sharingEnabled'] as bool? ?? false),
        sharedOwnerUid: Value(r['sharedOwnerUid'] as String?),
      );
  static SessionPlayersCompanion _sessionPlayerCompanion(
          Map<String, Object?> r) =>
      SessionPlayersCompanion.insert(
        id: Value(_requiredInt(r, 'id')),
        sessionId: _requiredInt(r, 'sessionId'),
        playerId: _requiredInt(r, 'playerId'),
        seatOrder: _requiredInt(r, 'seatOrder'),
        teamIndex: Value(_nullableInt(r['teamIndex'])),
      );
  static RoundsCompanion _roundCompanion(Map<String, Object?> r) =>
      RoundsCompanion.insert(
        id: Value(_requiredInt(r, 'id')),
        sessionId: _requiredInt(r, 'sessionId'),
        roundIndex: _requiredInt(r, 'roundIndex'),
        metaJson: Value(_requiredString(r, 'metaJson')),
        note: Value(r['note'] as String?),
        createdAt: _requiredInt(r, 'createdAt'),
      );
  static ScoreEntriesCompanion _scoreCompanion(Map<String, Object?> r) =>
      ScoreEntriesCompanion.insert(
        id: Value(_requiredInt(r, 'id')),
        roundId: _requiredInt(r, 'roundId'),
        sessionPlayerId: _requiredInt(r, 'sessionPlayerId'),
        points: _requiredInt(r, 'points'),
        breakdownJson: Value(_requiredString(r, 'breakdownJson')),
        createdAt: _requiredInt(r, 'createdAt'),
        updatedAt: _requiredInt(r, 'updatedAt'),
      );
  static PenaltyEntriesCompanion _penaltyCompanion(Map<String, Object?> r) =>
      PenaltyEntriesCompanion.insert(
        id: Value(_requiredInt(r, 'id')),
        roundId: _requiredInt(r, 'roundId'),
        sessionPlayerId: _requiredInt(r, 'sessionPlayerId'),
        typeKey: _requiredString(r, 'typeKey'),
        label: _requiredString(r, 'label'),
        points: _requiredInt(r, 'points'),
        createdAt: _requiredInt(r, 'createdAt'),
      );
  static CustomSeriesCompanion _customSeriesCompanion(Map<String, Object?> r) =>
      CustomSeriesCompanion.insert(
        id: Value(_requiredInt(r, 'id')),
        name: _requiredString(r, 'name'),
        taskKeysJson: _requiredString(r, 'taskKeysJson'),
        createdAt: _requiredInt(r, 'createdAt'),
      );
  static CustomGamesCompanion _customGameCompanion(Map<String, Object?> r) =>
      CustomGamesCompanion.insert(
        id: Value(_requiredInt(r, 'id')),
        name: _requiredString(r, 'name'),
        configJson: _requiredString(r, 'configJson'),
        createdAt: _requiredInt(r, 'createdAt'),
      );
  static AuditLogsCompanion _auditCompanion(Map<String, Object?> r) =>
      AuditLogsCompanion.insert(
        id: Value(_requiredInt(r, 'id')),
        sessionId: _requiredInt(r, 'sessionId'),
        roundIndex: _requiredInt(r, 'roundIndex'),
        playerId: _requiredInt(r, 'playerId'),
        field: _requiredString(r, 'field'),
        oldPoints: _requiredInt(r, 'oldPoints'),
        newPoints: _requiredInt(r, 'newPoints'),
        createdAt: _requiredInt(r, 'createdAt'),
      );
}
