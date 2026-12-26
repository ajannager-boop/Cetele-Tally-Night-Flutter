import 'package:drift/drift.dart';

import '../db/app_database.dart';
import '../model/player.dart';

class PlayerRepository {
  const PlayerRepository(this._dao);

  static const colorCount = 8;
  final PlayerDao _dao;

  Stream<List<PlayerRecord>> get players =>
      _dao.watchActive().map((items) => items.map(_toRecord).toList());

  Stream<int> get playerCount => _dao.watchActiveCount();

  Future<int> addPlayer(String firstName, String lastName) async {
    final normalizedFirst = normalizeSpaces(firstName);
    final normalizedLast = normalizeSpaces(lastName);
    final existing = await _dao.getAllOnce();
    final colorIndex = existing.isEmpty
        ? 0
        : (existing
                    .map((player) => player.colorIndex)
                    .reduce((a, b) => a > b ? a : b) +
                1) %
            colorCount;
    return _dao.insertPlayer(
      PlayersCompanion.insert(
        firstName: normalizedFirst,
        lastName: Value(normalizedLast),
        colorIndex: Value(colorIndex),
        createdAt: DateTime.now().millisecondsSinceEpoch,
      ),
    );
  }

  Future<void> updatePlayer(PlayerRecord player) async {
    final current = await _dao.getById(player.id);
    if (current == null) return;
    await _dao.updatePlayer(current.copyWith(
      firstName: normalizeSpaces(player.firstName),
      lastName: normalizeSpaces(player.lastName),
    ));
  }

  Future<void> archive(PlayerRecord player) => _dao.archive(player.id);

  Future<bool> isDuplicate(String firstName, String lastName,
      {int? excludeId}) async {
    final key = normalizedNameKey(firstName, lastName);
    if (key.isEmpty) return false;
    final all = await _dao.getAllOnce();
    return all.any((existing) =>
        !existing.archived &&
        existing.id != excludeId &&
        normalizedNameKey(existing.firstName, existing.lastName) == key);
  }

  Future<List<PlayerRecord>> loadActiveOnce() async => (await _dao.getAllOnce())
      .where((player) => !player.archived)
      .map(_toRecord)
      .toList();

  static String normalizeSpaces(String value) =>
      value.trim().replaceAll(RegExp(r'\s+'), ' ');

  static String normalizedNameKey(String firstName, String lastName) {
    final normalized = normalizeSpaces('$firstName $lastName');
    return normalized.replaceAll('I', 'ı').replaceAll('İ', 'i').toLowerCase();
  }

  static PlayerRecord _toRecord(Player player) => PlayerRecord(
        id: player.id,
        firstName: player.firstName,
        lastName: player.lastName,
        colorIndex: player.colorIndex,
        archived: player.archived,
      );
}
