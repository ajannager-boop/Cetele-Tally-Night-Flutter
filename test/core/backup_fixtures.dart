import 'dart:convert';

Map<String, Object?> validBackupMap() => {
      'version': 1,
      'app': 'cetele',
      'players': [
        {
          'id': 1,
          'firstName': 'Ali',
          'lastName': '',
          'colorIndex': 0,
          'createdAt': 1
        },
        {'id': 2, 'firstName': 'Veli', 'archived': true, 'createdAt': 1},
      ],
      'sessions': [
        {
          'id': 10,
          'gameType': 'PISTI',
          'configJson': '{}',
          'status': 'FINISHED',
          'createdAt': 1,
          'finishedAt': 2,
        },
      ],
      'sessionPlayers': [
        {'id': 100, 'sessionId': 10, 'playerId': 1, 'seatOrder': 0},
        {'id': 101, 'sessionId': 10, 'playerId': 2, 'seatOrder': 1},
      ],
      'rounds': [
        {'id': 1000, 'sessionId': 10, 'roundIndex': 0, 'createdAt': 1},
      ],
      'scores': [
        {
          'id': 2000,
          'roundId': 1000,
          'sessionPlayerId': 100,
          'points': 50,
          'createdAt': 1,
          'updatedAt': 1,
        },
      ],
      'penalties': [
        {
          'id': 3000,
          'roundId': 1000,
          'sessionPlayerId': 101,
          'typeKey': 'x',
          'label': 'X',
          'points': 10,
          'createdAt': 1,
        },
      ],
      'customSeries': [
        {'id': 4000, 'name': 'Seri', 'taskKeysJson': 'a,b', 'createdAt': 1},
      ],
      'customGames': [
        {'id': 5000, 'name': 'Oyun', 'configJson': 'k=v', 'createdAt': 1},
      ],
      'auditLogs': [
        {
          'id': 6000,
          'sessionId': 10,
          'roundIndex': 0,
          'playerId': 999,
          'field': 'score',
          'oldPoints': 40,
          'newPoints': 50,
          'createdAt': 1,
        },
      ],
    };

String backupJson([Map<String, Object?>? value]) =>
    jsonEncode(value ?? validBackupMap());

Map<String, Object?> deepCopyBackup() =>
    jsonDecode(backupJson()) as Map<String, Object?>;
