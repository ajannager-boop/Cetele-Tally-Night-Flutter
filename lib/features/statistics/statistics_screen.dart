import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_background.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/game_name.dart';
import '../../l10n/generated/app_localizations.dart';
import '../history/history_providers.dart';
import 'statistics_calculator.dart';

final statisticsProvider =
    FutureProvider.autoDispose<StatisticsSummary>((ref) async {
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
          minimum: const EdgeInsets.only(top: 64),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
              child: async.when(
                loading: () => const BrandLoading(),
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
                        icon: Icons.bar_chart_rounded,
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
        const SizedBox(height: 12),
        Text(l10n.statsPlayersTitle,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        for (final stat in summary.players) ...[
          const SizedBox(height: 12),
          BrandCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  PlayerAvatar(
                    label: stat.player.initials,
                    colorIndex: stat.player.colorIndex,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(stat.player.fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600)),
                  ),
                ]),
                const SizedBox(height: 4),
                Text(l10n.statsPlayedFormat(stat.played)),
                const SizedBox(height: 4),
                Text(l10n.statsWinsFormat(stat.wins)),
                for (final line in stat.byGame) ...[
                  const SizedBox(height: 4),
                  Text(
                    l10n.statsByGameFormat(
                        gameNameOf(l10n, line.type),
                        (Localizations.localeOf(context).languageCode == 'tr'
                            ? line.average
                                .toStringAsFixed(1)
                                .replaceAll('.', ',')
                            : line.average.toStringAsFixed(1)),
                        line.best,
                        line.worst,
                        line.games),
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ],
            ),
          ),
        ],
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
        : const Color(0xFF75560E);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(label,
              style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(value,
              textAlign: TextAlign.end,
              style: TextStyle(fontWeight: FontWeight.bold, color: gold)),
        ),
      ],
    );
  }
}
