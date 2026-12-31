import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/model/game_type.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_background.dart';
import '../../core/widgets/app_navigator.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/game_name.dart';
import '../../l10n/generated/app_localizations.dart';
import 'history_detail_screen.dart';
import 'history_providers.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  GameType? _filter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final async = ref.watch(finishedSessionsProvider);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar:
          BrandAppBar(title: l10n.historyTitle, backTooltip: l10n.commonBack),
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
                data: (entries) {
                  if (entries.isEmpty) {
                    return EmptyState(
                        icon: Icons.history_rounded,
                        message: l10n.historyEmptyTitle,
                        subtitle: l10n.historyEmptySub);
                  }
                  final present = <GameType>[];
                  for (final entry in entries) {
                    final type = entry.type;
                    if (type != null && !present.contains(type)) {
                      present.add(type);
                    }
                  }
                  final filtered = _filter == null
                      ? entries
                      : entries.where((e) => e.type == _filter).toList();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.historyFilterAll,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                BrandChip(
                                  label: l10n.historyFilterAll,
                                  selected: _filter == null,
                                  onSelected: () =>
                                      setState(() => _filter = null),
                                ),
                                for (final type in present)
                                  BrandChip(
                                    label: gameNameOf(l10n, type),
                                    selected: _filter == type,
                                    onSelected: () =>
                                        setState(() => _filter = type),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) =>
                              _HistoryCard(entry: filtered[index]),
                        ),
                      ),
                    ],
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

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.entry});

  final FinishedSessionEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final finishedAt = entry.session.finishedAt ?? entry.session.createdAt;
    final moment = DateTime.fromMillisecondsSinceEpoch(finishedAt);
    final material = MaterialLocalizations.of(context);
    final date =
        '${material.formatMediumDate(moment)} ${material.formatTimeOfDay(TimeOfDay.fromDateTime(moment))}';
    final names = entry.snapshot.playersSeatOrder
        .map((player) => player.fullName)
        .join(', ');
    final winners = entry.snapshot.playersSeatOrder
        .where((player) => entry.winnerIds.contains(player.id))
        .toList();
    final goldText = theme.brightness == Brightness.dark
        ? BrandColors.gold
        : theme.colorScheme.secondary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: BrandCard(
        onTap: () => AppNavigator.pushUnique<void>(
          context,
          'history-${entry.session.id}',
          (_) => HistoryDetailScreen(sessionId: entry.session.id),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (entry.type != null) ...[
              GradientBadge(
                colors: gameAccent(entry.type!),
                size: 52,
                child: GameGlyph(type: entry.type!, size: 34),
              ),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          gameTitleOf(l10n, entry.type, entry.snapshot.config),
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Text(date,
                          style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(names,
                      style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant)),
                  if (winners.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Row(children: [
                      Icon(Icons.emoji_events_rounded,
                          size: 18, color: goldText),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n.historyWinnersFormat(winners
                              .map((player) => player.fullName)
                              .join(', ')),
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: goldText,
                          ),
                        ),
                      ),
                    ]),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
