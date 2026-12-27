import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/providers.dart';
import '../../core/db/session_repository.dart';
import '../../core/model/game_type.dart';
import '../../core/theme/brand_background.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/app_navigator.dart';
import '../../l10n/generated/app_localizations.dart';
import '../game/generic_game_screen.dart';
import '../guide/guide_screen.dart';
import '../history/history_screen.dart';
import '../kut/kut_setup_screen.dart';
import '../players/players_screen.dart';
import '../settings/settings_screen.dart';
import '../setup/custom_games_screen.dart';
import '../setup/generic_setup_screen.dart';
import '../statistics/statistics_screen.dart';
import '../tools/tools_screen.dart';

final activeGamesProvider = FutureProvider<List<ActiveSessionSummary>>(
  (ref) => ref.watch(sessionRepositoryProvider).loadActiveSummaries(limit: 10),
);

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final activeGames = ref.watch(activeGamesProvider);
    final wide = MediaQuery.sizeOf(context).width >= 840;

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: BrandBackground(
          child: SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(24, 28, 24, 36),
                      sliver: SliverList.list(children: [
                        Row(children: [
                          Image.asset('assets/images/cetele_icon.png',
                              width: 42, height: 42),
                          const SizedBox(width: 12),
                          Expanded(
                              child: Text(l10n.homeTitle,
                                  style: theme.textTheme.headlineMedium)),
                          IconButton(
                              tooltip: l10n.settings,
                              onPressed: () async {
                                await AppNavigator.pushUnique<void>(context,
                                    'settings', (_) => const SettingsScreen());
                                if (context.mounted) {
                                  ref.invalidate(activeGamesProvider);
                                }
                              },
                              icon: const Icon(Icons.settings_outlined)),
                        ]),
                        const SizedBox(height: 22),
                        BrandCard(
                          onTap: () => AppNavigator.pushUnique<void>(
                              context,
                              'game-selection',
                              (_) => const GameSelectionScreen()),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 22),
                          child: Row(children: [
                            Icon(Icons.add_circle_outline,
                                size: 34, color: theme.colorScheme.primary),
                            const SizedBox(width: 16),
                            Expanded(
                                child: Text(l10n.newGame,
                                    style: theme.textTheme.titleLarge)),
                            const Icon(Icons.arrow_forward_ios, size: 18),
                          ]),
                        ),
                        const SizedBox(height: 12),
                        activeGames.when(
                          loading: () => const Padding(
                              padding: EdgeInsets.all(18),
                              child:
                                  Center(child: CircularProgressIndicator())),
                          error: (error, stack) => BrandCard(
                              child: Row(children: [
                            Expanded(child: Text(l10n.loadingError)),
                            TextButton(
                                onPressed: () =>
                                    ref.invalidate(activeGamesProvider),
                                child: Text(l10n.retry))
                          ])),
                          data: (games) => games.isEmpty
                              ? const SizedBox.shrink()
                              : _ActiveGames(games: games),
                        ),
                        const SizedBox(height: 18),
                        if (wide)
                          GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 3.2,
                            children: [
                              _HomeAction(
                                  icon: Icons.people_outline,
                                  label: l10n.players,
                                  onTap: () => AppNavigator.pushUnique<void>(
                                      context,
                                      'players',
                                      (_) => const PlayersScreen())),
                              _HomeAction(
                                  icon: Icons.history,
                                  label: l10n.history,
                                  onTap: () => AppNavigator.pushUnique<void>(
                                      context,
                                      'history',
                                      (_) => const HistoryScreen())),
                              _HomeAction(
                                  icon: Icons.query_stats,
                                  label: l10n.statistics,
                                  onTap: () => AppNavigator.pushUnique<void>(
                                      context,
                                      'statistics',
                                      (_) => const StatisticsScreen())),
                              _HomeAction(
                                  icon: Icons.handyman_outlined,
                                  label: l10n.tools,
                                  onTap: () => AppNavigator.pushUnique<void>(
                                      context,
                                      'tools',
                                      (_) => const ToolsScreen())),
                            ],
                          )
                        else ...[
                          _HomeAction(
                              icon: Icons.people_outline,
                              label: l10n.players,
                              onTap: () => AppNavigator.pushUnique<void>(
                                  context,
                                  'players',
                                  (_) => const PlayersScreen())),
                          _HomeAction(
                              icon: Icons.history,
                              label: l10n.history,
                              onTap: () => AppNavigator.pushUnique<void>(
                                  context,
                                  'history',
                                  (_) => const HistoryScreen())),
                          _HomeAction(
                              icon: Icons.query_stats,
                              label: l10n.statistics,
                              onTap: () => AppNavigator.pushUnique<void>(
                                  context,
                                  'statistics',
                                  (_) => const StatisticsScreen())),
                          _HomeAction(
                              icon: Icons.handyman_outlined,
                              label: l10n.tools,
                              onTap: () => AppNavigator.pushUnique<void>(
                                  context,
                                  'tools',
                                  (_) => const ToolsScreen())),
                        ],
                      ]),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActiveGames extends ConsumerStatefulWidget {
  const _ActiveGames({required this.games});
  final List<ActiveSessionSummary> games;
  @override
  ConsumerState<_ActiveGames> createState() => _ActiveGamesState();
}

class _ActiveGamesState extends ConsumerState<_ActiveGames> {
  bool _expanded = false;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final first = widget.games.first;
    final otherCount = widget.games.length - 1;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
          padding: const EdgeInsets.fromLTRB(4, 18, 4, 4),
          child: Text(l10n.continueGame,
              style: Theme.of(context).textTheme.titleMedium)),
      _ActiveGameCard(summary: first),
      if (otherCount > 0) ...[
        TextButton.icon(
            onPressed: () => setState(() => _expanded = !_expanded),
            icon: Icon(_expanded ? Icons.expand_less : Icons.expand_more),
            label: Text(l10n.otherActiveGames(otherCount))),
        if (_expanded)
          ...widget.games
              .skip(1)
              .map((summary) => _ActiveGameCard(summary: summary)),
      ],
    ]);
  }
}

class _ActiveGameCard extends ConsumerWidget {
  const _ActiveGameCard({required this.summary});
  final ActiveSessionSummary summary;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final date = MaterialLocalizations.of(context).formatMediumDate(
        DateTime.fromMillisecondsSinceEpoch(summary.session.createdAt));
    final names = summary.playersSeatOrder.map((p) => p.fullName).join(' · ');
    return BrandCard(
      onTap: () => AppNavigator.pushUnique<void>(
          context,
          'game-${summary.session.id}',
          (_) => GenericGameScreen(sessionId: summary.session.id)),
      child: Row(children: [
        Icon(_gameIcon(GameType.fromStorageKey(summary.session.gameType)),
            color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 14),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(names, maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          Text(l10n.activeGameDate(summary.roundCount, date),
              style: Theme.of(context).textTheme.bodySmall)
        ])),
        IconButton(
            tooltip: l10n.deleteGame,
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                          title: Text(l10n.deleteGame),
                          content: Text(l10n.deleteGameConfirm),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: Text(l10n.cancel)),
                            FilledButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: Text(l10n.deleteGame))
                          ]));
              if (confirmed == true) {
                await ref
                    .read(sessionRepositoryProvider)
                    .deleteSession(summary.session.id);
                ref.invalidate(activeGamesProvider);
              }
            },
            icon: const Icon(Icons.delete_outline)),
      ]),
    );
  }
}

class _HomeAction extends StatelessWidget {
  const _HomeAction(
      {required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: BrandCard(
          onTap: onTap,
          child: Row(children: [
            Icon(icon),
            const SizedBox(width: 12),
            Expanded(child: Text(label)),
            const Icon(Icons.chevron_right)
          ])));
}

class GameSelectionScreen extends StatelessWidget {
  const GameSelectionScreen({super.key, this.resumeGameId});
  final int? resumeGameId;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final types = GameType.values;
    final names = [
      l10n.gameNameKut,
      l10n.gameNameKing,
      l10n.gameNameOkey101,
      l10n.gameNameClassicOkey,
      l10n.gameNameBatak,
      l10n.gameNamePisti,
      l10n.gameNameTavla,
      l10n.gameNameCustom
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.newGame)),
      body: BrandBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: types.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: BrandCard(
                        onTap: () => AppNavigator.pushUnique<void>(
                            context, 'guide', (_) => const GuideScreen()),
                        child: Row(children: [
                          Icon(Icons.menu_book_outlined,
                              color: Theme.of(context).colorScheme.primary),
                          const SizedBox(width: 14),
                          Expanded(child: Text(l10n.guideTitle)),
                          const Icon(Icons.chevron_right)
                        ]),
                      ),
                    );
                  }
                  final type = types[index - 1];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: BrandCard(
                      onTap: () {
                        if (type == GameType.kut) {
                          AppNavigator.pushUnique<void>(context, 'kut-setup',
                              (_) => const KutSetupScreen());
                        } else if (type == GameType.custom) {
                          AppNavigator.pushUnique<void>(context, 'custom-games',
                              (_) => const CustomGamesScreen());
                        } else {
                          AppNavigator.pushUnique<void>(
                              context,
                              'setup-${type.storageKey}',
                              (_) => GenericSetupScreen(type: type));
                        }
                      },
                      child: Row(children: [
                        Icon(_gameIcon(type)),
                        const SizedBox(width: 14),
                        Expanded(child: Text(names[index - 1])),
                        const Icon(Icons.chevron_right)
                      ]),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

IconData _gameIcon(GameType? type) => switch (type) {
      GameType.kut => Icons.layers_outlined,
      GameType.king => Icons.casino_outlined,
      GameType.okey101 || GameType.okeyClassic => Icons.grid_4x4,
      GameType.batak => Icons.style_outlined,
      GameType.pisti => Icons.favorite_border,
      GameType.tavla => Icons.casino_outlined,
      GameType.custom => Icons.edit_note,
      null => Icons.sports_esports_outlined,
    };
