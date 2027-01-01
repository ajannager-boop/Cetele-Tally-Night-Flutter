import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/db/providers.dart';
import '../../core/db/session_repository.dart';
import '../../core/model/game_type.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_background.dart';
import '../../core/widgets/adaptive.dart';
import '../../core/widgets/app_navigator.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/game_name.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../core/settings/settings.dart';
import '../account/account_screen.dart';
import '../account/account_service.dart';
import '../game/generic_game_screen.dart';
import '../guide/guide_screen.dart';
import '../history/history_screen.dart';
import '../kut/kut_setup_screen.dart';
import '../players/players_screen.dart';
import '../settings/settings_screen.dart';
import '../sharing/sharing_widgets.dart';
import '../setup/custom_games_screen.dart';
import '../setup/generic_setup_screen.dart';
import '../statistics/statistics_screen.dart';
import '../tools/tools_screen.dart';

final activeGamesProvider = StreamProvider<List<ActiveSessionSummary>>(
  (ref) => ref.watch(sessionRepositoryProvider).watchActiveSummaries(limit: 10),
);

final playerCountProvider = StreamProvider<int>(
  (ref) => ref.watch(playerRepositoryProvider).playerCount,
);

final appVersionProvider = FutureProvider<String>(
  (ref) async => (await PackageInfo.fromPlatform()).version,
);

String gameDisplayName(AppLocalizations l10n, GameType type) => switch (type) {
      GameType.kut => l10n.gameNameKut,
      GameType.king => l10n.gameNameKing,
      GameType.okey101 => l10n.gameNameOkey101,
      GameType.okeyClassic => l10n.gameNameClassicOkey,
      GameType.batak => l10n.gameNameBatak,
      GameType.pisti => l10n.gameNamePisti,
      GameType.tavla => l10n.gameNameTavla,
      GameType.custom => l10n.gameNameCustom,
    };

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final activeGames = ref.watch(activeGamesProvider);
    final playerCount = ref.watch(playerCountProvider).value ?? 0;
    final version = ref.watch(appVersionProvider).value;
    final expanded = Adaptive.isExpanded(context);
    final wide = Adaptive.isWide(context);

    Future<void> openSettings() async {
      await AppNavigator.pushUnique<void>(
          context, 'settings', (_) => const SettingsScreen());
      if (context.mounted) ref.invalidate(activeGamesProvider);
    }

    final navCards = <Widget>[
      _HomeNavCard(
        icon: Icons.groups_rounded,
        accent: (BrandColors.green, const Color(0xFF12A150)),
        title: l10n.homePlayers,
        subtitle: l10n.playersRegistered(playerCount),
        onTap: () => AppNavigator.pushUnique<void>(
            context, 'players', (_) => const PlayersScreen()),
      ),
      _HomeNavCard(
        icon: Icons.history_rounded,
        accent: (BrandColors.tea, BrandColors.teaLight),
        title: l10n.homeHistory,
        subtitle: l10n.homeHistorySub,
        onTap: () => AppNavigator.pushUnique<void>(
            context, 'history', (_) => const HistoryScreen()),
      ),
      _HomeNavCard(
        icon: Icons.leaderboard_rounded,
        accent: (const Color(0xFF8F6B14), BrandColors.gold),
        title: l10n.statisticsTitle,
        subtitle: l10n.homeStatisticsSub,
        onTap: () => AppNavigator.pushUnique<void>(
            context, 'statistics', (_) => const StatisticsScreen()),
      ),
      _HomeNavCard(
        icon: Icons.handyman_rounded,
        accent: (const Color(0xFF0E5A6E), const Color(0xFF1B9AAA)),
        title: l10n.toolsTitle,
        subtitle: l10n.toolsSubtitle,
        onTap: () => AppNavigator.pushUnique<void>(
            context, 'tools', (_) => const ToolsScreen()),
      ),
    ];

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: BrandBackground(
          child: SafeArea(
            child: AdaptiveContent(
              maxWidth: Adaptive.gridMaxWidth,
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 32, 20, 28),
                    sliver: SliverList.list(children: [
                      _HomeHeader(onSettings: openSettings),
                      const SizedBox(height: 18),
                      _NewGameHero(
                        wide: wide,
                        onTap: () => AppNavigator.pushUnique<void>(
                            context,
                            'game-selection',
                            (_) => const GameSelectionScreen()),
                      ),
                      activeGames.when(
                        loading: () => const Padding(
                            padding: EdgeInsets.all(18), child: BrandLoading()),
                        error: (error, stack) => Padding(
                          padding: const EdgeInsets.only(top: 14),
                          child: BrandCard(
                              child: Row(children: [
                            Expanded(child: Text(l10n.loadingError)),
                            TextButton(
                                onPressed: () =>
                                    ref.invalidate(activeGamesProvider),
                                child: Text(l10n.feedbackRetry))
                          ])),
                        ),
                        data: (games) => games.isEmpty
                            ? const SizedBox.shrink()
                            : _ActiveGames(games: games),
                      ),
                      const _AccountIntroCard(),
                      const TagsEntryCard(),
                      const JoinedGamesSection(),
                      const SizedBox(height: 14),
                      if (expanded)
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var i = 0; i < navCards.length; i++) ...[
                                if (i > 0) const SizedBox(width: 14),
                                Expanded(child: navCards[i]),
                              ],
                            ],
                          ),
                        )
                      else ...[
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(child: navCards[0]),
                              const SizedBox(width: 14),
                              Expanded(child: navCards[1]),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(child: navCards[2]),
                              const SizedBox(width: 14),
                              Expanded(child: navCards[3]),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      BrandCard(
                        onTap: openSettings,
                        padding: const EdgeInsets.all(16),
                        child: Row(children: [
                          const GradientBadge(
                            colors: (Color(0xFF37474F), Color(0xFF78909C)),
                            size: 48,
                            child: Icon(Icons.settings_rounded,
                                color: BrandColors.cream, size: 26),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(l10n.settingsTitle,
                                      style: theme.textTheme.titleMedium),
                                  Text(l10n.homeSettingsSub,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                              color: theme.colorScheme
                                                  .onSurfaceVariant)),
                                ]),
                          ),
                          Icon(Icons.chevron_right_rounded,
                              color: theme.colorScheme.onSurfaceVariant),
                        ]),
                      ),
                      if (version != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 20),
                          child: Text(
                            l10n.homeFooter(version),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant
                                    .withValues(alpha: .75)),
                          ),
                        ),
                    ]),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.onSettings});
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Row(children: [
      Container(
        width: 62,
        height: 62,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [BrandColors.deepGreen, BrandColors.green]),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: BrandColors.gold.withValues(alpha: .35)),
        ),
        child: const TeaGlassLogo(size: 56),
      ),
      const SizedBox(width: 14),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l10n.homeTitle, style: theme.textTheme.displaySmall),
          Text(l10n.homeTagline,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ]),
      ),
      Container(
        // Çerçeve 2px yer kaplar; butonun 48dp hedefi korunur.
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: theme.colorScheme.surfaceContainer.withValues(alpha: .85),
          border: Border.all(color: theme.colorScheme.outlineVariant),
        ),
        child: IconButton(
          tooltip: l10n.settings,
          onPressed: onSettings,
          icon: const Icon(Icons.settings_rounded),
        ),
      ),
    ]);
  }
}

/// Android NewGameHero: yeşil degrade, altın ışıma, çetele çentikleri,
/// altın hap buton ve çay bardağı görseli.
class _NewGameHero extends StatelessWidget {
  const _NewGameHero({required this.wide, required this.onTap});
  final bool wide;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Card(
      color: Colors.transparent,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      child: InkWell(
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [
              Color(0xFF0B4A24),
              BrandColors.green,
              Color(0xFF0E7A3E),
            ]),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: BrandColors.gold.withValues(alpha: .30)),
          ),
          child: Stack(children: [
            Positioned.fill(
              child: CustomPaint(painter: _HeroGlowPainter()),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, 10, 20),
              child: Row(children: [
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.newGame,
                            style: theme.textTheme.headlineLarge
                                ?.copyWith(color: BrandColors.cream)),
                        const SizedBox(height: 6),
                        Text(l10n.homeNewGameSub,
                            style: theme.textTheme.bodyMedium?.copyWith(
                                color:
                                    BrandColors.cream.withValues(alpha: .85))),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 9),
                          decoration: BoxDecoration(
                            color: BrandColors.gold,
                            borderRadius: BorderRadius.circular(50),
                          ),
                          // Dar ekran + büyük yazıda hap metni taşmasın.
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            const Icon(Icons.play_arrow_rounded,
                                size: 18, color: Color(0xFF2E1F00)),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(l10n.newGame,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                      color: const Color(0xFF2E1F00))),
                            ),
                          ]),
                        ),
                      ]),
                ),
                TeaGlassLogo(size: wide ? 150 : 118),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _HeroGlowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.92, size.height * 0.1);
    final radius = size.width * 0.55;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(colors: [
          BrandColors.gold.withValues(alpha: .35),
          Colors.transparent,
        ]).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
    drawTallyMarks(canvas, Offset(size.width * 0.58, size.height * 0.58), 0.55,
        BrandColors.cream.withValues(alpha: .10));
  }

  @override
  bool shouldRepaint(_HeroGlowPainter old) => false;
}

class _HomeNavCard extends StatelessWidget {
  const _HomeNavCard({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final (Color, Color) accent;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BrandCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 100),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          GradientBadge(
            colors: accent,
            size: 48,
            child: Icon(icon, color: BrandColors.cream, size: 26),
          ),
          const SizedBox(height: 10),
          Text(title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium),
          const SizedBox(height: 2),
          Text(subtitle,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ]),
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
    final theme = Theme.of(context);
    final first = widget.games.first;
    final otherCount = widget.games.length - 1;
    final wide = Adaptive.isWide(context);
    final others = widget.games.skip(1).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(0, 14, 0, 14),
        child: Row(children: [
          Icon(Icons.play_arrow_rounded,
              size: 20,
              color: theme.brightness == Brightness.dark
                  ? BrandColors.gold
                  : theme.colorScheme.secondary),
          const SizedBox(width: 8),
          Text(l10n.homeContinueGame, style: theme.textTheme.titleLarge),
        ]),
      ),
      _ActiveGameCard(summary: first),
      if (otherCount > 0) ...[
        const SizedBox(height: 14),
        BrandCard(
          onTap: () => setState(() => _expanded = !_expanded),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(children: [
            Expanded(
                child: Text(l10n.homeOtherActiveGames(otherCount),
                    style: theme.textTheme.titleSmall)),
            Icon(
                _expanded
                    ? Icons.expand_less_rounded
                    : Icons.expand_more_rounded,
                color: theme.colorScheme.onSurfaceVariant),
          ]),
        ),
        if (_expanded)
          if (wide)
            for (var i = 0; i < others.length; i += 2)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _ActiveGameCard(summary: others[i])),
                    const SizedBox(width: 14),
                    Expanded(
                        child: i + 1 < others.length
                            ? _ActiveGameCard(summary: others[i + 1])
                            : const SizedBox.shrink()),
                  ],
                ),
              )
          else
            ...others.map((summary) => Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: _ActiveGameCard(summary: summary),
                )),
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
    final theme = Theme.of(context);
    final type = GameType.fromStorageKey(summary.session.gameType);
    final date = formatActiveGameDate(context,
        DateTime.fromMillisecondsSinceEpoch(summary.session.createdAt));
    final names = summary.playersSeatOrder.map((p) => p.fullName).join(', ');
    final title = type == null
        ? l10n.gameNameCustom
        : gameTitleOf(l10n, type, summary.config);
    return BrandCard(
      padding: const EdgeInsets.all(14),
      borderColor: BrandColors.gold.withValues(alpha: .35),
      onTap: () => AppNavigator.pushUnique<void>(
          context,
          'game-${summary.session.id}',
          (_) => GenericGameScreen(sessionId: summary.session.id)),
      child: Row(children: [
        if (type != null)
          GradientBadge(
            colors: gameAccent(type),
            size: 54,
            child: GameGlyph(type: type),
          )
        else
          const GradientBadge(
            colors: (Color(0xFF5A2E6E), Color(0xFFB06BD9)),
            size: 54,
            child: GameGlyph(type: GameType.custom),
          ),
        const SizedBox(width: 14),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium),
          const SizedBox(height: 2),
          Text(names,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: 4),
          Text(l10n.activeGameDate(summary.roundCount, date),
              style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.brightness == Brightness.dark
                      ? BrandColors.gold
                      : theme.colorScheme.secondary)),
        ])),
        IconButton(
            tooltip: l10n.commonDelete,
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                          title: Text(l10n.activeDeleteTitle),
                          content: Text(l10n.activeDeleteConfirm),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: Text(l10n.commonCancel)),
                            TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: Text(l10n.commonDelete,
                                    style: TextStyle(
                                        color: theme.colorScheme.error)))
                          ]));
              if (confirmed == true) {
                await ref
                    .read(sessionRepositoryProvider)
                    .deleteSession(summary.session.id);
                if (context.mounted) ref.invalidate(activeGamesProvider);
              }
            },
            icon: Icon(Icons.delete_rounded, color: theme.colorScheme.error)),
      ]),
    );
  }
}

/// Android aktif oyun tarihi: DateFormat MEDIUM + SHORT
/// (TR "18 Ara 2026 20:30", EN "Dec 18, 2026, 8:30 PM").
String formatActiveGameDate(BuildContext context, DateTime date) {
  final localizations = MaterialLocalizations.of(context);
  final medium = localizations.formatMediumDate(date);
  final withYear =
      medium.contains('${date.year}') ? medium : '$medium ${date.year}';
  return '$withYear '
      '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(date))}';
}

String gameSubtitle(AppLocalizations l10n, GameType type) => switch (type) {
      GameType.kut => l10n.gameKutSub,
      GameType.king => l10n.gameKingSub,
      GameType.okey101 => l10n.game101Sub,
      GameType.okeyClassic => l10n.gameOkeySub,
      GameType.batak => l10n.gameBatakSub,
      GameType.pisti => l10n.gamePistiSub,
      GameType.tavla => l10n.gameTavlaSub,
      GameType.custom => l10n.gameCustomSub,
    };

class GameSelectionScreen extends StatelessWidget {
  const GameSelectionScreen({super.key, this.resumeGameId});
  final int? resumeGameId;

  void _open(BuildContext context, GameType type) {
    if (type == GameType.kut) {
      AppNavigator.pushUnique<void>(
          context, 'kut-setup', (_) => const KutSetupScreen());
    } else if (type == GameType.custom) {
      AppNavigator.pushUnique<void>(
          context, 'custom-games', (_) => const CustomGamesScreen());
    } else {
      AppNavigator.pushUnique<void>(context, 'setup-${type.storageKey}',
          (_) => GenericSetupScreen(type: type));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final width = MediaQuery.sizeOf(context).width;
    // Android: >=1200dp 4, >=840dp 3, >=600dp 2 sütun, telefonda liste.
    final columns =
        width >= 1200 ? 4 : (width >= 840 ? 3 : (width >= 600 ? 2 : 1));

    // Android Nasıl Oynanır: secondaryContainer zemin, altın ikon,
    // radius 22, padding 18x14.
    Widget guideCard() => BrandCard(
          onTap: () => AppNavigator.pushUnique<void>(
              context, 'guide', (_) => const GuideScreen()),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          radius: const Radius.circular(22),
          backgroundColor:
              theme.colorScheme.secondaryContainer.withValues(alpha: .75),
          borderColor: BrandColors.gold.withValues(alpha: .35),
          child: Row(children: [
            const Icon(Icons.menu_book_rounded,
                color: BrandColors.gold, size: 24),
            const SizedBox(width: 12),
            Expanded(
                child: Text(l10n.guideTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium)),
            Icon(Icons.chevron_right_rounded,
                color: theme.colorScheme.onSurfaceVariant),
          ]),
        );

    Widget gameCard(GameType type) {
      final accent = gameAccent(type);
      // Izgarada kart daralır: rozet/aralık küçülür, başlık tek satırda
      // sığacak kadar ölçeklenir ("Backgammon" Backgammo/n bölünmez).
      final grid = columns > 1;
      return BrandCard(
        onTap: () => _open(context, type),
        padding: EdgeInsets.all(grid ? 14 : 12),
        borderColor: accent.$2.withValues(alpha: .35),
        child: Row(children: [
          GradientBadge(
            colors: accent,
            size: grid ? 52 : 48,
            child: GameGlyph(type: type, size: grid ? 34 : 30),
          ),
          SizedBox(width: grid ? 12 : 12),
          Expanded(
            child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(gameDisplayName(l10n, type),
                        maxLines: 1,
                        softWrap: false,
                        style: theme.textTheme.titleLarge),
                  ),
                  const SizedBox(height: 2),
                  Text(gameSubtitle(l10n, type),
                      maxLines: grid ? 2 : 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant)),
                ]),
          ),
          Icon(Icons.chevron_right_rounded,
              size: grid ? 20 : 24, color: accent.$2),
        ]),
      );
    }

    return Scaffold(
      body: BrandBackground(
        child: SafeArea(
          child: AdaptiveContent(
            maxWidth: Adaptive.gridMaxWidth,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
              children: [
                // Android başlık bloğu: geri dairesi + serif başlık + alt başlık.
                Row(children: [
                  BrandBackButton(tooltip: l10n.commonBack),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.gamesTitle,
                              style: theme.textTheme.headlineLarge),
                          Text(l10n.gamesSubtitle,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant)),
                        ]),
                  ),
                ]),
                const SizedBox(height: 12),
                guideCard(),
                const SizedBox(height: 12),
                if (columns == 1)
                  for (final type in GameType.values)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: gameCard(type),
                    )
                else
                  for (var i = 0; i < GameType.values.length; i += columns)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var j = 0; j < columns; j++) ...[
                              if (j > 0) const SizedBox(width: 12),
                              Expanded(
                                child: i + j < GameType.values.length
                                    ? gameCard(GameType.values[i + j])
                                    : const SizedBox.shrink(),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ana sayfada küçük, kapatılabilir hesap tanıtım kartı (§2.2): yalnız
/// hesapsızken ve kapatılmamışsa görünür, ısrar yok.
class _AccountIntroCard extends ConsumerStatefulWidget {
  const _AccountIntroCard();

  @override
  ConsumerState<_AccountIntroCard> createState() => _AccountIntroCardState();
}

class _AccountIntroCardState extends ConsumerState<_AccountIntroCard> {
  bool _dismissed = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final user = ref.watch(accountUserProvider).value;
    final prefs = ref.watch(sharedPreferencesProvider);
    if (user != null ||
        _dismissed ||
        (prefs.getBool('account_intro_dismissed') ?? false)) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: BrandCard(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        // Dar ekran + büyük yazıda eylem butonu satıra sığmıyordu
        // (320dp textScale 2'de taşma): buton alt satırda sağda.
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              const GradientBadge(
                colors: (Color(0xFF6E520E), BrandColors.gold),
                size: 44,
                child: Icon(Icons.cloud_rounded,
                    color: BrandColors.cream, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.accountHomeCardTitle,
                        style: theme.textTheme.titleSmall),
                    Text(
                      l10n.accountHomeCardBody,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: l10n.commonCancel,
                icon: const Icon(Icons.close_rounded, size: 20),
                onPressed: () async {
                  await prefs.setBool('account_intro_dismissed', true);
                  if (mounted) setState(() => _dismissed = true);
                },
              ),
            ]),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => AppNavigator.pushUnique<void>(
                    context, 'account', (_) => const AccountScreen()),
                child: Text(l10n.accountHomeCardAction),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
