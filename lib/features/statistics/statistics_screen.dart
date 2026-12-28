import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/brand_background.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/game_name.dart';
import '../../l10n/generated/app_localizations.dart';
import '../history/history_providers.dart';
import 'statistics_calculator.dart';

final statisticsProvider = FutureProvider<StatisticsSummary>((ref) async {
  final entries = await ref.watch(finishedSessionsProvider.future);
  return computeStatistics(entries);
});

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(statisticsProvider);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: BrandAppBar(
          title: l10n.statisticsTitle, backTooltip: l10n.commonBack),
      body: BrandBackground(
        child: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
              child: async.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l10n.loadingError),
                      TextButton(
                        onPressed: () =>
                            ref.invalidate(finishedSessionsProvider),
                        child: Text(l10n.feedbackRetry),
                      ),
                    ],
                  ),
                ),
                data: (summary) => summary.isEmpty
                    ? EmptyState(
                        icon: Icons.query_stats_rounded,
                        message: l10n.statisticsEmptyTitle,
                        subtitle: l10n.statsEmptySub)
                    : _StatisticsBody(summary: summary),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatisticsBody extends StatelessWidget {
  const _StatisticsBody({required this.summary});

  final StatisticsSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        BrandCard(
          child: Wrap(
            spacing: 24,
            runSpacing: 14,
            children: [
              _statTile(theme, l10n.statsTotalGames, '${summary.totalGames}'),
              _statTile(theme, l10n.statsTotalRounds, '${summary.totalRounds}'),
              _statTile(
                  theme, l10n.statsUniquePlayers, '${summary.uniquePlayers}'),
              _statTile(theme, l10n.statsMostPlayed,
                  gameNameOf(l10n, summary.mostPlayedType)),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(l10n.statsPlayersTitle, style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        for (final stat in summary.players)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: BrandCard(
              child: Row(children: [
                PlayerAvatar(
                  label: stat.player.initials,
                  colorIndex: stat.player.colorIndex,
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(stat.player.fullName)),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(l10n.statsWinsFormat(stat.wins),
                        style: theme.textTheme.titleMedium),
                    Text(l10n.statsPlayedFormat(stat.played),
                        style: theme.textTheme.bodySmall),
                  ],
                ),
              ]),
            ),
          ),
        const SizedBox(height: 18),
        Text(l10n.statisticsTitle, style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        for (final type in summary.types)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: BrandCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    Expanded(
                      child: Text(gameNameOf(l10n, type.type),
                          style: theme.textTheme.titleMedium),
                    ),
                    Text('${l10n.statsGames}: ${type.games}',
                        style: theme.textTheme.bodySmall),
                  ]),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 16,
                    runSpacing: 6,
                    children: [
                      Text(
                        '${l10n.statsAverage}: ${type.average.toStringAsFixed(1)}',
                      ),
                      Text('${l10n.statsBest}: ${type.best}'),
                      Text('${l10n.statsWorst}: ${type.worst}'),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _statTile(ThemeData theme, String label, String value) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: theme.textTheme.bodySmall),
          const SizedBox(height: 2),
          Text(value, style: theme.textTheme.titleLarge),
        ],
      );
}
