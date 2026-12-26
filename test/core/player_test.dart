import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cetele/core/db/app_database.dart';
import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/settings/player_repository.dart';

void main() {
  group('PlayerRecord', () {
    test('joins names and derives initials', () {
      const player = PlayerRecord(id: 1, firstName: 'Ada', lastName: 'Yılmaz');
      expect(player.fullName, 'Ada Yılmaz');
      expect(player.initials, 'AY');
    });

    test('uses a question mark when both names are blank', () {
      const player = PlayerRecord(id: 1, firstName: ' ', lastName: '');
      expect(player.initials, '?');
    });
  });

  test('repository normalizes names, archives players, and ignores archived duplicates', () async {
    final database = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = PlayerRepository(database.playerDao);

    final id = await repository.addPlayer('  Işıl   ', '  Öztürk ');
    final player = await database.playerDao.getById(id);
    expect(player?.firstName, 'Işıl');
    expect(player?.lastName, 'Öztürk');
    expect(await repository.isDuplicate('ışıl', 'öztürk'), isTrue);

    await repository.archive(PlayerRecord(id: id, firstName: 'Işıl', lastName: 'Öztürk'));
    expect(await repository.isDuplicate('ışıl', 'öztürk'), isFalse);
  });

  test('normalizes whitespace in names', () {
    expect(PlayerRepository.normalizeSpaces('  Ada   Lovelace  '), 'Ada Lovelace');
  });

  test('normalized duplicate key is Turkish-case and whitespace insensitive', () {
    final first = PlayerRepository.normalizedNameKey('Ali', 'Veli');
    final second = PlayerRepository.normalizedNameKey('  ALİ ', 'VELİ  ');
    expect(first, second);
    expect(first, isNotEmpty);
  });
}
