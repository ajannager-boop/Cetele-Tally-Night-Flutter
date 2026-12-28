import 'package:material_ui/material_ui.dart';

import '../../core/model/game_definitions.dart';
import '../../core/model/game_type.dart';
import '../../core/model/player.dart';
import '../../core/widgets/common_widgets.dart';
import '../../l10n/generated/app_localizations.dart';

class ResultContent extends StatelessWidget {
  const ResultContent(
      {super.key,
      required this.type,
      required this.config,
      required this.players,
      required this.totals,
      this.earlyFinish = false});
  final GameType type;
  final Map<String, String> config;
  final List<PlayerRecord> players;
  final Map<int, int> totals;
  final bool earlyFinish;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ids = players.map((player) => player.id).toList();
    final winners = GameDefinitions.winners(type, config, ids, totals);
    final tied = winners.isEmpty ||
        (GameDefinitions.isTeams(type, config)
            ? winners.length == ids.length
            : winners.length > 1);
    final teams = GameDefinitions.isTeams(type, config) && ids.length == 4;
    final offset = GameDefinitions.startOffset(type, config);
    final displayed = GameDefinitions.displayedTotals(type, config, totals);
    final teamTotals = teams
        ? GameDefinitions.teamTotals(ids, totals).map((k, v) => MapEntry(
            k,
            v +
                (type == GameType.okeyClassic && config['teamScoring'] == 'team'
                    ? offset
                    : 0)))
        : const <int, int>{};
    final kingMade = type == GameType.king &&
        config.containsKey(GameDefinitions.keyKingMadeWinner);
    final ranking = GameDefinitions.ranking(type, config, ids, totals);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (kingMade)
        BrandCard(
            child: Row(children: [
          Icon(Icons.emoji_events,
              color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
              child: Text(l10n.kingMadeResult,
                  style: Theme.of(context).textTheme.titleLarge))
        ])),
      if (earlyFinish)
        Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(l10n.earlyFinishNote, textAlign: TextAlign.center)),
      Text(tied ? l10n.tieResult : l10n.winnerResult,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall),
      if (winners.isNotEmpty)
        Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
                players
                    .where((p) => winners.contains(p.id))
                    .map((p) => p.fullName)
                    .join(', '),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold))),
      if (teams)
        ...teamTotals.entries.map((entry) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(children: [
              Expanded(child: Text('${l10n.players} ${entry.key + 1}')),
              Text('${entry.value}',
                  style: Theme.of(context).textTheme.titleLarge)
            ]))),
      const SizedBox(height: 12),
      Text(l10n.totals, style: Theme.of(context).textTheme.titleLarge),
      ...ranking.asMap().entries.map((entry) {
        final id = entry.value;
        final player = players.firstWhere((item) => item.id == id);
        final isWinner = winners.contains(id);
        return Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(children: [
          Text('${entry.key + 1}',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(width: 12),
          PlayerAvatar(label: player.initials, colorIndex: player.colorIndex),
          const SizedBox(width: 12),
          Expanded(
              child: Text(player.fullName,
                  style: TextStyle(
                      fontWeight:
                          isWinner ? FontWeight.bold : FontWeight.normal))),
          if (isWinner)
            Icon(Icons.emoji_events,
                color: Theme.of(context).colorScheme.primary),
          Text('${displayed[id] ?? 0}',
              style: Theme.of(context).textTheme.titleMedium)
        ]));
      }),
    ]);
  }

  String shareText(AppLocalizations l10n) {
    final ids = players.map((player) => player.id).toList();
    final winners = GameDefinitions.winners(type, config, ids, totals);
    final isTie = winners.length != 1;
    final names = players
        .where((p) => winners.contains(p.id))
        .map((p) => p.fullName)
        .join(', ');
    final ordered = GameDefinitions.ranking(type, config, ids, totals)
        .map((id) =>
            '${players.firstWhere((p) => p.id == id).fullName}: ${GameDefinitions.displayedTotals(type, config, totals)[id] ?? 0}')
        .join('\n');
    if (isTie) return '${l10n.tieResult}\n$ordered';
    return '$names\n$ordered';
  }
}
