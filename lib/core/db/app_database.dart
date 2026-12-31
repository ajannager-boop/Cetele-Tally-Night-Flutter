import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

class Players extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get firstName => text()();
  TextColumn get lastName => text().withDefault(const Constant(''))();
  IntColumn get colorIndex => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  TextColumn get linkedUid => text().nullable()();
  TextColumn get linkedUsername => text().nullable()();
  TextColumn get linkedCode => text().nullable()();
}

class GameSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get gameType => text()();
  TextColumn get configJson => text().withDefault(const Constant('{}'))();
  TextColumn get status => text().withDefault(const Constant('ACTIVE'))();
  IntColumn get createdAt => integer()();
  IntColumn get finishedAt => integer().nullable()();

  /// Paylaşım/etiketleme (şartname v2 §5): bağlı oyuncu varsa kurulumda
  /// varsayılan açık; sahip kapatabilir. [sharedOwnerUid] aynayı yazan
  /// hesabı kilitler; çıkış yapılırsa paylaşım duraklatılır (§5.4).
  BoolColumn get sharingEnabled =>
      boolean().withDefault(const Constant(false))();
  TextColumn get sharedOwnerUid => text().nullable()();
}

@TableIndex(name: 'session_players_player_id_idx', columns: {#playerId})
class SessionPlayers extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionId =>
      integer().references(GameSessions, #id, onDelete: KeyAction.cascade)();
  IntColumn get playerId =>
      integer().references(Players, #id, onDelete: KeyAction.cascade)();
  IntColumn get seatOrder => integer()();
  IntColumn get teamIndex => integer().nullable()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
        {sessionId, playerId},
      ];
}

@TableIndex(
    name: 'rounds_session_round_idx',
    columns: {#sessionId, #roundIndex},
    unique: true)
class Rounds extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionId =>
      integer().references(GameSessions, #id, onDelete: KeyAction.cascade)();
  IntColumn get roundIndex => integer()();
  TextColumn get metaJson => text().withDefault(const Constant('{}'))();
  TextColumn get note => text().nullable()();
  IntColumn get createdAt => integer()();
}

@TableIndex(
    name: 'score_entries_session_player_idx', columns: {#sessionPlayerId})
class ScoreEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get roundId =>
      integer().references(Rounds, #id, onDelete: KeyAction.cascade)();
  IntColumn get sessionPlayerId =>
      integer().references(SessionPlayers, #id, onDelete: KeyAction.cascade)();
  IntColumn get points => integer()();
  TextColumn get breakdownJson => text().withDefault(const Constant('{}'))();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
        {roundId, sessionPlayerId},
      ];
}

@TableIndex(name: 'penalty_entries_round_idx', columns: {#roundId})
@TableIndex(
    name: 'penalty_entries_session_player_idx', columns: {#sessionPlayerId})
class PenaltyEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get roundId =>
      integer().references(Rounds, #id, onDelete: KeyAction.cascade)();
  IntColumn get sessionPlayerId =>
      integer().references(SessionPlayers, #id, onDelete: KeyAction.cascade)();
  TextColumn get typeKey => text()();
  TextColumn get label => text()();
  IntColumn get points => integer()();
  IntColumn get createdAt => integer()();
}

class CustomSeries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get taskKeysJson => text()();
  IntColumn get createdAt => integer()();
}

class CustomGames extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get configJson => text()();
  IntColumn get createdAt => integer()();
}

@TableIndex(name: 'audit_logs_session_idx', columns: {#sessionId})
class AuditLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionId =>
      integer().references(GameSessions, #id, onDelete: KeyAction.cascade)();
  IntColumn get roundIndex => integer()();
  IntColumn get playerId => integer()();
  TextColumn get field => text()();
  IntColumn get oldPoints => integer()();
  IntColumn get newPoints => integer()();
  IntColumn get createdAt => integer()();
}

/// Senkron kimlik eşleme (şartname v2 §3.2): syncId <-> yerel id.
class SyncMap extends Table {
  TextColumn get syncId => text()();
  TextColumn get entityType => text()();
  IntColumn get localId => integer()();
  IntColumn get updatedAt => integer().withDefault(const Constant(0))();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();
  TextColumn get contentHash => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {syncId};
}

/// Çevrimdışı senkron kuyruğu (§3.6): gönderilemeyen değişiklikler.
class SyncOutbox extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get syncId => text()();
  TextColumn get entityType => text()();
  TextColumn get payloadJson => text()();
  IntColumn get createdAt => integer()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  TextColumn get ownerUid => text().nullable()();
}

@DriftDatabase(tables: [
  Players,
  GameSessions,
  SessionPlayers,
  Rounds,
  ScoreEntries,
  PenaltyEntries,
  CustomSeries,
  CustomGames,
  AuditLogs,
  SyncMap,
  SyncOutbox,
], daos: [
  PlayerDao
])
class AppDatabase extends _$AppDatabase {
  AppDatabase()
      : super(driftDatabase(
          name: 'cetele',
          // Web: sqlite3.wasm + drift_worker.js web/ klasöründen servis edilir
          // (Paket 13). Yerel platformlarda bu seçenekler yok sayılır.
          web: DriftWebOptions(
            sqlite3Wasm: Uri.parse('sqlite3.wasm'),
            driftWorker: Uri.parse('drift_worker.js'),
          ),
        ));
  AppDatabase.forTesting(super.executor);

  @override
  PlayerDao get playerDao => PlayerDao(this);

  @override
  int get schemaVersion => 10;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (migrator) async => migrator.createAll(),
        onUpgrade: (migrator, from, to) async {
          if (from < 5) {
            await migrator.addColumn(players, players.archived);
          }
          if (from < 6) {
            await migrator.createTable(syncMap);
            await migrator.createTable(syncOutbox);
          }
          if (from < 7) {
            await migrator.addColumn(players, players.linkedUid);
            await migrator.addColumn(players, players.linkedUsername);
            await migrator.addColumn(players, players.linkedCode);
          }
          if (from >= 6 && from < 9) {
            await migrator.addColumn(syncMap, syncMap.contentHash);
            await migrator.addColumn(syncOutbox, syncOutbox.ownerUid);
          }
          if (from < 8) {
            // Eski fixture/kısmi DB'lerde tablo olmayabilir; gerçek
            // DB'lerde game_sessions ilk sürümden beri vardır.
            final tables = await customSelect(
              "SELECT name FROM sqlite_master WHERE type = 'table' "
              "AND name = 'game_sessions'",
            ).get();
            if (tables.isNotEmpty) {
              await migrator.addColumn(
                  gameSessions, gameSessions.sharingEnabled);
              await migrator.addColumn(
                  gameSessions, gameSessions.sharedOwnerUid);
            }
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
          // syncMap tekilliği: aynı yerel kayıt iki syncId'ye bağlanamaz
          // (local_id=0 tombstone/karantina satırları hariç, kısmi indeks).
          // Önce yinelenenler en yeni damgayla tekilleştirilir.
          await customStatement(
            'DELETE FROM sync_map WHERE local_id > 0 AND rowid NOT IN '
            '(SELECT rowid FROM sync_map AS kept WHERE kept.local_id > 0 '
            'AND kept.updated_at = (SELECT MAX(other.updated_at) '
            'FROM sync_map AS other WHERE other.entity_type = kept.entity_type '
            'AND other.local_id = kept.local_id) '
            'GROUP BY kept.entity_type, kept.local_id)',
          );
          await customStatement(
            'CREATE UNIQUE INDEX IF NOT EXISTS sync_map_entity_local_idx '
            'ON sync_map (entity_type, local_id) WHERE local_id > 0',
          );
          // linkedUid tekilliği: aynı hesap iki oyuncuya bağlanamaz.
          await customStatement(
            'UPDATE players SET linked_uid = NULL, linked_username = NULL, '
            'linked_code = NULL WHERE linked_uid IS NOT NULL AND id NOT IN '
            '(SELECT MIN(id) FROM players WHERE linked_uid IS NOT NULL '
            'GROUP BY linked_uid)',
          );
          await customStatement(
            'CREATE UNIQUE INDEX IF NOT EXISTS players_linked_uid_idx '
            'ON players (linked_uid) WHERE linked_uid IS NOT NULL',
          );
          // Geçmiş/aktif liste sorguları: durum + bitiş sırası ve
          // oturum üyeleri koltuk sırasıyla (şema sürümü artmadan,
          // idempotent; yeni kurulumlarda da beforeOpen çalışır).
          // Eski kısmi fixture DB'lerde tablolar olmayabilir.
          final indexTables = await customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'table' "
            "AND name IN ('game_sessions', 'session_players')",
          ).get();
          final tableNames = {
            for (final row in indexTables) row.read<String>('name'),
          };
          if (tableNames.contains('game_sessions')) {
            await customStatement(
              'CREATE INDEX IF NOT EXISTS game_sessions_status_finished_idx '
              'ON game_sessions (status, finished_at DESC)',
            );
          }
          if (tableNames.contains('session_players')) {
            await customStatement(
              'CREATE INDEX IF NOT EXISTS session_players_session_seat_idx '
              'ON session_players (session_id, seat_order)',
            );
          }
        },
      );
}

@DriftAccessor(tables: [Players])
class PlayerDao extends DatabaseAccessor<AppDatabase> with _$PlayerDaoMixin {
  PlayerDao(super.db);

  Stream<List<Player>> watchActive() => (select(players)
        ..where((player) => player.archived.equals(false))
        ..orderBy([
          (player) => OrderingTerm(expression: player.firstName),
          (player) => OrderingTerm(expression: player.lastName),
        ]))
      .watch();

  Stream<int> watchActiveCount() {
    final count = players.id.count();
    return (selectOnly(players)
          ..addColumns([count])
          ..where(players.archived.equals(false)))
        .watchSingle()
        .map((row) => row.read(count) ?? 0);
  }

  Future<List<Player>> getAllOnce() => select(players).get();

  Future<Player?> getById(int id) =>
      (select(players)..where((p) => p.id.equals(id))).getSingleOrNull();

  Future<int> insertPlayer(PlayersCompanion player) =>
      into(players).insert(player);

  Future<void> updatePlayer(Player player) => update(players).replace(player);

  Future<void> archive(int id) async {
    await (update(players)..where((p) => p.id.equals(id))).write(
      const PlayersCompanion(archived: Value(true)),
    );
  }
}
