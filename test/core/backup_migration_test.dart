import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cetele/core/backup/backup_manager.dart';
import 'package:cetele/core/db/app_database.dart';

import 'backup_fixtures.dart';

void main() {
  test('previewJson reports players, games, active games and rounds', () {
    final preview = BackupManager.previewJson(backupJson());
    expect(preview, isNotNull);
    expect(preview!.playerCount, 2);
    expect(preview.gameCount, 1);
    expect(preview.activeGameCount, 0);
    expect(preview.roundCount, 1);
  });

  test('previewJson counts active sessions', () {
    final active = validBackupMap();
    final sessions = [
      ...(active['sessions']! as List).cast<Map<String, Object?>>(),
      {
        'id': 11,
        'gameType': 'BATAK',
        'configJson': '{}',
        'status': 'ACTIVE',
        'createdAt': 3,
        'finishedAt': null,
      },
    ];
    active['sessions'] = sessions;
    final preview = BackupManager.previewJson(backupJson(active));
    expect(preview, isNotNull);
    expect(preview!.gameCount, 2);
    expect(preview.activeGameCount, 1);
  });

  test('previewJson rejects corrupt input without touching data', () async {
    expect(BackupManager.previewJson('{broken'), isNull);
    expect(BackupManager.previewJson('{}'), isNull);

    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    expect(await BackupManager.importJson(database, backupJson()), isTrue);
    final before = await BackupManager.exportJson(database);
    expect(await BackupManager.importJson(database, '{broken'), isFalse);
    expect(await BackupManager.exportJson(database), before);
  });

  test('migration from schema 4 adds archived and keeps existing rows',
      () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory(
      setup: (raw) {
        raw.execute('''
          CREATE TABLE players (
            id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            first_name TEXT NOT NULL,
            last_name TEXT NOT NULL DEFAULT '',
            color_index INTEGER NOT NULL DEFAULT 0,
            created_at INTEGER NOT NULL
          );
        ''');
        raw.execute(
            "INSERT INTO players (id, first_name, last_name, color_index, created_at) "
            "VALUES (1, 'Ali', '', 0, 5)");
        raw.execute('PRAGMA user_version = 4;');
      },
    ));
    addTearDown(database.close);

    // Açılışta v4 → v5 migration'ı archived sütununu ekler, veri korunur.
    final rows = await database.select(database.players).get();
    expect(rows, hasLength(1));
    expect(rows.single.firstName, 'Ali');
    expect(rows.single.archived, isFalse);
    expect(rows.single.linkedUid, isNull);

    // Yazma çalışır (eski satır + yeni satır birlikte).
    await database.into(database.players).insert(
          PlayersCompanion.insert(firstName: 'Veli', createdAt: 6),
        );
    final after = await database.select(database.players).get();
    expect(after, hasLength(2));
    expect(after.map((p) => p.firstName), containsAll(['Ali', 'Veli']));

    final version = await database
        .customSelect('PRAGMA user_version')
        .map((row) => row.data.values.first as int)
        .getSingle();
    expect(version, 10);
  });
}
