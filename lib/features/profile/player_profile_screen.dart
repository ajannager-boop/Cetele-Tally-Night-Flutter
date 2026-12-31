import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/providers.dart';
import '../../core/model/game_definitions.dart';
import '../../core/model/game_type.dart';
import '../../core/model/player.dart';
import '../../core/theme/brand_background.dart';
import '../../core/widgets/common_widgets.dart';
import '../../l10n/generated/app_localizations.dart';

class _ProfileStats {
  const _ProfileStats(this.games, this.wins, this.headToHead);
  final int games;
  final int wins;
  final List<(int, String, (int, int, int))> headToHead;
}

class PlayerProfileScreen extends ConsumerStatefulWidget {
  const PlayerProfileScreen({super.key, required this.player});
  final PlayerRecord player;
  @override
  ConsumerState<PlayerProfileScreen> createState() =>
      _PlayerProfileScreenState();
}

class _PlayerProfileScreenState extends ConsumerState<PlayerProfileScreen> {
  late final Future<_ProfileStats> _stats = _load();
  Future<_ProfileStats> _load() async {
    final repository = ref.read(sessionRepositoryProvider);
    // Özet sorgusu: oyun başına tam snapshot yüklenmez.
    final finished = await repository.loadFinishedSummaries();
    var games = 0;
    var wins = 0;
    final pairs = <int, (int, int, int)>{};
    final names = <int, String>{};
    for (final summary in finished) {
      if (!summary.playersSeatOrder.any((p) => p.id == widget.player.id)) {
        continue;
      }
      for (final player in summary.playersSeatOrder) {
        names[player.id] = player.fullName;
      }
      games++;
      final type = GameType.fromStorageKey(summary.session.gameType);
      if (type == null) continue;
      final seats = summary.playersSeatOrder.map((p) => p.id).toList();
      final winners = GameDefinitions.winners(
          type, summary.config, seats, summary.totalsByPlayerId);
      if (winners.contains(widget.player.id)) wins++;
      for (final opponent in seats.where((id) => id != widget.player.id)) {
        final current = pairs[opponent] ?? (0, 0, 0);
        pairs[opponent] = (
          current.$1 + (winners.contains(widget.player.id) ? 1 : 0),
          current.$2 + (winners.contains(opponent) ? 1 : 0),
          current.$3 + 1,
        );
      }
    }
    // Aynı isimli rakipler kaybolmasın diye anahtar oyuncu id'si.
    return _ProfileStats(games, wins, [
      for (final pair in pairs.entries)
        if (names.containsKey(pair.key))
          (pair.key, names[pair.key]!, pair.value),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
        extendBodyBehindAppBar: true,
        appBar: BrandAppBar(
            title: l10n.playerProfileTitle, backTooltip: l10n.commonBack),
        body: BrandBackground(
            child: SafeArea(
                top: false,
                minimum: const EdgeInsets.only(top: 64),
                child: Center(
                    child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 840),
                        child: FutureBuilder<_ProfileStats>(
                            future: _stats,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const BrandLoading();
                              }
                              if (snapshot.hasError || !snapshot.hasData) {
                                return Center(child: Text(l10n.loadingError));
                              }
                              final data = snapshot.data!;
                              // Android sıralaması: galibiyet toplamı azalan.
                              final pairs = [...data.headToHead]..sort((a, b) =>
                                  (b.$3.$1 + b.$3.$2)
                                      .compareTo(a.$3.$1 + a.$3.$2));
                              return ListView(
                                  padding: const EdgeInsets.all(16),
                                  children: [
                                    BrandCard(
                                        child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                          Row(children: [
                                            PlayerAvatar(
                                                label: widget.player.initials,
                                                colorIndex:
                                                    widget.player.colorIndex,
                                                radius: 34),
                                            const SizedBox(width: 12),
                                            Expanded(
                                                child: Text(
                                                    widget.player.fullName,
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .headlineSmall))
                                          ]),
                                          const SizedBox(height: 10),
                                          Text(l10n
                                              .profileGamesFormat(data.games)),
                                          const SizedBox(height: 10),
                                          Text(l10n
                                              .profileWinsFormat(data.wins)),
                                          if (data.games == 0) ...[
                                            const SizedBox(height: 10),
                                            Text(l10n.profileNoGames,
                                                style: TextStyle(
                                                    color: Theme.of(context)
                                                        .colorScheme
                                                        .onSurfaceVariant)),
                                          ],
                                        ])),
                                    if (pairs.isNotEmpty) ...[
                                      const SizedBox(height: 12),
                                      Text(l10n.profileHeadToHead,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(
                                                  fontWeight: FontWeight.bold)),
                                      for (final entry in pairs) ...[
                                        const SizedBox(height: 12),
                                        BrandCard(
                                            padding: const EdgeInsets.all(12),
                                            // Uzun isimler yan yana taşıyordu:
                                            // rakip adı üstte, skor altta.
                                            child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(entry.$2),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                      l10n.profileH2hFormat(
                                                          widget
                                                              .player.fullName,
                                                          entry.$3.$1,
                                                          entry.$2,
                                                          entry.$3.$2),
                                                      style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.w600))
                                                ])),
                                      ],
                                    ],
                                  ]);
                            }))))));
  }
}
