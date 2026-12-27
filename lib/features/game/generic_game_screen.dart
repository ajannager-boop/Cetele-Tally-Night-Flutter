import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/providers.dart';
import '../../core/db/session_repository.dart';
import '../../core/model/game_definitions.dart';
import '../../core/model/game_type.dart';
import '../../core/model/player.dart';
import '../../core/theme/brand_background.dart';
import '../../core/widgets/app_navigator.dart';
import '../../core/widgets/common_widgets.dart';
import '../../l10n/generated/app_localizations.dart';
import 'panels/batak_panel.dart';
import 'panels/king_panel.dart';
import 'panels/kut_panel.dart';
import 'panels/okey101_panel.dart';
import 'panels/okey_classic_panel.dart';
import 'panels/pisti_panel.dart';
import 'panels/tavla_panel.dart';
import '../result/result_screen.dart';

/// Skorsuz oyun ekranı iskeleti (§5): oturum snapshot'ı yüklenir, oyuncu
/// başına skor girişleri, ceza'lar, geri al/paylaş/şimdi bitim işlemleri
/// yönetilir. Yazarlar çift-dokunma korumalıdır.
class GenericGameScreen extends ConsumerStatefulWidget {
  const GenericGameScreen({super.key, required this.sessionId});
  final int sessionId;

  @override
  ConsumerState<GenericGameScreen> createState() => _GenericGameScreenState();
}

class _GenericGameScreenState extends ConsumerState<GenericGameScreen> {
  final Map<int, TextEditingController> _controllers = {};
  final DoubleTapGuard _guard = DoubleTapGuard();
  int? _formForRound;
  Map<int, int>? _pendingRestore;
  Map<String, String>? _pendingPanelRestore;
  SessionSnapshot? _snapshot;
  Object? _loadError;
  bool _firstLoad = true;

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  SessionRepository get _repo => ref.read(sessionRepositoryProvider);

  TextEditingController _controllerFor(int playerId) =>
      _controllers.putIfAbsent(playerId, TextEditingController.new);

  /// Snapshot yüklendiğinde forma uygulanır: tur değişmişse sıfırla,
  /// geri yükleme verisi varsa doldur.
  void _syncForm(SessionSnapshot snap) {
    final key = snap.scoredRoundCount;
    if (_formForRound == key) return;
    _formForRound = key;
    final restore = _pendingRestore;
    for (final p in snap.playersSeatOrder) {
      final c = _controllerFor(p.id);
      c.text = restore == null ? '' : '${restore[p.id] ?? 0}';
    }
    _pendingRestore = null;
  }

  /// Snapshot yenilenir; hata durumunda UI gösterilir.
  Future<void> _refresh() async {
    try {
      final s = await _repo.loadSnapshot(widget.sessionId);
      if (!mounted) return;
      setState(() {
        _snapshot = s;
        _loadError = null;
        if (s != null) _syncForm(s);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadError = e);
    }
  }

  /// Eli kaydet + snackbar (Geri al) + bitiş kontrolü.
  Future<void> _saveRound() async {
    if (_guard.isBusy) return;
    final l10n = AppLocalizations.of(context)!;
    await _guard.run(() async {
      final snapshot = await _repo.loadSnapshot(widget.sessionId);
      if (snapshot == null) return;
      if (!mounted) return;
      final scores = <int, int>{};
      for (final p in snapshot.playersSeatOrder) {
        final raw = _controllerFor(p.id).text.trim();
        final v = raw.isEmpty ? 0 : int.tryParse(raw);
        if (v == null || v.abs() > 1000000) {
          if (!mounted) return;
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l10n.saveInvalid)));
          return;
        }
        scores[p.id] = v;
      }
      await _commitRound(scores, const {});
    });
  }

  /// Panellerin sağladığı skorları/metayı kaydet; bitiş/geri-al davranışı
  /// tek yerdir.
  Future<void> _panelSave(
      Map<int, int> scores, Map<String, String> meta) async {
    if (_guard.isBusy) return;
    await _guard.run(() => _commitRound(scores, meta));
  }

  /// Round + skorları yazar, bitiş kontrolü yapar, Geri-al snackbar'ı gösterir.
  Future<void> _commitRound(
      Map<int, int> scores, Map<String, String> meta) async {
    final snapshot = await _repo.loadSnapshot(widget.sessionId);
    if (snapshot == null) return;
    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final roundIndex = snapshot.scoredRoundCount + 1;
    // King Tek Başına (§4.2): meta kingMade=1 + counts'tan yapan bulunur.
    // ignored: elin skorları yazılmaz, oyun biter. counted: skorlar
    // yazılır, oyun biter. celebrate (eski oturum varsayılanı): oyun sürer.
    final type = GameType.fromStorageKey(snapshot.session.gameType);
    int? kingMakerId;
    if (type == GameType.king && meta['kingMade'] == '1') {
      final threshold = (int.tryParse(snapshot.config['threshold'] ?? '') ?? 10)
          .clamp(1, 13)
          .toInt();
      for (final part in (meta['counts'] ?? '').split(',')) {
        final seg = part.split(':');
        if (seg.length != 2) continue;
        final id = int.tryParse(seg[0]);
        final count = int.tryParse(seg[1]);
        if (id != null && count != null && count >= threshold) {
          kingMakerId = id;
          break;
        }
      }
    }
    final kingMadeRule = snapshot.config['kingMadeRule'] ?? 'celebrate';
    final finishKingMade = kingMakerId != null && kingMadeRule != 'celebrate';
    final ignoreKingHand = kingMakerId != null && kingMadeRule == 'ignored';
    final roundId = await _repo.createRound(
        sessionId: widget.sessionId, roundIndex: roundIndex, meta: meta);
    if (!ignoreKingHand) {
      await _repo.saveScores(
          roundId: roundId,
          sessionPlayerIdByPlayerId: snapshot.sessionPlayerIdByPlayerId,
          scoresByPlayerId: scores);
    }
    // Küt konuşan bonusu ayrı kalemdir (speaker_bonus); undo silinir.
    if (type == GameType.kut && snapshot.config['speakerBonus'] == 'true') {
      final speakerId = int.tryParse(meta['speaker'] ?? '');
      final memberId = speakerId == null
          ? null
          : snapshot.sessionPlayerIdByPlayerId[speakerId];
      final storedBonus =
          int.tryParse(snapshot.config['speakerBonusPoints'] ?? '');
      final bonusPoints =
          (storedBonus != null && storedBonus >= 0 ? storedBonus : 50)
              .clamp(0, 1000)
              .toInt();
      final bonus = switch (meta['speakerOutcome']) {
        'finished' => -bonusPoints,
        'notOpened' => bonusPoints,
        _ => 0,
      };
      if (memberId != null && bonus != 0) {
        await _repo.addPenalty(
            roundId: roundId,
            sessionPlayerId: memberId,
            typeKey: 'speaker_bonus',
            label: 'speaker_bonus',
            points: bonus);
      }
    }
    if (finishKingMade) {
      await _repo.updateConfig(widget.sessionId, {
        ...snapshot.config,
        GameDefinitions.keyKingMadeWinner: kingMakerId.toString(),
      });
    }
    ref.invalidate(sessionSnapshotProvider(widget.sessionId));
    final fresh = await _repo.loadSnapshot(widget.sessionId);
    if (fresh == null) return;
    final finished = finishKingMade || _shouldFinish(fresh);
    if (finished) {
      await _repo.finishSession(widget.sessionId);
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        AppNavigator.pushUnique<void>(
            context,
            'result-${widget.sessionId}',
            (_) =>
                ResultScreen(sessionId: widget.sessionId, earlyFinish: false));
      }
      return;
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(l10n.roundSaved),
        action: SnackBarAction(
            label: l10n.undo, onPressed: () => _undoLatest(roundIndex)),
      ));
    }
  }

  /// Son scored round'u siler; formu geri alınan elin verisiyle doldurur.
  Future<void> _undoLatest([int? expectedRoundIndex]) async {
    if (_guard.isBusy) return;
    await _guard.run(() async {
      final snapshot = await _repo.loadSnapshot(widget.sessionId);
      if (snapshot == null) return;
      final type = GameType.fromStorageKey(snapshot.session.gameType);
      if (type == GameType.kut) {
        // Küt geri alma: tur kalır, skorlar + bonus silinir, işler
        // cezaları kalır; aynı el yeniden girilir.
        final cands =
            snapshot.rounds.where((r) => r.scoresByPlayerId.isNotEmpty);
        if (cands.isEmpty) return;
        final latest =
            cands.reduce((a, b) => a.roundIndex > b.roundIndex ? a : b);
        final undone = await _repo.undoLatestKutRound(widget.sessionId,
            expectedRoundIndex: expectedRoundIndex ?? latest.roundIndex);
        if (undone == null) return;
        _pendingPanelRestore = Map<String, String>.from(latest.meta);
        _formForRound = null;
        ref.invalidate(sessionSnapshotProvider(widget.sessionId));
        await _refresh();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(() => _pendingPanelRestore = null);
        });
        return;
      }
      final cands = snapshot.rounds.where(
          (r) => r.scoresByPlayerId.isNotEmpty || r.meta['kingMade'] == '1');
      if (cands.isEmpty) return;
      final latest =
          cands.reduce((a, b) => a.roundIndex > b.roundIndex ? a : b);
      final captured = Map<int, int>.from(latest.scoresByPlayerId);
      final capturedMeta = Map<String, String>.from(latest.meta);
      final undone = await _repo.undoLatestScoredRound(widget.sessionId,
          expectedRoundIndex: expectedRoundIndex ?? latest.roundIndex);
      if (undone == null) return;
      _pendingRestore = captured;
      _pendingPanelRestore = capturedMeta;
      _formForRound = null;
      ref.invalidate(sessionSnapshotProvider(widget.sessionId));
      await _refresh();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _pendingPanelRestore = null);
      });
    });
  }

  bool _shouldFinish(SessionSnapshot snap) {
    final type = GameType.fromStorageKey(snap.session.gameType);
    if (type == GameType.kut) return false;
    if (type == null) return false;
    final config = snap.config;
    final ids = snap.playersSeatOrder.map((p) => p.id).toList();
    final totals = snap.totalsByPlayerId;
    final expected = GameDefinitions.expectedRounds(type, config);
    final targetReached = GameDefinitions.targetReached(type, config, totals);
    final tiedAtTarget =
        GameDefinitions.isTiedAtTarget(type, config, ids, totals);
    if (expected > 0 && snap.scoredRoundCount >= expected) return true;
    if (targetReached && !tiedAtTarget) return true;
    // Klasik yarış (§4.4): bitiş startPoints'e bakar, endValue'ya değil;
    // anahtar yoksa ofset 0. Yeni eşli hesapta takım toplamı.
    if (type == GameType.okeyClassic && config['endMode'] == 'race') {
      final offset = GameDefinitions.startOffset(type, config);
      if (GameDefinitions.isTeams(type, config) &&
          config['teamScoring'] == 'team' &&
          ids.length == 4) {
        return GameDefinitions.teamTotals(ids, totals)
            .values
            .any((v) => v + offset <= 0);
      }
      return ids.any((id) => (totals[id] ?? 0) + offset <= 0);
    }
    return false;
  }

  /// Ceza ekle: açılmış skorsuz tur ile; el sayısı artırmaz, form sıfırlanmaz.
  Future<void> _addPenalty(PlayerRecord player, PenaltyPreset preset) async {
    if (_guard.isBusy) return;
    await _guard.run(() async {
      final snap = await _repo.loadSnapshot(widget.sessionId);
      if (snap == null) return;
      final memberId = snap.sessionPlayerIdByPlayerId[player.id];
      if (memberId == null) return;
      final roundIndex = snap.scoredRoundCount + 1;
      final roundId = await _repo.createRound(
          sessionId: widget.sessionId, roundIndex: roundIndex);
      await _repo.addPenalty(
          roundId: roundId,
          sessionPlayerId: memberId,
          typeKey: preset.typeKey,
          label: preset.label,
          points: preset.points);
      ref.invalidate(sessionSnapshotProvider(widget.sessionId));
      await _refresh();
    });
  }

  /// Şimdi bitir (onaylı).
  Future<void> _manualFinish() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.confirmFinish),
        content: Text(l10n.confirmFinishDesc),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel)),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.finish)),
        ],
      ),
    );
    if (confirmed != true) return;
    if (_guard.isBusy) return;
    await _guard.run(() async {
      await _repo.finishSession(widget.sessionId);
      ref.invalidate(sessionSnapshotProvider(widget.sessionId));
      if (mounted) {
        AppNavigator.pushUnique<void>(
            context,
            'result-${widget.sessionId}',
            (_) =>
                ResultScreen(sessionId: widget.sessionId, earlyFinish: true));
      }
    });
  }

  /// Paylaş: metin kopyalama (PNG kartı result ekranındadır).
  Future<void> _shareResult() async {
    if (_guard.isBusy) return;
    final l10n = AppLocalizations.of(context)!;
    await _guard.run(() async {
      final snapshot = await _repo.loadSnapshot(widget.sessionId);
      if (snapshot == null) return;
      if (!mounted) return;
      final players = snapshot.playersSeatOrder;
      final ids = players.map((p) => p.id).toList();
      final totals = snapshot.totalsByPlayerId;
      final type = GameType.fromStorageKey(snapshot.session.gameType);
      final config = snapshot.config;
      if (type == null) return;
      final winners = GameDefinitions.winners(type, config, ids, totals);
      final tied = winners.isEmpty ||
        (GameDefinitions.isTeams(type, config)
            ? winners.length == ids.length
            : winners.length > 1);
      final names = players
          .where((p) => winners.contains(p.id))
          .map((p) => p.fullName)
          .join(', ');
      final text = tied
          ? l10n.tieResult
          : '${l10n.winnerResult}: $names\n${l10n.totals}:';
      await Clipboard.setData(ClipboardData(text: text));
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.copiedClipboard)));
    });
  }

  String _gameName(AppLocalizations l, GameType type) => switch (type) {
        GameType.kut => l.gameNameKut,
        GameType.king => l.gameNameKing,
        GameType.okey101 => l.gameNameOkey101,
        GameType.okeyClassic => l.gameNameClassicOkey,
        GameType.batak => l.gameNameBatak,
        GameType.pisti => l.gameNamePisti,
        GameType.tavla => l.gameNameTavla,
        GameType.custom => l.gameNameCustom,
      };

  Widget _buildGameHeader(AppLocalizations l, SessionSnapshot snap) {
    final type = GameType.fromStorageKey(snap.session.gameType);
    if (type == GameType.king) {
      final seq = [
        l.sectionEl,
        l.sectionKupa,
        l.sectionErkek,
        l.sectionKiz,
        l.sectionKoz,
        l.sectionRifki,
        l.sectionSonIki,
        l.sectionKoz,
        l.sectionKoz,
        l.sectionKoz
      ];
      final name = seq[snap.scoredRoundCount % seq.length];
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Text(l.currentSection(name),
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center),
      );
    }
    if (type == GameType.okeyClassic && snap.config['endMode'] == 'race') {
      final start = GameDefinitions.startOffset(type, snap.config);
      final ids = snap.playersSeatOrder.map((p) => p.id).toList();
      final rawValues = GameDefinitions.isTeams(type!, snap.config) &&
              snap.config['teamScoring'] == 'team' &&
              ids.length == 4
          ? GameDefinitions.teamTotals(ids, snap.totalsByPlayerId)
              .values
              .toList()
          : ids.map((id) => snap.totalsByPlayerId[id] ?? 0).toList();
      rawValues.sort();
      final lowest = start + (rawValues.isEmpty ? 0 : rawValues.first);
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Text(l.remainingPoints(lowest),
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _scoreField(
      PlayerRecord p, List<PenaltyPreset> quick, AppLocalizations l) {
    final c = _controllerFor(p.id);
    return BrandCard(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            PlayerAvatar(label: p.initials, colorIndex: p.colorIndex),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                key: ValueKey('score-${p.id}-$_formForRound'),
                controller: c,
                decoration: InputDecoration(
                  labelText: l.scoreValue(p.fullName),
                  hintText: l.manualScore,
                ),
                validator: (v) {
                  final val = v ?? '';
                  if (val.isNotEmpty &&
                      (int.tryParse(val)?.abs() ?? 0) > 1000000) {
                    return l.saveInvalid;
                  }
                  return null;
                },
              ),
            ),
            if (quick.isNotEmpty)
              ...quick.map((pen) => Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: ChoiceChip(
                      label: Text('+${pen.points}'),
                      selected: (int.tryParse(c.text) ?? 0) >= pen.points,
                      onSelected: (_) => setState(() => c.text =
                          '${(int.tryParse(c.text) ?? 0) + pen.points}'),
                    ),
                  )),
          ],
        ),
      ),
    );
  }

  Widget _penaltyPanel(AppLocalizations l, SessionSnapshot snap) {
    final type = GameType.fromStorageKey(snap.session.gameType);
    if (type == null) return const SizedBox.shrink();
    final presets = GameDefinitions.penaltyPresets(type, snap.config);
    if (presets.isEmpty) return const SizedBox.shrink();
    return BrandCard(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.penalties, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ...snap.playersSeatOrder.map((player) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      PlayerAvatar(
                          label: player.initials,
                          colorIndex: player.colorIndex),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          decoration: InputDecoration(
                              labelText: l.penalty, hintText: l.addPenalty),
                          items: presets
                              .map((pr) => DropdownMenuItem<String>(
                                    value: pr.typeKey,
                                    child: Text('${pr.label} ±${pr.points}'),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            final preset = presets.firstWhere(
                                (pr) => pr.typeKey == value,
                                orElse: () => presets.first);
                            _addPenalty(player, preset);
                          },
                        ),
                      ),
                    ],
                  ),
                )),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: presets
                  .map((p) => FilterChip(
                        label: Text('+${p.points} ${p.label}'),
                        selected: false,
                        onSelected: (_) {},
                      ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  String? _leaderLine(AppLocalizations l, SessionSnapshot snap) {
    final type = GameType.fromStorageKey(snap.session.gameType);
    if (type == null) return null;
    final config = snap.config;
    final players = snap.playersSeatOrder;
    if (players.isEmpty) return null;
    final totals = snap.totalsByPlayerId;
    final high = GameDefinitions.winnerHighest(type, config);
    final teams = GameDefinitions.isTeams(type, config) && players.length == 4;
    if (teams) {
      final groups =
          GameDefinitions.teamTotals(players.map((p) => p.id).toList(), totals);
      final values = groups.values.toList()..sort();
      final best = high ? values.last : values.first;
      if (groups.values.where((v) => v == best).length != 1) return null;
      final team = groups.entries.firstWhere((e) => e.value == best).key;
      final other = groups.entries.elementAt(team == 0 ? 1 : 0).value;
      final diff = best - other;
      return '${l.teamLabel(team + 1)} leads by $diff';
    }
    final values = players.map((p) => totals[p.id] ?? 0).toList()..sort();
    final best = high ? values.last : values.first;
    if (values.where((v) => v == best).length != 1) return null;
    final runnerUp = high ? values[values.length - 2] : values[1];
    final leaderName =
        players.firstWhere((p) => (totals[p.id] ?? 0) == best).fullName;
    return l.leadsBy(leaderName, best - runnerUp);
  }

  Widget _actionRow(AppLocalizations l, SessionSnapshot snap) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (snap.scoredRoundCount > 0)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilledButton.tonal(
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text(l.confirmUndo),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: Text(l.cancel)),
                        FilledButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: Text(l.undo)),
                      ],
                    ),
                  );
                  if (confirmed == true) _undoLatest();
                },
                child: Text(l.undo),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilledButton.tonal(
              onPressed: _shareResult,
              child: Text(l.shareResult),
            ),
          ),
          FilledButton.tonal(
            onPressed: _manualFinish,
            child: Text(l.finishGame),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _refresh();
      setState(() => _firstLoad = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final snapshotAsync = ref.watch(sessionSnapshotProvider(widget.sessionId));

    // Determine snapshot from provider or fallback to local _snapshot
    SessionSnapshot? snap;
    if (snapshotAsync.hasValue) {
      snap = snapshotAsync.value!;
    } else if (_snapshot != null) {
      snap = _snapshot; // initial frame fallback before provider value arrives
    }

    // Handle loading / error / not found states
    if (snapshotAsync.isLoading && snap == null) {
      // loading — show spinner; but initState will resolve quickly
      if (_firstLoad) {
        return _loadingBody(l10n);
      }
    }
    if (snapshotAsync.hasError || _loadError != null) {
      return _errorBody(l10n);
    }
    if (snap == null) {
      // not found
      if (_firstLoad) {
        return _loadingBody(l10n);
      }
      return _notFoundBody(l10n);
    }

    // Normal game body
    final type = GameType.fromStorageKey(snap.session.gameType);
    final title = type == null ? l10n.gameNameCustom : _gameName(l10n, type);

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: BrandBackground(
        child: SafeArea(child: _buildBody(snap, l10n)),
      ),
    );
  }

  Widget _loadingBody(AppLocalizations l) => Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const CircularProgressIndicator(),
        const SizedBox(height: 16),
        Text(l.loadingMessage),
      ]));

  Widget _errorBody(AppLocalizations l) => Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(l.loadingError),
        const SizedBox(height: 16),
        TextButton(onPressed: () => _refresh(), child: Text(l.retry))
      ]));

  Widget _notFoundBody(AppLocalizations l) => Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(l.gameNotFound),
        const SizedBox(height: 16),
        TextButton(
            onPressed: () =>
                Navigator.of(context).popUntil((route) => route.isFirst),
            child: Text(l.goHome))
      ]));

  bool _hasPanel(GameType? type) =>
      type == GameType.kut ||
      type == GameType.king ||
      type == GameType.batak ||
      type == GameType.pisti ||
      type == GameType.okey101 ||
      type == GameType.okeyClassic ||
      type == GameType.tavla;

  /// Oyuna özel giriş paneli (§5 Giriş panelleri); panelli oyunlarda jenerik
  /// skor formu yerine gösterilir. Anahtar tur indeksine bağlıdır, böylece
  /// undo sonrası panel taze duruma döner.
  Widget _gamePanel(AppLocalizations l, SessionSnapshot snap) {
    final type = GameType.fromStorageKey(snap.session.gameType);
    final players = snap.playersSeatOrder;
    final config = snap.config;
    void save(Map<int, int> scores, Map<String, String> meta) =>
        _panelSave(scores, meta);
    return switch (type) {
      GameType.kut => KutPanel(
          key: ValueKey('panel-${type?.name}-${snap.scoredRoundCount}'),
          players: players,
          config: config,
          l: l,
          roundIndex: snap.scoredRoundCount,
          playedMetas: snap.scoredRounds.map((r) => r.meta).toList(),
          restoreMeta: _pendingPanelRestore,
          onSave: save),
      GameType.king => KingPanel(
          key: ValueKey('panel-${type?.name}-${snap.scoredRoundCount}'),
          players: players,
          config: config,
          l: l,
          scoredRoundCount: snap.scoredRoundCount,
          playedMetas: snap.scoredRounds.map((r) => r.meta).toList(),
          restoreMeta: _pendingPanelRestore,
          onSave: save),
      GameType.batak => BatakPanel(
          key: ValueKey('panel-${type?.name}-${snap.scoredRoundCount}'),
          players: players,
          config: config,
          l: l,
          roundIndex: snap.scoredRoundCount,
          restoreMeta: _pendingPanelRestore,
          onSave: save),
      GameType.pisti => PistiPanel(
          key: ValueKey('panel-${type?.name}-${snap.scoredRoundCount}'),
          players: players,
          config: config,
          l: l,
          restoreMeta: _pendingPanelRestore,
          onSave: save),
      GameType.okey101 => Okey101Panel(
          key: ValueKey('panel-${type?.name}-${snap.scoredRoundCount}'),
          players: players,
          config: config,
          l: l,
          roundIndex: snap.scoredRoundCount,
          restoreMeta: _pendingPanelRestore,
          onSave: save),
      GameType.okeyClassic => OkeyClassicPanel(
          key: ValueKey('panel-${type?.name}-${snap.scoredRoundCount}'),
          players: players,
          config: config,
          l: l,
          roundIndex: snap.scoredRoundCount,
          restoreMeta: _pendingPanelRestore,
          onSave: save),
      GameType.tavla => TavlaPanel(
          key: ValueKey('panel-${type?.name}-${snap.scoredRoundCount}'),
          players: players,
          config: config,
          l: l,
          roundIndex: snap.scoredRoundCount,
          totalsByPlayerId: snap.totalsByPlayerId,
          crawfordPlayed:
              snap.scoredRounds.any((r) => r.meta['crawford'] == '1'),
          restoreMeta: _pendingPanelRestore,
          onSave: save),
      _ => const SizedBox.shrink(),
    };
  }

  Widget _buildBody(SessionSnapshot snap, AppLocalizations l) {
    final type = GameType.fromStorageKey(snap.session.gameType);
    final hasPanel = _hasPanel(type);
    final config = snap.config;
    final quick = type == GameType.custom
        ? GameDefinitions.quickScoreButtons(config)
        : const <PenaltyPreset>[];
    final leaderLine = _leaderLine(l, snap);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Text(l.roundLabel(snap.scoredRoundCount + 1),
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center),
          ),
          _buildGameHeader(l, snap),
          if (leaderLine != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(leaderLine,
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center),
            ),
          if (!hasPanel)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Form(
                child: Column(
                  children: snap.playersSeatOrder
                      .map((p) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _scoreField(p, quick, l),
                          ))
                      .toList(),
                ),
              ),
            ),
          if (hasPanel) _gamePanel(l, snap),
          _penaltyPanel(l, snap),
          _actionRow(l, snap),
          if (!hasPanel)
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                      onPressed: _saveRound, child: Text(l.saveRound))),
            ),
        ],
      ),
    );
  }
}
