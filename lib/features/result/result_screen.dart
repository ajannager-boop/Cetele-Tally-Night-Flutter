import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/providers.dart';
import '../../core/db/session_repository.dart';
import '../../core/model/game_definitions.dart';
import '../../core/model/game_type.dart';
import '../../core/theme/brand_background.dart';
import '../../core/widgets/common_widgets.dart';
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
    final targetReached =
        GameDefinitions.targetReached(type, snap.config, totals);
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

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: BrandAppBar(
          title: l10n.resultTitle,
          backTooltip: l10n.commonBack,
          onBack: () =>
              Navigator.of(context).popUntil((route) => route.isFirst),
        ),
        body: BrandBackground(
          child: SafeArea(
            top: false,
            child: snapshotAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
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
              data: (snap) =>
                  snap == null ? _notFoundBody(l10n) : _resultBody(snap, l10n),
            ),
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

    final content = ResultContent(
      type: type,
      config: snap.config,
      players: snap.playersSeatOrder,
      totals: snap.totalsByPlayerId,
      earlyFinish: effectiveEarlyFinish,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (snap.scoredRoundCount > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                  type == GameType.kut
                      ? l10n.kutRoundOfTotal(snap.scoredRoundCount,
                          kutAllTaskKeys(snap.config).length)
                      : l10n.genericHandFormat(snap.scoredRoundCount),
                  style: Theme.of(context).textTheme.headlineSmall),
            ),
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            content,
            const SizedBox(height: 24),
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
            if (snap.scoredRoundCount > 0) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                    onPressed: () => _undoLastHand(snap, type),
                    child: Text(l10n.commonUndo)),
              ),
            ],
          ]),
        ],
      ),
    );
  }
}
