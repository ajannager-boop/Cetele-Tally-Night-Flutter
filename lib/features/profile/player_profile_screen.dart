import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/providers.dart';
import '../../core/model/game_definitions.dart';
import '../../core/model/game_type.dart';
import '../../core/model/player.dart';
import '../../core/text_normalize.dart';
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
    final finished = await repository.loadFinishedSessions();
    var games = 0;
    var wins = 0;
    final pairs = <int, (int, int, int)>{};
    final names = <int, String>{};
    for (final session in finished) {
      final snapshot = await repository.loadSnapshot(session.id);
      if (snapshot == null ||
          !snapshot.playersSeatOrder.any((p) => p.id == widget.player.id)) {
        continue;
      }
      for (final player in snapshot.playersSeatOrder) {
        names[player.id] = player.fullName;
      }
      games++;
      final type = GameType.fromStorageKey(session.gameType);
      if (type == null) continue;
      final seats = snapshot.playersSeatOrder.map((p) => p.id).toList();
      final winners = GameDefinitions.winners(
          type, snapshot.config, seats, snapshot.totalsByPlayerId);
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
                child: Center(
                    child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 840),
                        child: FutureBuilder<_ProfileStats>(
                            future: _stats,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return Center(child: Text(l10n.loadingMessage));
                              }
                              if (snapshot.hasError || !snapshot.hasData) {
                                return Center(child: Text(l10n.loadingError));
                              }
                              final data = snapshot.data!;
                              final pairs = [...data.headToHead]..sort((a, b) {
                                  final countOrder = b.$3.$3.compareTo(a.$3.$3);
                                  return countOrder != 0
                                      ? countOrder
                                      : turkishLower(a.$2)
                                          .compareTo(turkishLower(b.$2));
                                });
                              return ListView(
                                  padding: const EdgeInsets.all(20),
                                  children: [
                                    BrandCard(
                                        child: Row(children: [
                                      PlayerAvatar(
                                          label: widget.player.initials,
                                          colorIndex: widget.player.colorIndex,
                                          radius: 32),
                                      const SizedBox(width: 16),
                                      Expanded(
                                          child: Text(widget.player.fullName,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .headlineSmall))
                                    ])),
                                    const SizedBox(height: 12),
                                    Row(children: [
                                      Expanded(
                                          child: _MetricCard(
                                              label: l10n
                                                  .profileGamesFormat(0)
                                                  .replaceAll(
                                                      RegExp(r':\s*0$'), ''),
                                              value: data.games)),
                                      const SizedBox(width: 12),
                                      Expanded(
                                          child: _MetricCard(
                                              label: l10n
                                                  .profileWinsFormat(0)
                                                  .replaceAll(
                                                      RegExp(r':\s*0$'), ''),
                                              value: data.wins))
                                    ]),
                                    const SizedBox(height: 20),
                                    Text(l10n.profileHeadToHead,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge),
                                    if (pairs.isEmpty)
                                      EmptyState(
                                          icon: Icons.compare_arrows_rounded,
                                          message: l10n.profileNoGames)
                                    else
                                      ...pairs.map((entry) => BrandCard(
                                              child: Row(children: [
                                            const Icon(Icons.person_rounded),
                                            const SizedBox(width: 12),
                                            Expanded(child: Text(entry.$2)),
                                            Text(
                                                l10n.profileH2hFormat(
                                                    widget.player.fullName,
                                                    entry.$3.$1,
                                                    entry.$2,
                                                    entry.$3.$2),
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleMedium)
                                          ]))),
                                  ]);
                            }))))));
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value});
  final String label;
  final int value;
  @override
  Widget build(BuildContext context) => BrandCard(
          child: Column(children: [
        Text('$value',
            style: Theme.of(context)
                .textTheme
                .headlineMedium
                ?.copyWith(color: Theme.of(context).colorScheme.primary)),
        const SizedBox(height: 4),
        Text(label, textAlign: TextAlign.center)
      ]));
}
