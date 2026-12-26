import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cetele/core/backup/backup_manager.dart';
import 'package:cetele/core/db/app_database.dart';

import 'backup_fixtures.dart';

void main() {
  test('backup round-trip preserves all table rows and nullable fields',
      () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);

    expect(await BackupManager.importJson(database, backupJson()), isTrue);
    final firstExport = await BackupManager.exportJson(database);
    expect(await BackupManager.importJson(database, firstExport), isTrue);
    final secondExport = await BackupManager.exportJson(database);
    expect(jsonDecode(secondExport), equals(jsonDecode(firstExport)));
  });

  test('invalid restore leaves the existing database unchanged', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    expect(await BackupManager.importJson(database, backupJson()), isTrue);
    final before = await BackupManager.exportJson(database);

    final broken = validBackupMap()..['scores'] = 'bad';
    expect(
        await BackupManager.importJson(database, backupJson(broken)), isFalse);
    expect(await BackupManager.exportJson(database), before);
  });
}
