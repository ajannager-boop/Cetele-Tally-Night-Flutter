import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/model/game_type.dart';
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
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            BrandChip(
                              label: l10n.historyFilterAll,
                              selected: _filter == null,
                              onSelected: () => setState(() => _filter = null),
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
                      ),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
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
        '${material.formatMediumDate(moment)} ${material.formatTimeOfDay(TimeOfDay.fromDateTime(moment), alwaysUse24HourFormat: true)}';
    final names = entry.snapshot.playersSeatOrder
        .map((player) => player.fullName)
        .join(' · ');
    final winners = entry.snapshot.playersSeatOrder
        .where((player) => entry.winnerIds.contains(player.id))
        .toList();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: BrandCard(
        onTap: () => AppNavigator.pushUnique<void>(
          context,
          'history-${entry.session.id}',
          (_) => HistoryDetailScreen(sessionId: entry.session.id),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              if (entry.type != null) ...[
                GradientBadge(
                  colors: gameAccent(entry.type!),
                  size: 40,
                  child: GameGlyph(type: entry.type!, size: 26),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(
                  gameNameOf(l10n, entry.type),
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Text(date, style: theme.textTheme.bodySmall),
            ]),
            const SizedBox(height: 6),
            Text(names, maxLines: 2, overflow: TextOverflow.ellipsis),
            if (winners.isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(children: [
                Icon(Icons.emoji_events_rounded,
                    size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.historyWinnersFormat(
                        winners.map((player) => player.fullName).join(', ')),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ]),
            ],
          ],
        ),
      ),
    );
  }
}
