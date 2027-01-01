import 'package:material_ui/material_ui.dart';

import '../../core/model/game_definitions.dart';
import '../../core/model/game_type.dart';
import '../../core/model/player.dart';
import '../../core/widgets/common_widgets.dart';
import '../../l10n/generated/app_localizations.dart';
import '../king/king_engine.dart';

/// Android sonuç içeriği: kupa + Kazanan/Beraberlik, ofset/King notları,
/// takım kartları, oyuncu kartları (kazanan vurgulu, King durum etiketi).
/// Dış kart yoktur; açık liste.
class ResultContent extends StatelessWidget {
  const ResultContent(
      {super.key,
      required this.type,
      required this.config,
      required this.players,
      required this.totals,
      this.earlyFinish = false,
      this.handScores = const []});
  final GameType type;
  final Map<String, String> config;
  final List<PlayerRecord> players;
  final Map<int, int> totals;
  final bool earlyFinish;

  /// El el puanlar (cezalar dahil, el sırasıyla); verilirse sonuç
  /// kartlarının altında döküm gösterilir.
  final List<({int roundIndex, Map<int, int> scores})> handScores;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final ids = players.map((player) => player.id).toList();
    final winners = GameDefinitions.winners(type, config, ids, totals);
    final teams = GameDefinitions.isTeams(type, config) && ids.length == 4;
    final tied = GameDefinitions.isTie(type, config, ids, totals);
    final offset = GameDefinitions.startOffset(type, config);
    final displayed = GameDefinitions.displayedTotals(type, config, totals);
    final teamTotals = teams
        ? GameDefinitions.teamScores(type, config, ids, totals).map((k, v) =>
            MapEntry(
                k,
                v +
                    (type == GameType.okeyClassic &&
                            config['teamScoring'] == 'team'
                        ? offset
                        : 0)))
        : const <int, int>{};
    final kingMade = type == GameType.king &&
        config.containsKey(GameDefinitions.keyKingMadeWinner);
    final ranking = GameDefinitions.ranking(type, config, ids, totals);
    final teamOrder = [0, 1]..sort((a, b) {
        final va = teamTotals[a] ?? 0;
        final vb = teamTotals[b] ?? 0;
        return GameDefinitions.winnerHighest(type, config)
            ? vb.compareTo(va)
            : va.compareTo(vb);
      });

    final winnerNames = players
        .where((p) => winners.contains(p.id))
        .map((p) => p.fullName)
        .join(', ');
    // Kaybeden: beraberlik yoksa sıralamanın sonundaki(ler); kazananla
    // aynı puandaysa işaretlenmez.
    final displayedValues = displayed.values.toList();
    final worstValue = displayedValues.isEmpty
        ? null
        : (GameDefinitions.winnerHighest(type, config)
            ? displayedValues.reduce((a, b) => a < b ? a : b)
            : displayedValues.reduce((a, b) => a > b ? a : b));
    final loserIds = (tied || teams || worstValue == null)
        ? const <int>{}
        : {
            for (final p in players)
              if (displayed[p.id] == worstValue && !winners.contains(p.id))
                p.id,
          };
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Icon(Icons.emoji_events_rounded,
          size: 56, color: theme.colorScheme.primary),
      const SizedBox(height: 8),
      Text(
          tied
              ? l10n.kutTieTitle
              : winners.length > 1
                  ? l10n.resultWinnersTitle
                  : l10n.kutWinnerTitle,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold)),
      if (winnerNames.isNotEmpty) ...[
        const SizedBox(height: 4),
        Text(winnerNames,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700, color: theme.colorScheme.primary)),
      ],
      if (offset != 0)
        Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(l10n.genericResultStartOffsetNote,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant))),
      if (kingMade) ...[
        const SizedBox(height: 8),
        Text(l10n.kingMadeBanner,
            textAlign: TextAlign.center,
            style: TextStyle(
                color: theme.colorScheme.primary, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(l10n.kingEarlyFinishNote,
            textAlign: TextAlign.center,
            style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
      ] else if (type == GameType.king && !earlyFinish) ...[
        // Erken bitirmede toplam dengesi beklenmez; iç doğrulama
        // mesajı kullanıcıya gösterilmez.
        const SizedBox(height: 8),
        Builder(builder: (context) {
          final expected = KingEngine.expectedMatchTotal(config);
          final actual = totals.values.fold(0, (a, b) => a + b);
          final balanced = actual == expected;
          return Text(
            balanced
                ? l10n.kingSumOkFormat(expected)
                : l10n.kingSumWarnFormat(expected, actual),
            textAlign: TextAlign.center,
            style: TextStyle(
                color: balanced
                    ? theme.colorScheme.primary
                    : theme.colorScheme.error),
          );
        }),
      ],
      if (earlyFinish && !kingMade)
        Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(l10n.earlyFinishNote, textAlign: TextAlign.center)),
      const SizedBox(height: 16),
      if (teams)
        for (final team in teamOrder) ...[
          Builder(builder: (context) {
            final members = [
              for (var i = 0; i < players.length; i++)
                if (GameDefinitions.teamOf(i) == team) players[i],
            ];
            final teamWon = members.any((p) => winners.contains(p.id));
            return BrandCard(
              padding: const EdgeInsets.all(16),
              backgroundColor: teamWon
                  ? theme.colorScheme.primaryContainer
                  : theme.colorScheme.surface,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                          child: Text(l10n.teamLabel(team + 1),
                              style: theme.textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold))),
                      if (teamWon)
                        Icon(Icons.emoji_events_rounded,
                            color: theme.colorScheme.primary),
                      const SizedBox(width: 12),
                      Text('${teamTotals[team] ?? 0}',
                          style: theme.textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold)),
                    ]),
                    const SizedBox(height: 6),
                    Text(members.map((p) => p.fullName).join(' · '),
                        style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant)),
                  ]),
            );
          }),
          const SizedBox(height: 12),
        ],
      for (final id in ranking) ...[
        Builder(builder: (context) {
          final player = players.firstWhere((item) => item.id == id);
          final isWinner = winners.contains(id);
          final status = type == GameType.king
              ? KingEngine.statusFor(
                  displayed[id] ?? 0, config['kingBatanRule'])
              : null;
          return BrandCard(
            padding: const EdgeInsets.all(16),
            backgroundColor: isWinner
                ? theme.colorScheme.primaryContainer
                : theme.colorScheme.surface,
            child: Row(children: [
              PlayerAvatar(
                  label: player.initials, colorIndex: player.colorIndex),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(player.fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600)),
                    // Etiket ismin altında: dar ekran + büyük yazıda
                    // satır sağa taşmaz.
                    if (loserIds.contains(id) && status == null)
                      Text(l10n.resultLoser,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.error)),
                    if (status != null)
                      Text(
                        switch (status) {
                          KingStatus.out => l10n.kingOut,
                          KingStatus.between => l10n.kingBetween,
                          KingStatus.batan => l10n.kingIn,
                        },
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: switch (status) {
                            KingStatus.out => theme.colorScheme.primary,
                            KingStatus.between =>
                              theme.colorScheme.onSurfaceVariant,
                            KingStatus.batan => theme.colorScheme.error,
                          },
                        ),
                      ),
                  ],
                ),
              ),
              if (isWinner)
                Icon(Icons.emoji_events_rounded,
                    color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Text('${displayed[id] ?? 0}',
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold)),
            ]),
          );
        }),
        const SizedBox(height: 12),
      ],
      if (handScores.isNotEmpty) ...[
        const SizedBox(height: 4),
        Text(l10n.resultHandBreakdown,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        BrandCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final hand in handScores) ...[
                if (hand != handScores.first) const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 64,
                      child: Text(l10n.genericHandFormat(hand.roundIndex),
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700)),
                    ),
                    Expanded(
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 4,
                        children: [
                          for (final player in players)
                            Text(
                                '${player.fullName}: ${hand.scores[player.id] ?? 0}',
                                style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
      ],
    ]);
  }

  String shareText(AppLocalizations l10n) {
    final ids = players.map((player) => player.id).toList();
    final winners = GameDefinitions.winners(type, config, ids, totals);
    final isTie = GameDefinitions.isTie(type, config, ids, totals);
    final names = players
        .where((p) => winners.contains(p.id))
        .map((p) => p.fullName)
        .join(', ');
    final teams = GameDefinitions.isTeams(type, config) && ids.length == 4;
    final String ordered;
    if (teams) {
      final offset = GameDefinitions.startOffset(type, config);
      final scores = GameDefinitions.teamScores(type, config, ids, totals).map(
          (k, v) => MapEntry(
              k,
              v +
                  (type == GameType.okeyClassic &&
                          config['teamScoring'] == 'team'
                      ? offset
                      : 0)));
      final order = [0, 1]..sort((a, b) {
          final va = scores[a] ?? 0;
          final vb = scores[b] ?? 0;
          return GameDefinitions.winnerHighest(type, config)
              ? vb.compareTo(va)
              : va.compareTo(vb);
        });
      ordered = order
          .map((team) => '${l10n.teamLabel(team + 1)} (${[
                for (var i = 0; i < players.length; i++)
                  if (GameDefinitions.teamOf(i) == team) players[i].fullName,
              ].join(' & ')}): ${scores[team] ?? 0}')
          .join('\n');
    } else {
      ordered = GameDefinitions.ranking(type, config, ids, totals)
          .map((id) =>
              '${players.firstWhere((p) => p.id == id).fullName}: ${GameDefinitions.displayedTotals(type, config, totals)[id] ?? 0}')
          .join('\n');
    }
    if (isTie) return '${l10n.tieResult}\n$ordered';
    return '$names\n$ordered';
  }
}
