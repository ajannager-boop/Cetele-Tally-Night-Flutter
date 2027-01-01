import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/providers.dart';
import '../../core/db/session_repository.dart';
import '../../core/model/game_definitions.dart';
import '../../core/model/game_type.dart';
import '../../core/theme/brand_background.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/game_name.dart';
import '../../l10n/generated/app_localizations.dart';
import '../game/generic_game_screen.dart';
import '../game/panels/kut_panel.dart';
import '../kut/kut_setup_screen.dart';
import '../result/result_content.dart';
import '../result/share_card.dart';

class ResultScreen extends ConsumerStatefulWidget {
  const ResultScreen(
      {super.key, required this.sessionId, this.earlyFinish = false});
  final int sessionId;
  final bool earlyFinish;

  @override
  ConsumerState<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends ConsumerState<ResultScreen> {
  final DoubleTapGuard _guard = DoubleTapGuard();

  bool _isFinished(SessionSnapshot snap, GameType type) {
    if (type == GameType.kut) {
      return kutAllTasksPlayed(
          snap.config, snap.scoredRounds.map((r) => r.meta));
    }
    final ids = snap.playersSeatOrder.map((p) => p.id).toList();
    final totals = snap.totalsByPlayerId;
    final expected = GameDefinitions.expectedRounds(type, snap.config);
    final reachedHands = expected > 0 && snap.scoredRoundCount >= expected;
    final targetReached = GameDefinitions.targetReached(
        type, snap.config, totals,
        seatPlayerIds: ids);
    final tiedAtTarget =
        GameDefinitions.isTiedAtTarget(type, snap.config, ids, totals);
    if (snap.config.containsKey(GameDefinitions.keyKingMadeWinner)) {
      return true;
    }
    if (type == GameType.okeyClassic && snap.config['endMode'] == 'race') {
      final offset = GameDefinitions.startOffset(type, snap.config);
      if (GameDefinitions.isTeams(type, snap.config) &&
          snap.config['teamScoring'] == 'team' &&
          ids.length == 4) {
        return GameDefinitions.teamTotals(ids, totals)
            .values
            .any((v) => v + offset <= 0);
      }
      return ids.any((id) => (totals[id] ?? 0) + offset <= 0);
    }
    return reachedHands || (targetReached && !tiedAtTarget);
  }

  Future<void> _shareResult(
      SessionSnapshot snap, GameType type, AppLocalizations l10n) async {
    if (_guard.isBusy) return;
    await _guard.run(() async {
      final content = ResultContent(
        type: type,
        config: snap.config,
        players: snap.playersSeatOrder,
        totals: snap.totalsByPlayerId,
        earlyFinish: widget.earlyFinish,
      );
      if (!mounted) return;
      await showScoreShareDialog(
        context,
        type: type,
        config: snap.config,
        players: snap.playersSeatOrder,
        totals: snap.totalsByPlayerId,
        fallbackText: content.shareText(l10n),
        dateText: MaterialLocalizations.of(context).formatMediumDate(
            DateTime.fromMillisecondsSinceEpoch(
                snap.session.finishedAt ?? snap.session.createdAt)),
      );
    });
  }

  Future<void> _rematch(SessionSnapshot snap, GameType type) async {
    if (_guard.isBusy) return;
    if (type == GameType.kut) {
      // Android: rövanş ön-dolu kurulum akışına gider, ilk konuşan
      // koltuk başına döner.
      await Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
            builder: (_) => KutSetupScreen(
                  initialSeatOrder:
                      snap.playersSeatOrder.map((p) => p.id).toList(),
                  initialConfig: snap.config,
                  initialStep: 1,
                )),
        (route) => route.isFirst,
      );
      return;
    }
    await _guard.run(() async {
      final created =
          await ref.read(sessionRepositoryProvider).rematch(widget.sessionId);
      if (!mounted || created == null) return;
      await Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
            builder: (_) => GenericGameScreen(sessionId: created.$1)),
        (route) => route.isFirst,
      );
    });
  }

  Future<void> _undoLastHand(SessionSnapshot snap, GameType type) async {
    if (_guard.isBusy) return;
    await _guard.run(() async {
      final scored = snap.scoredRounds;
      if (scored.isEmpty) return;
      final latest =
          scored.reduce((a, b) => a.roundIndex > b.roundIndex ? a : b);
      final restoreMeta = Map<String, String>.from(latest.meta);
      if (type == GameType.kut && latest.scoresByPlayerId.isNotEmpty) {
        // Küt paneli skorları meta'daki 'scores' alanından geri yükler.
        restoreMeta['scores'] = latest.scoresByPlayerId.entries
            .map((e) => '${e.key}:${e.value}')
            .join(',');
      }
      final repo = ref.read(sessionRepositoryProvider);
      final undone = type == GameType.kut
          ? await repo.undoLatestKutRound(widget.sessionId,
              expectedRoundIndex: latest.roundIndex)
          : await repo.undoLatestScoredRound(widget.sessionId,
              expectedRoundIndex: latest.roundIndex);
      if (undone == null) return;
      // Repo undo, FINISHED oturumu yeniden açar (reopen) ve King Made
      // kazanan meta'sını temizler.
      ref.invalidate(sessionSnapshotProvider(widget.sessionId));
      if (!mounted) return;
      await Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
            builder: (_) => GenericGameScreen(
                  sessionId: widget.sessionId,
                  restoreMeta: restoreMeta,
                  restoreScores: Map<int, int>.from(latest.scoresByPlayerId),
                  restoreForScoredCount: snap.scoredRoundCount - 1,
                )),
        (route) => route.isFirst,
      );
    });
  }

  Widget _notFoundBody(AppLocalizations l10n) => Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(l10n.gameNotFound),
        const SizedBox(height: 16),
        TextButton(
            onPressed: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
            child: Text(l10n.goHome))
      ]));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final snapshotAsync = ref.watch(sessionSnapshotProvider(widget.sessionId));
    final snap = snapshotAsync.value;
    final type =
        snap == null ? null : GameType.fromStorageKey(snap.session.gameType);
    // Erken bitiş de Android KutFinishScreen düzeninde (Geri Al yok).
    final isKutFinal =
        snap != null && type == GameType.kut && _isFinished(snap, type!);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        // Küt finalinde appbar yok; jenerikte oyun adı (özelde kendi adı).
        appBar: isKutFinal
            ? null
            : BrandAppBar(
                title: snap != null && type != null
                    ? gameTitleOf(l10n, type, snap.config)
                    : l10n.resultTitle,
                backTooltip: l10n.commonBack,
                onBack: () =>
                    Navigator.of(context).popUntil((route) => route.isFirst),
              ),
        body: BrandBackground(
          child: SafeArea(
            minimum: EdgeInsets.only(top: isKutFinal ? 0 : 64),
            child: snapshotAsync.when(
              loading: () => const BrandLoading(),
              error: (e, s) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(l10n.loadingError),
                    const SizedBox(height: 16),
                    TextButton(
                        onPressed: () => ref.invalidate(
                            sessionSnapshotProvider(widget.sessionId)),
                        child: Text(l10n.feedbackRetry))
                  ],
                ),
              ),
              data: (snap) => snap == null
                  ? _notFoundBody(l10n)
                  : isKutFinal
                      ? _kutFinalBody(snap, l10n)
                      : _resultBody(snap, l10n),
            ),
          ),
        ),
      ),
    );
  }

  /// Android KutFinishScreen: yıldız, Kazanan/Beraberlik, kazanan adı,
  /// Final Sıralaması, sıra no + 40 avatar kartları; Paylaş/Rövanş dolu
  /// alt alta, Ana Sayfa çerçeveli, Geri Al yok.
  Widget _kutFinalBody(SessionSnapshot snap, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final ids = snap.playersSeatOrder.map((p) => p.id).toList();
    final winners = GameDefinitions.winners(
        GameType.kut, snap.config, ids, snap.totalsByPlayerId);
    final sorted = [...snap.playersSeatOrder]..sort((a, b) =>
        (snap.totalsByPlayerId[a.id] ?? 0)
            .compareTo(snap.totalsByPlayerId[b.id] ?? 0));
    final winnerNames = snap.playersSeatOrder
        .where((p) => winners.contains(p.id))
        .map((p) => p.fullName)
        .join(', ');
    final isTie = winners.length > 1;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 24),
                child: Column(children: [
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Icon(Icons.star_rounded,
                        color: theme.colorScheme.primary),
                  ),
                  const SizedBox(height: 8),
                  Text(isTie ? l10n.kutTieTitle : l10n.kutWinnerTitle,
                      style: theme.textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  if (winnerNames.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(winnerNames,
                        style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.primary)),
                  ],
                ]),
              ),
              const SizedBox(height: 12),
              Text(l10n.kutFinalRanking,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              for (final (index, player) in sorted.indexed) ...[
                const SizedBox(height: 12),
                BrandCard(
                  padding: const EdgeInsets.all(12),
                  child: Row(children: [
                    Text('${index + 1}',
                        style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurfaceVariant)),
                    const SizedBox(width: 12),
                    PlayerAvatar(
                        label: player.initials,
                        colorIndex: player.colorIndex,
                        radius: 20),
                    const SizedBox(width: 12),
                    Expanded(
                        child: Text(player.fullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyLarge
                                ?.copyWith(fontWeight: FontWeight.w500))),
                    Text('${snap.totalsByPlayerId[player.id] ?? 0}',
                        style: theme.textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold)),
                  ]),
                ),
              ],
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => _shareResult(snap, GameType.kut, l10n),
                icon: const Icon(Icons.share_rounded),
                label: Text(l10n.shareScoreTitle),
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () => _rematch(snap, GameType.kut),
                child: Text(l10n.kutRematch),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () =>
                    Navigator.of(context).popUntil((route) => route.isFirst),
                child: Text(l10n.kutHome),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _resultBody(SessionSnapshot snap, AppLocalizations l10n) {
    final type = GameType.fromStorageKey(snap.session.gameType);
    if (type == null) return _notFoundBody(l10n);
    final isFinished = _isFinished(snap, type);
    final effectiveEarlyFinish = widget.earlyFinish || !isFinished;

    final memberToPlayer = {
      for (final e in snap.sessionPlayerIdByPlayerId.entries) e.value: e.key,
    };
    final content = ResultContent(
      type: type,
      config: snap.config,
      players: snap.playersSeatOrder,
      totals: snap.totalsByPlayerId,
      earlyFinish: effectiveEarlyFinish,
      handScores: [
        for (final round in snap.scoredRounds)
          (
            roundIndex: round.roundIndex,
            scores: {
              for (final player in snap.playersSeatOrder)
                player.id: (round.scoresByPlayerId[player.id] ?? 0) +
                    round.penalties
                        .where((pen) =>
                            memberToPlayer[pen.sessionPlayerId] == player.id)
                        .fold(0, (sum, pen) => sum + pen.points),
            },
          ),
      ],
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                content,
                // Android sonuç butonları: paylaş tam genişlik, altında
                // ana sayfa + rövanş eşit genişlikte (390dp taşması yok).
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _shareResult(snap, type, l10n),
                    icon: const Icon(Icons.share_rounded),
                    label: Text(l10n.shareScoreTitle),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                          onPressed: () => Navigator.of(context)
                              .popUntil((route) => route.isFirst),
                          child: Text(l10n.genericHomeButton)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                          onPressed: () => _rematch(snap, type),
                          child: Text(type == GameType.kut
                              ? l10n.kutRematch
                              : l10n.genericRematch)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                      onPressed: snap.scoredRoundCount > 0
                          ? () => _undoLastHand(snap, type)
                          : null,
                      child: Text(l10n.genericUndoSavedHand)),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
