import 'package:drift/drift.dart';

import 'app_database.dart';

class CustomDefinitionRepository {
  const CustomDefinitionRepository(this._db);

  final AppDatabase _db;

  Stream<List<CustomSery>> watchSeries() => (_db.select(_db.customSeries)
        ..orderBy([(row) => OrderingTerm.desc(row.createdAt)]))
      .watch();

  Stream<List<CustomGame>> watchGames() => (_db.select(_db.customGames)
        ..orderBy([(row) => OrderingTerm.desc(row.createdAt)]))
      .watch();

  Future<CustomSery?> getSeries(int id) =>
      (_db.select(_db.customSeries)..where((row) => row.id.equals(id)))
          .getSingleOrNull();

  Future<CustomGame?> getGame(int id) =>
      (_db.select(_db.customGames)..where((row) => row.id.equals(id)))
          .getSingleOrNull();

  Future<int> addSeries({
    required String name,
    required String taskKeys,
    int? createdAt,
  }) =>
      _db.into(_db.customSeries).insert(CustomSeriesCompanion.insert(
            name: name,
            taskKeysJson: taskKeys,
            createdAt: createdAt ?? DateTime.now().millisecondsSinceEpoch,
          ));

  Future<int> addGame({
    required String name,
    required String configJson,
    int? createdAt,
  }) =>
      _db.into(_db.customGames).insert(CustomGamesCompanion.insert(
            name: name,
            configJson: configJson,
            createdAt: createdAt ?? DateTime.now().millisecondsSinceEpoch,
          ));

  Future<void> deleteSeries(int id) async {
    await (_db.delete(_db.customSeries)..where((row) => row.id.equals(id)))
        .go();
  }

  Future<void> deleteGame(int id) async {
    await (_db.delete(_db.customGames)..where((row) => row.id.equals(id))).go();
  }
}
