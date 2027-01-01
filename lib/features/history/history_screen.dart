import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/providers.dart';
import '../../core/model/game_type.dart';
import '../../core/model/player.dart';
import '../../core/settings/player_repository.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_background.dart';
import '../../core/widgets/app_navigator.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/game_name.dart';
import '../../l10n/generated/app_localizations.dart';
import '../account/account_service.dart';
import '../account/profile_service.dart';
import 'history_delete.dart';
import 'history_detail_screen.dart';
import 'history_providers.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  GameType? _filter;
  bool _selecting = false;
  final Set<int> _selected = {};
  bool _deleting = false;

  void _toggleSelected(int sessionId) {
    setState(() {
      if (!_selected.remove(sessionId)) _selected.add(sessionId);
    });
  }

  void _exitSelection() {
    setState(() {
      _selecting = false;
      _selected.clear();
    });
  }

  Future<void> _deleteSelected() async {
    if (_deleting || _selected.isEmpty) return;
    setState(() => _deleting = true);
    final deleted =
        await confirmDeleteHistoryGames(context, ref, _selected.toList());
    if (!mounted) return;
    setState(() => _deleting = false);
    if (deleted > 0) _exitSelection();
  }

  @override
  void initState() {
    super.initState();
    // Kendi oyuncusu hesabına bağlanır, bağlı adlar tazelenir;
    // kartlar ayrıca görüntüleme anında canlı adı çözer.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = ref.read(accountUserProvider).value?.uid;
      if (uid == null) return;
      refreshIdentityPlayers(
        repo: ref.read(playerRepositoryProvider),
        profiles: ref.read(profileServiceProvider),
        uid: uid,
      );
    });
  }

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
                                  onSelected: () => setState(() {
                                    _filter = null;
                                    _selected.clear();
                                  }),
                                ),
                                for (final type in present)
                                  BrandChip(
                                    label: gameNameOf(l10n, type),
                                    selected: _filter == type,
                                    onSelected: () => setState(() {
                                      _filter = type;
                                      _selected.clear();
                                    }),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            if (_selecting)
                              SelectionToolbar(
                                count: _selected.length,
                                allSelected: filtered.isNotEmpty &&
                                    _selected.length == filtered.length,
                                onSelectAll: () => setState(() => _selected
                                  ..clear()
                                  ..addAll(filtered.map((e) => e.session.id))),
                                onCancel: _exitSelection,
                                actionLabel: l10n.commonDelete,
                                actionKey:
                                    const ValueKey('history-delete-selected'),
                                selectAllKey:
                                    const ValueKey('history-select-all'),
                                busy: _deleting,
                                onAction: _deleteSelected,
                              )
                            else
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  key: const ValueKey('history-select-mode'),
                                  onPressed: filtered.isEmpty
                                      ? null
                                      : () => setState(() => _selecting = true),
                                  icon: const Icon(Icons.checklist_rounded,
                                      size: 18),
                                  label: Text(l10n.selectionSelect),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final entry = filtered[index];
                            return _HistoryCard(
                              entry: entry,
                              selecting: _selecting,
                              selected: _selected.contains(entry.session.id),
                              onToggle: () => _toggleSelected(entry.session.id),
                              onLongPress: () => setState(() {
                                _selecting = true;
                                _selected.add(entry.session.id);
                              }),
                            );
                          },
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

class _HistoryCard extends ConsumerWidget {
  const _HistoryCard({
    required this.entry,
    required this.selecting,
    required this.selected,
    required this.onToggle,
    required this.onLongPress,
  });

  final FinishedSessionEntry entry;
  final bool selecting;
  final bool selected;
  final VoidCallback onToggle;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final finishedAt = entry.session.finishedAt ?? entry.session.createdAt;
    final moment = DateTime.fromMillisecondsSinceEpoch(finishedAt);
    final material = MaterialLocalizations.of(context);
    final date =
        '${material.formatMediumDate(moment)} ${material.formatTimeOfDay(TimeOfDay.fromDateTime(moment))}';
    String displayName(PlayerRecord player) => resolveDisplayName(
          snapshotName: player.fullName,
          snapshotUsername: player.linkedUsername,
          liveUsername: liveUsernameOf(ref, player.linkedUid),
        );
    final names = entry.playersSeatOrder.map(displayName).join(', ');
    final winners = entry.playersSeatOrder
        .where((player) => entry.winnerIds.contains(player.id))
        .toList();
    final goldText = theme.brightness == Brightness.dark
        ? BrandColors.gold
        : theme.colorScheme.secondary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: BrandCard(
        key: ValueKey('history-${entry.session.id}'),
        borderColor: selected ? theme.colorScheme.primary : null,
        onTap: selecting
            ? onToggle
            : () => AppNavigator.pushUnique<void>(
                  context,
                  'history-${entry.session.id}',
                  (_) => HistoryDetailScreen(sessionId: entry.session.id),
                ),
        onLongPress: selecting ? null : onLongPress,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (selecting) ...[
              Checkbox(
                key: ValueKey('history-check-${entry.session.id}'),
                value: selected,
                onChanged: (_) => onToggle(),
              ),
              const SizedBox(width: 4),
            ],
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
                          gameTitleOf(l10n, entry.type, entry.config),
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(date,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                            style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant)),
                      ),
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
                          l10n.historyWinnersFormat(
                              winners.map(displayName).join(', ')),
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
            if (!selecting)
              IconButton(
                key: ValueKey('history-delete-${entry.session.id}'),
                tooltip: l10n.commonDelete,
                icon:
                    Icon(Icons.delete_rounded, color: theme.colorScheme.error),
                onPressed: () =>
                    confirmDeleteHistoryGames(context, ref, [entry.session.id]),
              ),
          ],
        ),
      ),
    );
  }
}
