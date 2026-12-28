import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/db/providers.dart';
import '../../core/db/session_repository.dart';
import '../../core/model/game_definitions.dart';
import '../../core/model/game_type.dart';
import '../../core/model/player.dart';
import '../../core/theme/brand_background.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/game_name.dart';
import '../../l10n/generated/app_localizations.dart';
import 'history_providers.dart';

class HistoryDetailScreen extends ConsumerStatefulWidget {
  const HistoryDetailScreen({super.key, required this.sessionId});

  final int sessionId;

  @override
  ConsumerState<HistoryDetailScreen> createState() =>
      _HistoryDetailScreenState();
}

class _HistoryDetailScreenState extends ConsumerState<HistoryDetailScreen> {
  int? _playerIdForMember(SessionSnapshot snap, int memberId) {
    for (final entry in snap.sessionPlayerIdByPlayerId.entries) {
      if (entry.value == memberId) return entry.key;
    }
    return null;
  }

  Future<void> _editRound(
      SessionSnapshot snap, SessionRoundSnapshot round) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _RoundEditDialog(
        sessionId: widget.sessionId,
        snapshot: snap,
        round: round,
      ),
    );
    if (saved == true) {
      ref.invalidate(sessionSnapshotProvider(widget.sessionId));
      ref.invalidate(historyAuditLogsProvider(widget.sessionId));
      ref.invalidate(finishedSessionsProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final snapshotAsync = ref.watch(sessionSnapshotProvider(widget.sessionId));
    final auditAsync = ref.watch(historyAuditLogsProvider(widget.sessionId));

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: BrandAppBar(
          title: l10n.historyDetailTitle, backTooltip: l10n.commonBack),
      body: BrandBackground(
        child: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
              child: snapshotAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l10n.loadingError),
                      TextButton(
                        onPressed: () => ref.invalidate(
                            sessionSnapshotProvider(widget.sessionId)),
                        child: Text(l10n.feedbackRetry),
                      ),
                    ],
                  ),
                ),
                data: (snap) => snap == null
                    ? EmptyState(
                        icon: Icons.history_rounded, message: l10n.gameNotFound)
                    : _body(snap, auditAsync, l10n),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(SessionSnapshot snap, AsyncValue<List<AuditLog>> auditAsync,
      AppLocalizations l10n) {
    final theme = Theme.of(context);
    final type = GameType.fromStorageKey(snap.session.gameType);
    final players = snap.playersSeatOrder;
    final totals = GameDefinitions.displayedTotals(
        type, snap.config, snap.totalsByPlayerId);
    final ids = [for (final player in players) player.id];
    final winners = type == null
        ? const <int>{}
        : GameDefinitions.winners(type, snap.config, ids, totals);
    final ranking = type == null
        ? ids
        : GameDefinitions.ranking(type, snap.config, ids, totals);
    final offset = GameDefinitions.startOffset(type, snap.config);
    final finishedAt = snap.session.finishedAt ?? snap.session.createdAt;
    final date = MaterialLocalizations.of(context)
        .formatMediumDate(DateTime.fromMillisecondsSinceEpoch(finishedAt));
    final scored = snap.scoredRounds;
    final shownRounds = snap.rounds
        .where(
            (r) => r.scoresByPlayerId.isNotEmpty || r.meta['kingMade'] == '1')
        .toList();
    final audits = auditAsync.value ?? const <AuditLog>[];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Expanded(
              child: Text(gameNameOf(l10n, type),
                  style: theme.textTheme.headlineMedium),
            ),
            Text(date, style: theme.textTheme.bodySmall),
          ]),
          const SizedBox(height: 4),
          Text(
            players.map((p) => p.fullName).join(' · '),
            style: theme.textTheme.bodySmall,
          ),
          if (offset != 0) ...[
            const SizedBox(height: 6),
            Text(l10n.historyOffset(offset), style: theme.textTheme.bodySmall),
          ],
          const SizedBox(height: 16),
          BrandCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.totals, style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                for (final id in ranking)
                  if (players.any((p) => p.id == id))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(children: [
                        PlayerAvatar(
                          label: players.firstWhere((p) => p.id == id).initials,
                          colorIndex:
                              players.firstWhere((p) => p.id == id).colorIndex,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            players.firstWhere((p) => p.id == id).fullName,
                            style: TextStyle(
                              fontWeight: winners.contains(id)
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                        if (winners.contains(id))
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Icon(Icons.emoji_events_rounded,
                                color: theme.colorScheme.primary),
                          ),
                        Text('${totals[id] ?? 0}',
                            style: theme.textTheme.titleMedium),
                      ]),
                    ),
                if (type == GameType.king) ...[
                  const Divider(),
                  Row(children: [
                    Icon(
                      snap.totalsByPlayerId.values
                                  .fold<int>(0, (sum, v) => sum + v) ==
                              0
                          ? Icons.check_circle_rounded
                          : Icons.warning_amber_rounded,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.historyKingBalance(snap.totalsByPlayerId.values
                            .fold<int>(0, (sum, v) => sum + v)),
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ]),
                ],
              ],
            ),
          ),
          if (scored.length >= 2) ...[
            const SizedBox(height: 16),
            BrandCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.historyCumulative,
                      style: theme.textTheme.titleLarge),
                  const SizedBox(height: 12),
                  _CumulativeChart(
                    snapshot: snap,
                    players: players,
                    playerIdForMember: (memberId) =>
                        _playerIdForMember(snap, memberId),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          Text(l10n.historyRounds, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          for (final round in shownRounds)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _roundCard(snap, round, players, type, l10n),
            ),
          const SizedBox(height: 12),
          Text(l10n.historyAuditTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          BrandCard(
            child: audits.isEmpty
                ? Text(l10n.historyNoEdits, style: theme.textTheme.bodyMedium)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final audit in audits)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            l10n.historyAuditEntry(
                              _playerName(players, audit.playerId),
                              audit.newPoints,
                              audit.oldPoints,
                              audit.roundIndex,
                            ),
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  String _playerName(List<PlayerRecord> players, int playerId) {
    for (final player in players) {
      if (player.id == playerId) return player.fullName;
    }
    return '?';
  }

  Widget _roundCard(SessionSnapshot snap, SessionRoundSnapshot round,
      List<PlayerRecord> players, GameType? type, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final kingMade = round.meta['kingMade'] == '1';
    final penaltyByPlayer = <int, int>{};
    for (final penalty in round.penalties) {
      final playerId = _playerIdForMember(snap, penalty.sessionPlayerId);
      if (playerId == null) continue;
      penaltyByPlayer[playerId] =
          (penaltyByPlayer[playerId] ?? 0) + penalty.points;
    }
    final isKing = type == GameType.king;
    final section = _kingSectionName(l10n, round.meta['section']);
    return BrandCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Expanded(
              child: Text(
                isKing && section != null
                    ? '${l10n.genericHandFormat(round.roundIndex)} · $section'
                    : l10n.genericHandFormat(round.roundIndex),
                style: theme.textTheme.titleMedium,
              ),
            ),
            TextButton.icon(
              onPressed: () => _editRound(snap, round),
              icon: const Icon(Icons.edit_rounded, size: 18),
              label: Text(l10n.historyEditTitle),
            ),
          ]),
          if (kingMade)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child:
                  Text(l10n.kingMadeResult, style: theme.textTheme.bodySmall),
            ),
          for (final player in players)
            if ((round.scoresByPlayerId[player.id] ?? 0) != 0 ||
                (penaltyByPlayer[player.id] ?? 0) != 0 ||
                round.scoresByPlayerId.containsKey(player.id))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(children: [
                  Expanded(child: Text(player.fullName)),
                  Text(
                    _roundScoreLine(round.scoresByPlayerId[player.id] ?? 0,
                        penaltyByPlayer[player.id] ?? 0, l10n),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ]),
              ),
        ],
      ),
    );
  }

  String? _kingSectionName(AppLocalizations l10n, String? key) => switch (key) {
        'el' => l10n.sectionEl,
        'kupa' => l10n.sectionKupa,
        'erkek' => l10n.sectionErkek,
        'kiz' => l10n.sectionKiz,
        'koz' => l10n.sectionKoz,
        'rifki' => l10n.sectionRifki,
        'son_iki' => l10n.sectionSonIki,
        _ => null,
      };

  String _roundScoreLine(int score, int penalty, AppLocalizations l10n) {
    final total = score + penalty;
    if (penalty == 0) return '$score';
    final penaltyText = penalty > 0 ? '+$penalty' : '$penalty';
    return l10n.historyRoundLine(penaltyText, score, total);
  }
}

class _RoundEditDialog extends ConsumerStatefulWidget {
  const _RoundEditDialog({
    required this.sessionId,
    required this.snapshot,
    required this.round,
  });

  final int sessionId;
  final SessionSnapshot snapshot;
  final SessionRoundSnapshot round;

  @override
  ConsumerState<_RoundEditDialog> createState() => _RoundEditDialogState();
}

class _RoundEditDialogState extends ConsumerState<_RoundEditDialog> {
  final _guard = DoubleTapGuard();
  final Map<int, TextEditingController> _controllers = {};
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    for (final player in widget.snapshot.playersSeatOrder) {
      _controllers[player.id] = TextEditingController(
          text: (widget.round.scoresByPlayerId[player.id] ?? 0).toString());
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Map<int, int>? _parseScores() {
    final result = <int, int>{};
    for (final player in widget.snapshot.playersSeatOrder) {
      final raw = _controllers[player.id]!.text.trim();
      if (raw.isEmpty) {
        result[player.id] = 0;
        continue;
      }
      final parsed = int.tryParse(raw);
      if (parsed == null || parsed.abs() > 1000000) return null;
      result[player.id] = parsed;
    }
    return result;
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final scores = _parseScores();
    if (scores == null) {
      setState(() => _error = l10n.saveInvalid);
      return;
    }
    await _guard.run(() async {
      setState(() {
        _busy = true;
        _error = null;
      });
      try {
        await ref.read(sessionRepositoryProvider).updateRoundScores(
              sessionId: widget.sessionId,
              roundId: widget.round.id,
              roundIndex: widget.round.roundIndex,
              sessionPlayerIdByPlayerId:
                  widget.snapshot.sessionPlayerIdByPlayerId,
              newScoresByPlayerId: scores,
            );
        if (!mounted) return;
        Navigator.of(context).pop(true);
      } finally {
        if (mounted) setState(() => _busy = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final valid = _parseScores() != null;
    return AlertDialog(
      title: Text(l10n.historyEditTitle),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final player in widget.snapshot.playersSeatOrder)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: TextField(
                    controller: _controllers[player.id],
                    keyboardType:
                        const TextInputType.numberWithOptions(signed: true),
                    decoration: InputDecoration(labelText: player.fullName),
                    onChanged: (_) => setState(() => _error = null),
                  ),
                ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _error!,
                    style:
                        TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: valid && !_busy ? _save : null,
          child: Text(l10n.commonSave),
        ),
      ],
    );
  }
}

/// Android ScoreChartCard paleti (sıra bazlı, avatar rengi değil).
const historyChartColors = <Color>[
  Color(0xFF0C6B4F),
  Color(0xFFB5502E),
  Color(0xFF3366CC),
  Color(0xFF8F6B14),
];

class _CumulativeChart extends StatelessWidget {
  const _CumulativeChart({
    required this.snapshot,
    required this.players,
    required this.playerIdForMember,
  });

  final SessionSnapshot snapshot;
  final List<PlayerRecord> players;
  final int? Function(int memberId) playerIdForMember;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rounds = snapshot.scoredRounds;

    List<int> seriesFor(int playerId) {
      var running = 0;
      // Android: seri 0'dan başlar, her el bir nokta ekler.
      final points = <int>[0];
      for (final round in rounds) {
        running += round.scoresByPlayerId[playerId] ?? 0;
        for (final penalty in round.penalties) {
          if (playerIdForMember(penalty.sessionPlayerId) == playerId) {
            running += penalty.points;
          }
        }
        points.add(running);
      }
      return points;
    }

    final series = [
      for (final player in players)
        _ChartSeries(
          label: player.fullName,
          color: historyChartColors[
              players.indexOf(player) % historyChartColors.length],
          values: seriesFor(player.id),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 180,
          child: CustomPaint(
            painter: _ChartPainter(series),
            size: const Size(double.infinity, 180),
          ),
        ),
        const SizedBox(height: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final s in series)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: s.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(s.label, style: theme.textTheme.bodySmall),
                ]),
              ),
          ],
        ),
      ],
    );
  }
}

class _ChartSeries {
  const _ChartSeries(
      {required this.label, required this.color, required this.values});

  final String label;
  final Color color;
  final List<int> values;
}

class _ChartPainter extends CustomPainter {
  _ChartPainter(this.series);

  final List<_ChartSeries> series;

  @override
  void paint(Canvas canvas, Size size) {
    if (series.isEmpty) return;
    final all = [for (final s in series) ...s.values];
    if (all.isEmpty) return;
    final minValue = all.reduce(math.min).toDouble();
    final maxValue = all.reduce(math.max).toDouble();
    final range = (maxValue - minValue) > 0 ? maxValue - minValue : 1.0;
    // Android: stepX = genişlik / el sayısı (nokta sayısı - 1),
    // y 8px iç boşlukla, çizgi 3px, nokta yarıçapı 4px, ızgara yok.
    final rounds = series.first.values.length - 1;
    final stepX = rounds > 0 ? size.width / rounds : size.width;
    Offset point(int index, int value) => Offset(
          index * stepX,
          size.height - ((value - minValue) / range) * (size.height - 16) - 8,
        );
    for (final s in series) {
      final path = Path();
      for (var i = 0; i < s.values.length; i++) {
        final pt = point(i, s.values[i]);
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = s.color
          ..strokeWidth = 3
          ..style = PaintingStyle.stroke,
      );
      final dotPaint = Paint()..color = s.color;
      for (var i = 0; i < s.values.length; i++) {
        canvas.drawCircle(point(i, s.values[i]), 4, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ChartPainter oldDelegate) => true;
}
