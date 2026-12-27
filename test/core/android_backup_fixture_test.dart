import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cetele/core/backup/backup_manager.dart';
import 'package:cetele/core/db/app_database.dart';

void main() {
  test('Android yedek fixture içe aktarılır ve round-trip korunur', () async {
    final fixture =
        await File('test/fixtures/android_backup.json').readAsString();
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);

    expect(await BackupManager.importJson(database, fixture), isTrue);
    final exported = await BackupManager.exportJson(database);
    final decoded = jsonDecode(exported) as Map<String, dynamic>;
    expect((decoded['players'] as List).length, 4);
    expect((decoded['sessions'] as List).length, 2);
    expect((decoded['scores'] as List).length, 6);
    // config key=value meta aynen korunur (Android uyumu).
    final batak = (decoded['sessions'] as List)
        .firstWhere((s) => s['gameType'] == 'BATAK');
    expect(batak['configJson'], contains('mode=paired'));

    expect(await BackupManager.importJson(database, exported), isTrue);
    expect(jsonDecode(await BackupManager.exportJson(database)),
        equals(decoded));
  });
}
