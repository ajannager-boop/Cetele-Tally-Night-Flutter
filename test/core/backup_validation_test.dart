import 'package:flutter_test/flutter_test.dart';

import 'package:cetele/core/backup/backup_manager.dart';

import 'backup_fixtures.dart';

void main() {
  test('accepts a consistent backup and an empty backup', () {
    expect(BackupManager.parseAndValidate(backupJson()), isNotNull);
    final empty = validBackupMap()
      ..['players'] = []
      ..['sessions'] = []
      ..['sessionPlayers'] = []
      ..['rounds'] = []
      ..['scores'] = []
      ..['penalties'] = []
      ..['customSeries'] = []
      ..['customGames'] = []
      ..['auditLogs'] = [];
    expect(BackupManager.parseAndValidate(backupJson(empty)), isNotNull);
  });

  test('rejects duplicate IDs within a table', () {
    final backup = validBackupMap()
      ..['players'] = [
        {'id': 1, 'firstName': 'Ali'},
        {'id': 1, 'firstName': 'Copy'},
      ];
    expect(BackupManager.parseAndValidate(backupJson(backup)), isNull);
  });

  test('rejects nonpositive IDs', () {
    final backup = validBackupMap()
      ..['players'] = [
        {'id': 0, 'firstName': 'Zero'},
      ];
    expect(BackupManager.parseAndValidate(backupJson(backup)), isNull);
  });

  test('rejects a session player with an unknown player', () {
    final backup = validBackupMap()
      ..['sessionPlayers'] = [
        {'id': 100, 'sessionId': 10, 'playerId': 999, 'seatOrder': 0},
      ];
    expect(BackupManager.parseAndValidate(backupJson(backup)), isNull);
  });

  test('rejects a round with an unknown session', () {
    final backup = validBackupMap()
      ..['rounds'] = [
        {'id': 1000, 'sessionId': 999, 'roundIndex': 0},
      ];
    expect(BackupManager.parseAndValidate(backupJson(backup)), isNull);
  });

  test('rejects a score with an unknown round', () {
    final backup = validBackupMap()
      ..['scores'] = [
        {
          'id': 2000,
          'roundId': 999,
          'sessionPlayerId': 100,
          'points': 1,
        },
      ];
    expect(BackupManager.parseAndValidate(backupJson(backup)), isNull);
  });

  test('rejects a score that crosses session boundaries', () {
    final backup = validBackupMap()
      ..['sessions'] = [
        {'id': 10, 'gameType': 'PISTI'},
        {'id': 11, 'gameType': 'PISTI'},
      ]
      ..['rounds'] = [
        {'id': 1000, 'sessionId': 11, 'roundIndex': 0},
      ]
      ..['scores'] = [
        {
          'id': 2000,
          'roundId': 1000,
          'sessionPlayerId': 100,
          'points': 1,
        },
      ];
    expect(BackupManager.parseAndValidate(backupJson(backup)), isNull);
  });

  test('rejects duplicate session members and duplicate scores', () {
    final duplicateMember = validBackupMap()
      ..['sessionPlayers'] = [
        {'id': 100, 'sessionId': 10, 'playerId': 1, 'seatOrder': 0},
        {'id': 101, 'sessionId': 10, 'playerId': 1, 'seatOrder': 1},
      ];
    final duplicateScore = validBackupMap()
      ..['scores'] = [
        {
          'id': 2000,
          'roundId': 1000,
          'sessionPlayerId': 100,
          'points': 1,
        },
        {
          'id': 2001,
          'roundId': 1000,
          'sessionPlayerId': 100,
          'points': 2,
        },
      ];
    expect(BackupManager.parseAndValidate(backupJson(duplicateMember)), isNull);
    expect(BackupManager.parseAndValidate(backupJson(duplicateScore)), isNull);
  });

  test('rejects duplicate seats and round indices', () {
    final duplicateSeat = validBackupMap()
      ..['sessionPlayers'] = [
        {'id': 100, 'sessionId': 10, 'playerId': 1, 'seatOrder': 0},
        {'id': 101, 'sessionId': 10, 'playerId': 2, 'seatOrder': 0},
      ];
    final duplicateRound = validBackupMap()
      ..['rounds'] = [
        {'id': 1000, 'sessionId': 10, 'roundIndex': 0},
        {'id': 1001, 'sessionId': 10, 'roundIndex': 0},
      ];
    expect(BackupManager.parseAndValidate(backupJson(duplicateSeat)), isNull);
    expect(BackupManager.parseAndValidate(backupJson(duplicateRound)), isNull);
  });

  test('rejects invalid status, blank names, and negative timestamps', () {
    for (final (table, row) in <(String, Map<String, Object?>)>[
      ('sessions', {'id': 10, 'gameType': 'PISTI', 'status': 'BROKEN'}),
      ('players', {'id': 1, 'firstName': ' '}),
      (
        'customSeries',
        {'id': 1, 'name': '', 'taskKeysJson': '', 'createdAt': 1}
      ),
      ('sessions', {'id': 10, 'gameType': 'PISTI', 'createdAt': -1}),
    ]) {
      final backup = validBackupMap()..[table] = [row];
      expect(BackupManager.parseAndValidate(backupJson(backup)), isNull);
    }
  });
}
