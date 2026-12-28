import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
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
        // Android StatRow paritesi: etiket solda soluk, değer sağda
        // kalın altın (açık temada koyu altın).
        BrandCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _StatRow(l10n.statsTotalGames, '${summary.totalGames}'),
              const SizedBox(height: 8),
              _StatRow(l10n.statsTotalRounds, '${summary.totalRounds}'),
              const SizedBox(height: 8),
              _StatRow(l10n.statsUniquePlayers, '${summary.uniquePlayers}'),
              if (summary.mostPlayedType != null) ...[
                const SizedBox(height: 8),
                _StatRow(l10n.statsMostPlayed,
                    gameNameOf(l10n, summary.mostPlayedType)),
              ],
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
}

/// Android StatRow: SpaceBetween satır, etiket onSurfaceVariant,
/// değer kalın brandGoldText (koyu temada altın, açıkta #8F6B14).
class _StatRow extends StatelessWidget {
  const _StatRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gold = theme.brightness == Brightness.dark
        ? BrandColors.gold
        : const Color(0xFF8F6B14);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: gold)),
      ],
    );
  }
}
