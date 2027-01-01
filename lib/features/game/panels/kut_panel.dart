import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/theme/brand_background.dart';
import 'package:cetele/core/widgets/common_widgets.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:cetele/features/kut/kut_engine.dart';
import 'package:cetele/features/kut/kut_task_names.dart';

/// Serinin görevleri + otomatik son el (final_round): config'de özel
/// görev listesi varsa o, yoksa seçili serinin görevleri.
List<String> kutAllTaskKeys(Map<String, String> config) {
  final tasksRaw = config['tasks'];
  if (tasksRaw != null && tasksRaw.isNotEmpty) {
    final tasks = tasksRaw
        .split(',')
        .where((k) => k.isNotEmpty && k != KutEngine.finalKey)
        .toSet()
        .toList();
    return [...tasks, KutEngine.finalKey];
  }
  final seriesId = int.tryParse(config['series'] ?? '');
  final series = KutEngine.seriesById(
      (seriesId == null || seriesId < 1 || seriesId > 6) ? 1 : seriesId);
  return [...series.taskKeys, KutEngine.finalKey];
}

/// Tüm görevler + final eli oynandı mı (Android bitiş kuralı: final
/// elden sonra oyun biter).
bool kutAllTasksPlayed(
    Map<String, String> config, Iterable<Map<String, String>> playedMetas) {
  final played = <String>{
    for (final meta in playedMetas)
      if ((meta['task'] ?? '').isNotEmpty) meta['task']!,
  };
  final all = kutAllTaskKeys(config);
  return all.isNotEmpty && all.every(played.contains);
}

/// Tur sonucu görünümünden seçilen eylem (Android KutResultScreen:
/// sonraki el / şimdi bitir / skorları düzenle).
enum KutRoundResultAction { nextRound, editScores, finishNow }

/// El kaydedilince tam ekran tur sonucu (Android KutResultScreen):
/// görev, oyuncu tur puanları (kalan + ceza + konuşan bonusu
/// kırılımıyla), toplamlar ve sıralama (en düşük toplam önde).
Future<KutRoundResultAction?> showKutRoundResult(
  BuildContext context, {
  required List<PlayerRecord> players,
  required String taskKey,
  required int roundIndex,
  required int totalRounds,
  required Map<int, int> roundScores,
  required Map<int, int> penaltyByPlayerId,
  required Map<int, int> speakerBonusByPlayerId,
  required Map<int, int> totalsByPlayerId,
  Future<void> Function(BuildContext context)? onShare,
}) {
  return Navigator.of(context).push<KutRoundResultAction>(
    MaterialPageRoute(
      builder: (_) => _KutRoundResultScreen(
        players: players,
        taskKey: taskKey,
        roundIndex: roundIndex,
        totalRounds: totalRounds,
        roundScores: roundScores,
        penaltyByPlayerId: penaltyByPlayerId,
        speakerBonusByPlayerId: speakerBonusByPlayerId,
        totalsByPlayerId: totalsByPlayerId,
        onShare: onShare,
      ),
    ),
  );
}

class _KutRoundResultScreen extends StatelessWidget {
  const _KutRoundResultScreen({
    required this.players,
    required this.taskKey,
    required this.roundIndex,
    required this.totalRounds,
    required this.roundScores,
    required this.penaltyByPlayerId,
    required this.speakerBonusByPlayerId,
    required this.totalsByPlayerId,
    this.onShare,
  });
  final Future<void> Function(BuildContext context)? onShare;
  final List<PlayerRecord> players;
  final String taskKey;
  final int roundIndex;
  final int totalRounds;
  final Map<int, int> roundScores;
  final Map<int, int> penaltyByPlayerId;
  final Map<int, int> speakerBonusByPlayerId;
  final Map<int, int> totalsByPlayerId;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final ranked = [...players]..sort((a, b) {
        final byTotal = (totalsByPlayerId[a.id] ?? 0)
            .compareTo(totalsByPlayerId[b.id] ?? 0);
        return byTotal != 0
            ? byTotal
            : players.indexOf(a).compareTo(players.indexOf(b));
      });
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.pop(context, KutRoundResultAction.nextRound);
        }
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: BrandAppBar(
          title: l.kutResultTitle,
          backTooltip: l.commonBack,
          onBack: () => Navigator.pop(context, KutRoundResultAction.nextRound),
        ),
        body: BrandBackground(
          child: SafeArea(
            minimum: const EdgeInsets.only(top: 64),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 840),
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(l.kutRoundFormat(roundIndex, totalRounds),
                        style: theme.textTheme.labelLarge),
                    Text(l.kutTaskLabel(kutTaskName(l, taskKey)),
                        style: theme.textTheme.titleMedium),
                    const SizedBox(height: 16),
                    Row(children: [
                      const Expanded(child: SizedBox.shrink()),
                      Text(l.kutRoundPoints,
                          style: theme.textTheme.labelMedium),
                      SizedBox(
                        width: 72,
                        child: Text(l.kutTotalPoints,
                            textAlign: TextAlign.end,
                            style: theme.textTheme.labelMedium),
                      ),
                    ]),
                    const Divider(),
                    for (var i = 0; i < ranked.length; i++)
                      Builder(builder: (context) {
                        final p = ranked[i];
                        final remaining = roundScores[p.id] ?? 0;
                        final penalty = penaltyByPlayerId[p.id] ?? 0;
                        final bonus = speakerBonusByPlayerId[p.id] ?? 0;
                        final breakdown = l.kutBreakdownFormat(
                                remaining, penalty) +
                            (bonus != 0
                                ? ' · ${l.kutBreakdownBonusFormat(bonus > 0 ? '+$bonus' : '$bonus')}'
                                : '');
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(children: [
                            Text('${i + 1}',
                                style: theme.textTheme.titleMedium),
                            const SizedBox(width: 8),
                            PlayerAvatar(
                                label: p.initials, colorIndex: p.colorIndex),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(p.fullName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodyLarge),
                                  Text(breakdown,
                                      style: theme.textTheme.bodySmall),
                                ],
                              ),
                            ),
                            Text('${remaining + penalty + bonus}',
                                style: theme.textTheme.titleMedium),
                            SizedBox(
                              width: 72,
                              child: Text('${totalsByPlayerId[p.id] ?? 0}',
                                  textAlign: TextAlign.end,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                      color: theme.colorScheme.primary)),
                            ),
                          ]),
                        );
                      }),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => Navigator.pop(
                          context, KutRoundResultAction.nextRound),
                      child: Text(l.kutNextRound),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: () => Navigator.pop(
                          context, KutRoundResultAction.finishNow),
                      child: Text(l.kutFinishNow),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: () => Navigator.pop(
                          context, KutRoundResultAction.editScores),
                      child: Text(l.kutEditScores),
                    ),
                    if (onShare != null) ...[
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: () => onShare!(context),
                        icon: const Icon(Icons.share_rounded),
                        label: Text(l.shareScoreTitle),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Küt / Amerikano giriş paneli: Android 3 ekranlı akışın panel içi
/// karşılığı — 1) görev seçimi (görev listesi, final kilidi, konuşan/
/// lider/tur hapları), 2) puan girişi (bonus etiketleri, ceza diyaloğu,
/// Kaydet her zaman aktif + hata), 3) tam ekran tur sonucu
/// ([showKutRoundResult]).
class KutPanel extends StatefulWidget {
  const KutPanel({
    super.key,
    required this.players,
    required this.config,
    required this.l,
    required this.onSave,
    this.roundIndex = 0,
    this.playedMetas = const [],
    this.restoreMeta,
    this.totalsByPlayerId = const {},
    this.currentPenalties = const [],
    this.onAddPenalty,
  });

  final List<PlayerRecord> players;
  final Map<String, String> config;
  final AppLocalizations l;
  final void Function(Map<int, int> scores, Map<String, String> meta) onSave;
  final int roundIndex;
  final List<Map<String, String>> playedMetas;
  final Map<String, String>? restoreMeta;
  final Map<int, int> totalsByPlayerId;
  final List<String> currentPenalties;
  final VoidCallback? onAddPenalty;

  @override
  State<KutPanel> createState() => _KutPanelState();
}

class _KutPanelState extends State<KutPanel> {
  String? _taskKey;
  int? _speakerId;
  String _outcome = 'opened';
  int _step = 0;
  String? _error;
  final Map<int, TextEditingController> _controllers = {};
  final Set<int> _bitirdiIds = {};
  static const List<String> _outcomeOptions = [
    'finished',
    'opened',
    'notOpened'
  ];

  @override
  void initState() {
    super.initState();
    for (final p in widget.players) {
      _controllers[p.id] = TextEditingController();
    }
    _applyRestore();
    if (_sequential) {
      final available = _availableTaskKeys();
      if (available.isNotEmpty) _taskKey = available.first;
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _applyRestore() {
    final meta = widget.restoreMeta;
    if (meta == null) return;
    final task = meta['task'];
    if (task != null && _allTaskKeys().contains(task)) {
      _taskKey = task;
      _step = 1;
    }
    final speaker = int.tryParse(meta['speaker'] ?? '');
    if (speaker != null && widget.players.any((p) => p.id == speaker)) {
      _speakerId = speaker;
    }
    final outcome = meta['speakerOutcome'];
    if (outcome != null && _outcomeOptions.contains(outcome)) {
      _outcome = outcome;
    }
    final scores = meta['scores'];
    if (scores != null && scores.isNotEmpty) {
      for (final part in scores.split(',')) {
        final seg = part.split(':');
        if (seg.length != 2) continue;
        final id = int.tryParse(seg[0]);
        if (id != null && _controllers.containsKey(id)) {
          _controllers[id]!.text = seg[1];
          if (seg[1] == '0') _bitirdiIds.add(id);
        }
      }
      _step = 1;
    }
  }

  List<String> _allTaskKeys() => kutAllTaskKeys(widget.config);

  Set<String> get _playedTasks => {
        for (final meta in widget.playedMetas)
          if ((meta['task'] ?? '').isNotEmpty) meta['task']!,
      };

  bool get _sequential =>
      (widget.config['mode'] ?? 'SELECTABLE') == 'SEQUENTIAL';

  List<String> _availableTaskKeys() {
    final all = _allTaskKeys();
    final played = _playedTasks;
    final remaining = all.where((k) => !played.contains(k)).toList();
    if (_sequential) {
      return remaining.isEmpty ? const [] : [remaining.first];
    }
    final regularRemaining =
        remaining.where((k) => k != KutEngine.finalKey).toList();
    return [
      ...regularRemaining,
      if (regularRemaining.isEmpty && remaining.contains(KutEngine.finalKey))
        KutEngine.finalKey,
    ];
  }

  int _computeSpeakerId() {
    if (_speakerId != null) return _speakerId!;
    final seats = widget.players.map((p) => p.id).toList();
    if (seats.isEmpty) return 0;
    final firstRaw = widget.config['firstSpeaker'];
    final first = int.tryParse(firstRaw ?? '') ?? seats.first;
    return KutEngine.speakerPlayerId(seats, first, widget.roundIndex + 1);
  }

  int? get _leaderId {
    if (widget.roundIndex == 0 || widget.players.isEmpty) return null;
    var best = widget.players.first;
    for (final p in widget.players) {
      if ((widget.totalsByPlayerId[p.id] ?? 0) <
          (widget.totalsByPlayerId[best.id] ?? 0)) {
        best = p;
      }
    }
    final bestTotal = widget.totalsByPlayerId[best.id] ?? 0;
    final tied = widget.players
        .where((p) => (widget.totalsByPlayerId[p.id] ?? 0) == bestTotal)
        .length;
    return tied == 1 ? best.id : null;
  }

  bool get _scoresValid => widget.players.every((p) {
        final c = _controllers[p.id];
        if (c == null || c.text.trim().isEmpty) return false;
        final v = int.tryParse(c.text.trim());
        return v != null && v >= 0 && v <= KutEngine.maxScore;
      });

  Map<int, int> _computeScores() => {
        for (final p in widget.players)
          p.id: _bitirdiIds.contains(p.id)
              ? 0
              : int.tryParse(_controllers[p.id]?.text.trim() ?? '') ?? 0,
      };

  Map<String, String> _buildMeta() => {
        'task': _taskKey ?? '',
        'speaker': _computeSpeakerId().toString(),
        'mode': widget.config['mode'] ?? 'SELECTABLE',
        'speakerOutcome': _outcome,
      };

  void _tryContinue() {
    if (_taskKey == null) {
      setState(() => _error = widget.l.kutTaskSelectFirst);
      return;
    }
    setState(() {
      _error = null;
      _step = 1;
    });
  }

  void _trySave() {
    if (_taskKey == null) {
      setState(() {
        _step = 0;
        _error = widget.l.kutTaskSelectFirst;
      });
      return;
    }
    if (!_scoresValid) {
      final missing = [
        for (final p in widget.players)
          if ((_controllers[p.id]?.text.trim() ?? '').isEmpty ||
              int.tryParse(_controllers[p.id]!.text.trim()) == null ||
              int.parse(_controllers[p.id]!.text.trim()) < 0 ||
              int.parse(_controllers[p.id]!.text.trim()) > KutEngine.maxScore)
            p.fullName,
      ];
      setState(() => _error = missing.isEmpty
          ? widget.l.kutScoreEntryError
          : widget.l.kutScoreMissing(missing.join(', ')));
      return;
    }
    setState(() => _error = null);
    widget.onSave(_computeScores(), _buildMeta());
  }

  @override
  Widget build(BuildContext context) {
    return _step == 0 ? _taskStep(context) : _scoreStep(context);
  }

  Widget _pill(String text, {bool highlighted = false}) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: highlighted
            ? theme.colorScheme.primaryContainer
            : theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(50),
      ),
      child: Text(text,
          style: theme.textTheme.labelLarge?.copyWith(
              color: highlighted
                  ? theme.colorScheme.onPrimaryContainer
                  : theme.colorScheme.onSurfaceVariant)),
    );
  }

  Widget _headerPills(AppLocalizations l) {
    final speakerId = _computeSpeakerId();
    final speakerName = widget.players
        .where((p) => p.id == speakerId)
        .map((p) => p.fullName)
        .firstOrNull;
    final leaderId = _leaderId;
    final leaderName = leaderId == null
        ? null
        : widget.players
            .where((p) => p.id == leaderId)
            .map((p) => p.fullName)
            .firstOrNull;
    final total = _allTaskKeys().length;
    return Wrap(spacing: 8, runSpacing: 8, children: [
      _pill(l.kutRoundFormat(widget.roundIndex + 1, total), highlighted: true),
      if (speakerName != null) _pill('${l.kutSpeaker}: $speakerName'),
      if (leaderName != null) _pill('★ ${l.kutLeader}: $leaderName'),
    ]);
  }

  Widget _taskStep(BuildContext context) {
    final l = widget.l;
    final theme = Theme.of(context);
    final all = _allTaskKeys();
    final played = _playedTasks;
    final available = _availableTaskKeys().toSet();
    final speakerId = _computeSpeakerId();
    final speakerName = widget.players
        .where((p) => p.id == speakerId)
        .map((p) => p.fullName)
        .firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _headerPills(l),
        const SizedBox(height: 12),
        Text(l.kutTaskSelectionTitle, style: theme.textTheme.titleMedium),
        if (speakerName != null)
          Text(l.kutTaskSelectionSub(speakerName),
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 8),
        for (final key in all)
          Builder(builder: (context) {
            final isPlayed = played.contains(key);
            final isFinal = key == KutEngine.finalKey;
            final locked = isFinal && !available.contains(key) && !isPlayed;
            final enabled = available.contains(key);
            final selected = _taskKey == key;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isFinal) ...[
                  const SizedBox(height: 4),
                  Text(l.kutSpecialGamesTitle,
                      style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                ],
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: BrandCard(
                    padding: EdgeInsets.zero,
                    backgroundColor:
                        selected ? theme.colorScheme.primaryContainer : null,
                    onTap: enabled
                        ? () => setState(() {
                              _taskKey = key;
                              _error = null;
                            })
                        : null,
                    child: ListTile(
                      leading: Icon(
                        isPlayed
                            ? Icons.check_circle_rounded
                            : locked
                                ? Icons.lock_rounded
                                : selected
                                    ? Icons.radio_button_checked_rounded
                                    : Icons.radio_button_unchecked_rounded,
                        color: enabled || isPlayed
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                      title: Text(kutTaskName(l, key),
                          style: TextStyle(
                              color: enabled
                                  ? null
                                  : theme.colorScheme.onSurfaceVariant)),
                      subtitle: locked
                          ? Text(l.kutLockedFinal)
                          : isPlayed
                              ? Text(l.kutPlayed)
                              : null,
                    ),
                  ),
                ),
              ],
            );
          }),
        if (_error != null) ...[
          Semantics(
              liveRegion: true,
              child: Text(_error!,
                  style: TextStyle(color: theme.colorScheme.error))),
          const SizedBox(height: 8),
        ],
        FilledButton.icon(
          onPressed: _tryContinue,
          icon: const Icon(Icons.arrow_forward_rounded),
          label: Text(l.kutEnterScores),
        ),
      ],
    );
  }

  Widget _scoreStep(BuildContext context) {
    final l = widget.l;
    final theme = Theme.of(context);
    final speakerId = _computeSpeakerId();
    final speakerName = widget.players
        .where((p) => p.id == speakerId)
        .map((p) => p.fullName)
        .firstOrNull;
    final bonusEnabled = widget.config['speakerBonus'] == 'true';
    final bonusPoints = KutEngine.resolveSpeakerBonusPoints(
        int.tryParse(widget.config['speakerBonusPoints'] ?? ''));
    final islerPoints = KutEngine.resolveIslerPenaltyPoints(
        int.tryParse(widget.config['islerPenalty'] ?? ''));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _headerPills(l),
        const SizedBox(height: 12),
        Text(l.kutScoreEntryTitle, style: theme.textTheme.titleMedium),
        Text(l.kutScoreEntrySub,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        if (_taskKey != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(l.kutTaskLabel(kutTaskName(l, _taskKey!)),
                style: theme.textTheme.titleSmall),
          ),
        if (bonusEnabled && speakerName != null) ...[
          const SizedBox(height: 12),
          Text(l.kutSpeakerBonusEntryTitle(speakerName, bonusPoints),
              style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            BrandChip(
              label: l.kutSpeakerOutcomeFinished(bonusPoints),
              selected: _outcome == 'finished',
              onSelected: () => setState(() => _outcome = 'finished'),
            ),
            BrandChip(
              label: l.kutSpeakerOutcomeOpened,
              selected: _outcome == 'opened',
              onSelected: () => setState(() => _outcome = 'opened'),
            ),
            BrandChip(
              label: l.kutSpeakerOutcomeNotOpened(bonusPoints),
              selected: _outcome == 'notOpened',
              onSelected: () => setState(() => _outcome = 'notOpened'),
            ),
          ]),
          const SizedBox(height: 8),
          _pill(l.kutSpeakerBonusChip(switch (_outcome) {
            'finished' => '-$bonusPoints',
            'notOpened' => '+$bonusPoints',
            _ => '0',
          })),
        ],
        const SizedBox(height: 12),
        for (final p in widget.players) _playerRow(p, speakerId),
        // Cezalar alttaki ortak bölümde silmeli listelenir (çift yok).
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: widget.onAddPenalty,
              icon: const Icon(Icons.add_rounded),
              label: Text(
                  '${l.kutAddPenalty} (${l.kutIslerPenaltyChip(islerPoints)})'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton(
              onPressed: () => setState(() {
                _step = 0;
                _error = null;
              }),
              child: Text(l.kutSelectTask),
            ),
          ),
        ]),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Semantics(
              liveRegion: true,
              child: Text(_error!,
                  style: TextStyle(color: theme.colorScheme.error))),
        ],
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _trySave,
          icon: const Icon(Icons.check_rounded),
          label: Text(l.kutSaveRoundTask),
        ),
      ],
    );
  }

  Widget _playerRow(PlayerRecord p, int speakerId) {
    final c = _controllers[p.id]!;
    final isLeader = _leaderId == p.id;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          PlayerAvatar(label: p.initials, colorIndex: p.colorIndex),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: Text(
              '${p.fullName}'
              '${p.id == speakerId ? ' (${widget.l.kutSpeaker})' : ''}'
              '${isLeader ? ' ★' : ''}',
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: TextField(
              restorationId: 'kut-score-${p.id}',
              controller: c,
              onChanged: (_) => setState(() {
                if (c.text.trim() != '0') _bitirdiIds.remove(p.id);
                if (_scoresValid) _error = null;
              }),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(7),
              ],
              decoration: InputDecoration(
                  labelText: widget.l.kutScoreValue(p.fullName),
                  hintText: widget.l.kutScoreEntry),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: BrandChip(
              label: widget.l.kutFinishedQuick,
              selected: _bitirdiIds.contains(p.id),
              onSelected: () => setState(() {
                if (!_bitirdiIds.contains(p.id)) {
                  _bitirdiIds.add(p.id);
                  c.text = '0';
                } else {
                  _bitirdiIds.remove(p.id);
                  c.text = '';
                }
              }),
            ),
          ),
        ],
      ),
    );
  }
}
