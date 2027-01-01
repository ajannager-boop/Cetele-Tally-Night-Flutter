import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/db/providers.dart';
import '../../core/db/session_repository.dart';
import '../../core/model/game_definitions.dart';
import '../../core/model/game_type.dart';
import '../../core/model/player.dart';
import '../../core/settings/player_repository.dart';
import '../../core/theme/brand_background.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/game_name.dart';
import '../../l10n/generated/app_localizations.dart';
import '../account/account_service.dart';
import '../account/profile_service.dart';
import '../result/result_content.dart';
import '../result/share_card.dart';
import 'history_delete.dart';
import 'history_providers.dart';

class HistoryDetailScreen extends ConsumerStatefulWidget {
  const HistoryDetailScreen({super.key, required this.sessionId});

  final int sessionId;

  @override
  ConsumerState<HistoryDetailScreen> createState() =>
      _HistoryDetailScreenState();
}

class _HistoryDetailScreenState extends ConsumerState<HistoryDetailScreen> {
  @override
  void initState() {
    super.initState();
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
    if (saved == true && mounted) {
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
        title: l10n.historyDetailTitle,
        backTooltip: l10n.commonBack,
        actions: [
          IconButton(
            key: const ValueKey('history-detail-delete'),
            tooltip: l10n.commonDelete,
            icon: Icon(Icons.delete_rounded,
                color: Theme.of(context).colorScheme.error),
            onPressed: () async {
              final deleted = await confirmDeleteHistoryGames(
                  context, ref, [widget.sessionId]);
              if (deleted > 0 && context.mounted) {
                Navigator.of(context).pop();
              }
            },
          ),
        ],
      ),
      body: BrandBackground(
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.only(top: 64),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
              child: snapshotAsync.when(
                loading: () => const BrandLoading(),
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
                    ? Center(
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                        Text(l10n.gameNotFound),
                        const SizedBox(height: 16),
                        TextButton(
                            onPressed: () => Navigator.of(context)
                                .popUntil((route) => route.isFirst),
                            child: Text(l10n.goHome)),
                      ]))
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
    // Görüntüleme anında canlı kullanıcı adı: adı eski kullanıcı
    // adından türemiş bağlı oyuncu güncel adıyla görünür (final
    // tablo, eller, grafik ve paylaşım metni dahil).
    final players = [
      for (final player in snap.playersSeatOrder)
        () {
          final live = liveUsernameOf(ref, player.linkedUid);
          if (live == null) return player;
          final resolved = resolveDisplayName(
            snapshotName: player.fullName,
            snapshotUsername: player.linkedUsername,
            liveUsername: live,
          );
          return resolved == player.fullName
              ? player.copyWith(linkedUsername: live)
              : player.copyWith(
                  firstName: resolved, lastName: '', linkedUsername: live);
        }(),
    ];
    final totals = GameDefinitions.displayedTotals(
        type, snap.config, snap.totalsByPlayerId);
    final finishedAt = snap.session.finishedAt ?? snap.session.createdAt;
    final moment = DateTime.fromMillisecondsSinceEpoch(finishedAt);
    final material = MaterialLocalizations.of(context);
    final date =
        '${material.formatMediumDate(moment)} ${material.formatTimeOfDay(TimeOfDay.fromDateTime(moment))}';
    String auditDate(int millis) {
      final m = DateTime.fromMillisecondsSinceEpoch(millis);
      return '${material.formatMediumDate(m)} ${material.formatTimeOfDay(TimeOfDay.fromDateTime(m))}';
    }

    final scored = snap.scoredRounds;
    // Android tüm turları listeler (ceza turları dahil).
    final shownRounds = snap.rounds;
    final audits = auditAsync.value ?? const <AuditLog>[];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BrandCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(gameTitleOf(l10n, type, snap.config),
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(date,
                    style:
                        TextStyle(color: theme.colorScheme.onSurfaceVariant)),
                if (type == GameType.king) ...[
                  const SizedBox(height: 8),
                  Builder(builder: (context) {
                    final balanced = snap.totalsByPlayerId.values
                            .fold<int>(0, (sum, v) => sum + v) ==
                        0;
                    return Text(
                      balanced ? l10n.kingSumZeroOk : l10n.kingSumZeroWarn,
                      style: TextStyle(
                        color: balanced
                            ? theme.colorScheme.primary
                            : theme.colorScheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  }),
                ],
                for (final player in players) ...[
                  const SizedBox(height: 8),
                  Row(children: [
                    PlayerAvatar(
                      label: player.initials,
                      colorIndex: player.colorIndex,
                      radius: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(player.fullName,
                            maxLines: 1, overflow: TextOverflow.ellipsis)),
                    Text('${totals[player.id] ?? 0}',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                  ]),
                ],
              ],
            ),
          ),
          if (type != null && players.isNotEmpty) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () async {
                final content = ResultContent(
                  type: type,
                  config: snap.config,
                  players: players,
                  totals: snap.totalsByPlayerId,
                );
                await showScoreShareDialog(
                  context,
                  type: type,
                  config: snap.config,
                  players: players,
                  totals: snap.totalsByPlayerId,
                  fallbackText: content.shareText(l10n),
                  dateText: material.formatMediumDate(moment),
                );
              },
              icon: const Icon(Icons.share_rounded),
              label: Text(l10n.shareScoreTitle),
            ),
          ],
          if (scored.length >= 2) ...[
            const SizedBox(height: 12),
            BrandCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l10n.genericScoreChartTitle,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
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
          if (shownRounds.isEmpty) ...[
            const SizedBox(height: 12),
            Text(l10n.historyNoRounds),
          ],
          for (final round in shownRounds) ...[
            const SizedBox(height: 12),
            _roundCard(snap, round, players, type, l10n),
          ],
          if (audits.isNotEmpty) ...[
            const SizedBox(height: 12),
            BrandCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.historyAuditTitle,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  for (final audit in audits) ...[
                    const SizedBox(height: 6),
                    Text(
                      l10n.historyAuditFormat(
                        auditDate(audit.createdAt),
                        audit.roundIndex,
                        _playerName(players, audit.playerId),
                        audit.oldPoints,
                        audit.newPoints,
                      ),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _playerName(List<PlayerRecord> players, int playerId) {
    for (final player in players) {
      if (player.id == playerId) return player.fullName;
    }
    return '#$playerId';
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
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Expanded(
              child: Text(
                isKing && section != null
                    ? '${l10n.genericHandFormat(round.roundIndex)} · $section'
                    : l10n.genericHandFormat(round.roundIndex),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            if (round.scoresByPlayerId.isNotEmpty)
              TextButton.icon(
                onPressed: () => _editRound(snap, round),
                icon: const Icon(Icons.edit_rounded, size: 16),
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
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(children: [
                Expanded(
                    child: Text(player.fullName,
                        maxLines: 1, overflow: TextOverflow.ellipsis)),
                Text(
                  _roundScoreLine(round.scoresByPlayerId[player.id] ?? 0,
                      penaltyByPlayer[player.id] ?? 0, l10n),
                  style: const TextStyle(fontWeight: FontWeight.w500),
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
      if (raw.isEmpty) return null;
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
                    autofocus: player == widget.snapshot.playersSeatOrder.first,
                    textInputAction:
                        player == widget.snapshot.playersSeatOrder.last
                            ? TextInputAction.done
                            : TextInputAction.next,
                    onSubmitted: (_) {
                      if (player == widget.snapshot.playersSeatOrder.last) {
                        if (valid && !_busy) _save();
                      }
                    },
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
          child: Text(l10n.commonOk),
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

    final l10n = AppLocalizations.of(context)!;
    final summary = [
      l10n.chartSummary,
      for (final s in series)
        '${s.label}: ${s.values.isEmpty ? 0 : s.values.last}',
    ].join(', ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: summary,
          child: ExcludeSemantics(
            child: SizedBox(
              height: 180,
              child: CustomPaint(
                painter: _ChartPainter(series),
                size: const Size(double.infinity, 180),
              ),
            ),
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
                  Expanded(
                      child: Text(s.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall)),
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
  bool shouldRepaint(covariant _ChartPainter oldDelegate) {
    if (series.length != oldDelegate.series.length) return true;
    for (var i = 0; i < series.length; i++) {
      final a = series[i];
      final b = oldDelegate.series[i];
      if (a.label != b.label || a.color != b.color) return true;
      if (a.values.length != b.values.length) return true;
      for (var j = 0; j < a.values.length; j++) {
        if (a.values[j] != b.values[j]) return true;
      }
    }
    return false;
  }
}
