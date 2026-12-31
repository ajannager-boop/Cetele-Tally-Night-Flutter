import '../../core/model/game_definitions.dart';
import '../../core/model/game_type.dart';
import '../../core/model/player.dart';
import '../../core/model/stats_best_worst.dart';
import '../history/history_providers.dart';

class PlayerStat {
  const PlayerStat({
    required this.player,
    required this.wins,
    required this.played,
    this.byGame = const [],
  });

  final PlayerRecord player;
  final int wins;
  final int played;

  /// Android: oyun türü bazlı ort/en iyi/en kötü satırları.
  final List<TypeStat> byGame;
}

class TypeStat {
  const TypeStat({
    required this.type,
    required this.games,
    required this.average,
    required this.best,
    required this.worst,
  });

  final GameType type;
  final int games;
  final double average;
  final int best;
  final int worst;
}

class StatisticsSummary {
  const StatisticsSummary({
    required this.totalGames,
    required this.totalRounds,
    required this.uniquePlayers,
    required this.mostPlayedType,
    required this.players,
    required this.types,
  });

  final int totalGames;
  final int totalRounds;
  final int uniquePlayers;
  final GameType? mostPlayedType;
  final List<PlayerStat> players;
  final List<TypeStat> types;

  bool get isEmpty => totalGames == 0;
}

/// Bitmiş oyunlardan istatistik özeti üretir (§5 İstatistik).
/// Girdi `loadFinishedSessions` sırasıyla (finishedAt DESC) gelir; aynı türde
/// yön değişmişse en son oyunun yönü kullanılır.
StatisticsSummary computeStatistics(List<FinishedSessionEntry> entries) {
  final playerById = <int, PlayerRecord>{};
  final winsByPlayer = <int, int>{};
  final playedByPlayer = <int, int>{};
  final typeGames = <GameType, int>{};
  final typeValues = <GameType, List<int>>{};
  final typeDirection = <GameType, bool>{};
  final playerTypeValues = <int, Map<GameType, List<int>>>{};
  final playerTypeGames = <int, Map<GameType, int>>{};
  var totalRounds = 0;

  for (final entry in entries) {
    totalRounds += entry.snapshot.rounds.length;
    final ids = [for (final p in entry.snapshot.playersSeatOrder) p.id];
    final winners = entry.winnerIds;

    for (final player in entry.snapshot.playersSeatOrder) {
      playerById[player.id] = player;
      playedByPlayer[player.id] = (playedByPlayer[player.id] ?? 0) + 1;
      if (winners.contains(player.id)) {
        winsByPlayer[player.id] = (winsByPlayer[player.id] ?? 0) + 1;
      }
    }

    final type = entry.type;
    if (type == null) continue;
    typeGames[type] = (typeGames[type] ?? 0) + 1;
    // entries en yeniden eskiye sıralı: ilk görülen yön "en son oyun"dur.
    typeDirection.putIfAbsent(
        type, () => GameDefinitions.winnerHighest(type, entry.snapshot.config));
    final totals = entry.displayedTotals;
    typeValues.putIfAbsent(type, () => []);
    for (final id in ids) {
      typeValues[type]!.add(totals[id] ?? 0);
      playerTypeValues
          .putIfAbsent(id, () => {})
          .putIfAbsent(type, () => [])
          .add(totals[id] ?? 0);
      final games = playerTypeGames.putIfAbsent(id, () => {});
      games[type] = (games[type] ?? 0) + 1;
    }
  }

  GameType? mostPlayed;
  var mostCount = 0;
  for (final entry in typeGames.entries) {
    if (entry.value > mostCount) {
      mostCount = entry.value;
      mostPlayed = entry.key;
    }
  }

  final players = [
    for (final id in playerById.keys)
      PlayerStat(
        player: playerById[id]!,
        wins: winsByPlayer[id] ?? 0,
        played: playedByPlayer[id] ?? 0,
        byGame: [
          for (final type in GameType.values)
            if (playerTypeValues[id]?[type] != null)
              TypeStat(
                type: type,
                games: playerTypeGames[id]![type]!,
                average:
                    playerTypeValues[id]![type]!.fold<int>(0, (s, v) => s + v) /
                        playerTypeValues[id]![type]!.length,
                best: bestWorst(playerTypeValues[id]![type]!,
                        winnerHighest: typeDirection[type] ?? true)
                    .$1,
                worst: bestWorst(playerTypeValues[id]![type]!,
                        winnerHighest: typeDirection[type] ?? true)
                    .$2,
              ),
        ],
      ),
  ];
  final playerOrder = {for (var i = 0; i < players.length; i++) players[i].player.id: i};
  players.sort((a, b) {
      final byWins = b.wins.compareTo(a.wins);
      if (byWins != 0) return byWins;
      final byPlayed = b.played.compareTo(a.played);
      if (byPlayed != 0) return byPlayed;
      return (playerOrder[a.player.id] ?? 0)
          .compareTo(playerOrder[b.player.id] ?? 0);
    });

  final types = <TypeStat>[];
  for (final type in GameType.values) {
    final games = typeGames[type];
    if (games == null) continue;
    final values = typeValues[type] ?? const <int>[];
    final (best, worst) =
        bestWorst(values, winnerHighest: typeDirection[type] ?? true);
    final average = values.isEmpty
        ? 0.0
        : values.fold<int>(0, (s, v) => s + v) / values.length;
    types.add(TypeStat(
      type: type,
      games: games,
      average: average,
      best: best,
      worst: worst,
    ));
  }

  types.sort((a, b) => b.games.compareTo(a.games));

  return StatisticsSummary(
    totalGames: entries.length,
    totalRounds: totalRounds,
    uniquePlayers: playerById.length,
    mostPlayedType: mostPlayed,
    players: players,
    types: types,
  );
}
