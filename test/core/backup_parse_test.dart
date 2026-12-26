import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:cetele/core/backup/backup_manager.dart';

import 'backup_fixtures.dart';

void main() {
  test('accepts the previous backup format without archived', () {
    final backup = validBackupMap();
    backup['players'] = [
      {'id': 1, 'firstName': 'Ali', 'createdAt': 1},
      {'id': 2, 'firstName': 'Veli', 'createdAt': 1},
    ];
    final parsed = BackupManager.parseAndValidate(backupJson(backup));
    expect(parsed, isNotNull);
    expect(parsed!.tables['players']!.first['archived'], false);
  });

  test('accepts an archived player', () {
    final backup = validBackupMap();
    backup['players'] = [
      {'id': 1, 'firstName': 'Ali', 'createdAt': 1, 'archived': true},
      {'id': 2, 'firstName': 'Veli', 'createdAt': 1},
    ];
    expect(
      BackupManager.parseAndValidate(backupJson(backup))!
          .tables['players']!
          .first['archived'],
      true,
    );
  });

  test('rejects malformed or non-object JSON', () {
    for (final text in ['bu json degil', '{', '', '[]']) {
      expect(BackupManager.parseAndValidate(text), isNull);
    }
  });

  test('rejects a wrong app identifier', () {
    final backup = validBackupMap()..['app'] = 'another';
    expect(BackupManager.parseAndValidate(backupJson(backup)), isNull);
  });

  test('accepts only version one as an integer', () {
    final backup = validBackupMap();
    expect(BackupManager.parseAndValidate(backupJson(backup)), isNotNull);
    for (final version in [0, 2, -1, '1', 1.0]) {
      final changed = Map<String, Object?>.from(backup)..['version'] = version;
      expect(BackupManager.parseAndValidate(backupJson(changed)), isNull);
    }
  });

  test('rejects a missing version', () {
    final backup = validBackupMap()..remove('version');
    expect(BackupManager.parseAndValidate(backupJson(backup)), isNull);
  });

  test('rejects a missing required table array', () {
    final backup = validBackupMap()..remove('scores');
    expect(BackupManager.parseAndValidate(backupJson(backup)), isNull);
  });

  test('rejects a table of wrong type or non-object row', () {
    final wrongTable = validBackupMap()..['players'] = {'x': []};
    final wrongRow = validBackupMap()..['players'] = [42];
    expect(BackupManager.parseAndValidate(backupJson(wrongTable)), isNull);
    expect(BackupManager.parseAndValidate(backupJson(wrongRow)), isNull);
  });

  test('rejects wrong required and optional field types', () {
    for (final player in [
      {'id': '1', 'firstName': 'Ali'},
      {'id': 1, 'firstName': 42},
      {'id': 1, 'firstName': 'Ali', 'archived': 'yes'},
      {'id': 1, 'firstName': 'Ali', 'createdAt': 1.5},
    ]) {
      final backup = validBackupMap()..['players'] = [player];
      expect(BackupManager.parseAndValidate(backupJson(backup)), isNull);
    }
  });

  test('rejects broken foreign keys', () {
    final backup = validBackupMap()
      ..['sessionPlayers'] = [
        {'id': 9, 'sessionId': 7, 'playerId': 99, 'seatOrder': 0},
      ];
    expect(BackupManager.parseAndValidate(backupJson(backup)), isNull);
  });

  test('rejects excessive nesting before decoding', () {
    final deep =
        '${List.filled(500, '[').join()}${List.filled(500, ']').join()}';
    expect(BackupManager.parseAndValidate(deep), isNull);
  });

  test('ignores brackets in strings and unknown fields', () {
    final backup = validBackupMap()..['unrecognized'] = {'future': true};
    backup['players'] = [
      {'id': 1, 'firstName': '[[[[', 'createdAt': 1, 'extra': 'ignored'},
      {'id': 2, 'firstName': 'Veli', 'createdAt': 1},
    ];
    expect(BackupManager.parseAndValidate(backupJson(backup)), isNotNull);
    expect(BackupManager.previewJson(backupJson(backup))!.playerCount, 2);
  });

  test('rejects a backup over ten megabytes', () {
    final text = backupJson() + ' ' * (maxBackupBytes + 1);
    expect(utf8.encode(text).length, greaterThan(maxBackupBytes));
    expect(BackupManager.parseAndValidate(text), isNull);
  });
}
