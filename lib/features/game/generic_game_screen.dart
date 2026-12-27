import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/providers.dart';
import '../../core/settings/feedback_service.dart';
import '../../core/settings/settings.dart';
import '../../core/db/session_repository.dart';
import '../../core/model/game_definitions.dart';
import '../../core/model/game_type.dart';
import '../../core/model/player.dart';
import '../../core/theme/brand_background.dart';
import '../../core/widgets/adaptive.dart';
import '../../core/widgets/app_navigator.dart';
import '../../core/widgets/common_widgets.dart';
import '../../l10n/generated/app_localizations.dart';
import '../king/king_engine.dart';
import 'panels/batak_panel.dart';
import 'panels/king_panel.dart';
import 'panels/kut_panel.dart';
import 'panels/okey101_panel.dart';
import 'panels/okey_classic_panel.dart';
import 'panels/pisti_panel.dart';
import 'panels/tavla_panel.dart';
import '../result/result_screen.dart';
import '../result/share_card.dart';

/// Skorsuz oyun ekranı iskeleti (§5): oturum snapshot'ı yüklenir, oyuncu
/// başına skor girişleri, ceza'lar, geri al/paylaş/şimdi bitim işlemleri
/// yönetilir. Yazarlar çift-dokunma korumalıdır.
class GenericGameScreen extends ConsumerStatefulWidget {
  const GenericGameScreen({
    super.key,
    required this.sessionId,
    this.restoreMeta,
    this.restoreScores,
    this.restoreForScoredCount,
  });
  final int sessionId;

  /// Sonuç ekranından son el geri alınınca açılan ekranda, geri alınan
  /// elin giriş durumu (Android restoredHand paritesi). Yalnız
  /// [restoreForScoredCount] skorlu el sayısına sahip snapshot'a uygulanır.
  final Map<String, String>? restoreMeta;
  final Map<int, int>? restoreScores;
  final int? restoreForScoredCount;

  @override
  ConsumerState<GenericGameScreen> createState() => _GenericGameScreenState();
}

class _GenericGameScreenState extends ConsumerState<GenericGameScreen> {
  final Map<int, TextEditingController> _controllers = {};
  final DoubleTapGuard _guard = DoubleTapGuard();
  int? _formForRound;
  Map<int, int>? _pendingRestore;
  Map<String, String>? _pendingPanelRestore;
  int? _restoreForScoredCount;
  SessionSnapshot? _snapshot;
  Object? _loadError;
  bool _firstLoad = true;

  @override
  void dispose() {
    _feedback().releaseKeepScreenOn();
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  SessionRepository get _repo => ref.read(sessionRepositoryProvider);

  /// Ayarlar hazır değilse (test) sessiz varsayılanlarla geri bildirim.
  FeedbackService _feedback() {
    try {
      return FeedbackService(ref.read(appSettingsProvider));
    } catch (_) {
      return FeedbackService(const AppSettings(
        locale: null,
        themeMode: ThemeMode.dark,
        language: 'system',
        theme: 'dark',
        sound: false,
        vibration: false,
        keepScreenOn: false,
      ));
    }
  }

  TextEditingController _controllerFor(int playerId) =>
      _controllers.putIfAbsent(playerId, TextEditingController.new);

  /// Snapshot yüklendiğinde forma uygulanır: tur değişmişse sıfırla,
  /// geri yükleme verisi varsa doldur.
  void _syncForm(SessionSnapshot snap) {
    final key = snap.scoredRoundCount;
    if (_formForRound == key) return;
    _formForRound = key;
    final restore =
        (_restoreForScoredCount == null || _restoreForScoredCount == key)
            ? _pendingRestore
            : null;
    for (final p in snap.playersSeatOrder) {
      final c = _controllerFor(p.id);
      c.text = restore == null ? '' : '${restore[p.id] ?? 0}';
    }
    if (restore != null) _pendingRestore = null;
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
    _pendingRestore = null;
    _pendingPanelRestore = null;
    _restoreForScoredCount = null;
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
    await _feedback().scoreSaved();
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
    if (!mounted) return;
    if (type == GameType.kut) {
      // Küt: snackbar yerine tur sonucu görünümü (Android
      // KutResultScreen); sonraki el / şimdi bitir / skorları düzenle.
      // Dialog guard bırakıldıktan sonra açılır ki düzenle/bitir
      // eylemleri guard'a takılmasın.
      final round =
          fresh.rounds.where((r) => r.roundIndex == roundIndex).firstOrNull;
      final playerIdByMemberId = {
        for (final e in fresh.sessionPlayerIdByPlayerId.entries) e.value: e.key,
      };
      final penaltyByPlayerId = <int, int>{};
      final bonusByPlayerId = <int, int>{};
      for (final penalty in round?.penalties ?? const <Never>[]) {
        final playerId = playerIdByMemberId[penalty.sessionPlayerId];
        if (playerId == null) continue;
        final target = penalty.typeKey == 'speaker_bonus'
            ? bonusByPlayerId
            : penaltyByPlayerId;
        target[playerId] = (target[playerId] ?? 0) + penalty.points;
      }
      final players = fresh.playersSeatOrder;
      final totals = fresh.totalsByPlayerId;
      final totalRounds = kutAllTaskKeys(fresh.config).length;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        final action = await showKutRoundResultDialog(
          context,
          players: players,
          taskKey: meta['task'] ?? '',
          roundIndex: roundIndex,
          totalRounds: totalRounds,
          roundScores: scores,
          penaltyByPlayerId: penaltyByPlayerId,
          speakerBonusByPlayerId: bonusByPlayerId,
          totalsByPlayerId: totals,
        );
        if (!mounted) return;
        switch (action) {
          case KutRoundResultAction.editScores:
            await _undoLatest(roundIndex);
          case KutRoundResultAction.finishNow:
            await _manualFinish();
          case KutRoundResultAction.nextRound:
          case null:
            break;
        }
      });
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(l10n.roundSaved),
      action: SnackBarAction(
          label: l10n.undo, onPressed: () => _undoLatest(roundIndex)),
    ));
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
        _restoreForScoredCount = snapshot.scoredRoundCount - 1;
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
      _restoreForScoredCount = snapshot.scoredRoundCount - 1;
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
    if (type == GameType.kut) {
      // Küt bitişi: tüm görevler + final eli oynanınca oyun biter
      // (erken bitirme _manualFinish ile ayrıca çalışır).
      return kutAllTasksPlayed(
          snap.config, snap.scoredRounds.map((r) => r.meta));
    }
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
      await _feedback().penaltyAdded();
      await _refresh();
    });
  }

  /// El içi cezayı sil (onaylı, Android PenaltiesSection ile aynı):
  /// silince snapshot yenilenir, toplam kartları güncellenir.
  Future<void> _deletePenalty(
      AppLocalizations l, int penaltyId, String label, int points) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.penaltyDeleteTitle),
        content: Text(l.penaltyDeleteConfirm(label, points)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l.cancel)),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l.delete,
                  style:
                      TextStyle(color: Theme.of(context).colorScheme.error))),
        ],
      ),
    );
    if (confirmed != true || _guard.isBusy) return;
    await _guard.run(() async {
      await _repo.deletePenalty(penaltyId);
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

  /// Paylaş: 1080px PNG skor kartı (Android ScoreShare paritesi).
  Future<void> _shareResult() async {
    if (_guard.isBusy) return;
    final l10n = AppLocalizations.of(context)!;
    await _guard.run(() async {
      final snapshot = await _repo.loadSnapshot(widget.sessionId);
      if (snapshot == null) return;
      if (!mounted) return;
      final type = GameType.fromStorageKey(snapshot.session.gameType);
      if (type == null) return;
      final players = snapshot.playersSeatOrder;
      final ids = players.map((p) => p.id).toList();
      final totals = snapshot.totalsByPlayerId;
      final winners =
          GameDefinitions.winners(type, snapshot.config, ids, totals);
      final names = players
          .where((p) => winners.contains(p.id))
          .map((p) => p.fullName)
          .join(', ');
      final text = winners.isEmpty
          ? l10n.tieResult
          : '${l10n.shareWinnerFormat(names)}\n${l10n.totals}:';
      await showScoreShareDialog(
        context,
        type: type,
        config: snapshot.config,
        players: players,
        totals: totals,
        fallbackText: text,
      );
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

  String _kingSectionLabel(AppLocalizations l, String key) => switch (key) {
        'el' => l.sectionEl,
        'kupa' => l.sectionKupa,
        'erkek' => l.sectionErkek,
        'kiz' => l.sectionKiz,
        'rifki' => l.sectionRifki,
        'soniki' => l.sectionSonIki,
        _ => l.sectionKoz,
      };

  /// El başlığı (Android HandHeader): King seçimli modda seçen + oyuncu
  /// başına kalan ceza/koz hakkı; sabit modda bölüm adı + konuşan + birim
  /// puan + ipucu + kalan koz hakkı. Klasik yarışta kalan puan satırı.
  Widget _buildGameHeader(AppLocalizations l, SessionSnapshot snap) {
    final type = GameType.fromStorageKey(snap.session.gameType);
    final config = snap.config;
    final players = snap.playersSeatOrder;
    final theme = Theme.of(context);
    final lines = <Widget>[];
    void rightsLine(String text) => lines.add(Text(text,
        style: theme.textTheme.bodySmall
            ?.copyWith(color: theme.colorScheme.onSurfaceVariant)));

    if (type == GameType.king && config['kingMode'] == KingEngine.modeChoice) {
      final selectorSeat =
          KingEngine.selectorSeatForHand(snap.scoredRoundCount, players.length);
      if (selectorSeat >= 0 && selectorSeat < players.length) {
        lines.add(Text(l.kingSelector(players[selectorSeat].fullName)));
      }
      final playedSelections = <(int, String)>[
        for (final round in snap.scoredRounds)
          if (int.tryParse(round.meta['selector'] ?? '') != null &&
              (round.meta['section'] ?? '').isNotEmpty)
            (int.parse(round.meta['selector']!), round.meta['section']!),
      ];
      final rights =
          KingEngine.choiceRightsRemaining(playedSelections, players.length);
      for (var seat = 0; seat < players.length; seat++) {
        final (ceza, koz) = rights[seat] ?? (3, 2);
        rightsLine(l.kingRightsChoice(players[seat].fullName, ceza, koz));
      }
    } else if (type == GameType.king) {
      final sequence = KingEngine.buildSequence(players.length);
      final def = snap.scoredRoundCount < sequence.length
          ? sequence[snap.scoredRoundCount]
          : null;
      if (def != null) {
        lines.add(Text(_kingSectionLabel(l, def.section.key),
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600)));
        if (def.takerSeat >= 0 && def.takerSeat < players.length) {
          lines.add(Text(l.kingTaker(players[def.takerSeat].fullName)));
        }
        lines.add(Text(l.kingUnitPoints(
            KingEngine.sectionWithPoints(def.section, config).unitPoints)));
        lines.add(Text(l.kingCountsHint,
            style: TextStyle(color: theme.colorScheme.onSurfaceVariant)));
        for (var seat = 0; seat < players.length; seat++) {
          final playedKoz = sequence
              .take(snap.scoredRoundCount)
              .where((d) =>
                  d.section.key == KingEngine.koz.key && d.takerSeat == seat)
              .length;
          rightsLine(l.kingRightsFixed(players[seat].fullName, 2 - playedKoz));
        }
      }
    }
    if (type == GameType.okeyClassic && config['endMode'] == 'race') {
      final start = GameDefinitions.startOffset(type, config);
      final ids = players.map((p) => p.id).toList();
      final rawValues = GameDefinitions.isTeams(type!, config) &&
              config['teamScoring'] == 'team' &&
              ids.length == 4
          ? GameDefinitions.teamTotals(ids, snap.totalsByPlayerId)
              .values
              .toList()
          : ids.map((id) => snap.totalsByPlayerId[id] ?? 0).toList();
      rawValues.sort();
      final lowest = start + (rawValues.isEmpty ? 0 : rawValues.first);
      lines.add(Text(l.remainingPoints(lowest)));
    }
    if (lines.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < lines.length; i++) ...[
            if (i > 0) const SizedBox(height: 4),
            lines[i],
          ],
        ],
      ),
    );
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
                restorationId: 'score-${widget.sessionId}-${p.id}',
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

  /// Preset etiketi (Android presetLabel): bilinen anahtarlar yerelleşir,
  /// özel oyun etiketleri olduğu gibi gösterilir.
  String _presetLabel(AppLocalizations l, PenaltyPreset preset) =>
      switch (preset.typeKey) {
        'islek_tas' => l.penaltyIslekTas,
        'okey_atma' => l.penaltyOkeyAtma,
        'geri_toplama' => l.penaltyGeriToplama,
        'okey_alinmasi' => l.penaltyOkeyAlinmasi,
        'el_gosterme' => l.penaltyElGosterme,
        'isler_atma' => l.penaltyIslerAtma,
        _ => preset.label,
      };

  /// Kayıtlı ceza etiketi (Android storedPenaltyLabel).
  String _storedPenaltyLabel(
          AppLocalizations l, String typeKey, String label) =>
      switch (typeKey) {
        'islek_tas' => l.penaltyIslekTas,
        'okey_atma' => l.penaltyOkeyAtma,
        'geri_toplama' => l.penaltyGeriToplama,
        'okey_alinmasi' => l.penaltyOkeyAlinmasi,
        'el_gosterme' => l.penaltyElGosterme,
        'isler_atma' => l.penaltyIslerAtma,
        'speaker_bonus' => l.speakerBonusTitle,
        _ => label,
      };

  /// El içi cezalar (Android PenaltiesSection): oyuncu satırında preset
  /// çipleri (dokununca o oyuncuya eklenir), altında bu elin cezaları
  /// oyuncu/etiket/puan ile ve silme butonuyla listelenir.
  Widget _penaltyPanel(AppLocalizations l, SessionSnapshot snap) {
    final type = GameType.fromStorageKey(snap.session.gameType);
    if (type == null) return const SizedBox.shrink();
    final presets = GameDefinitions.penaltyPresets(type, snap.config);
    if (presets.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final currentRound = snap.rounds
        .where((r) => r.roundIndex == snap.scoredRoundCount + 1)
        .lastOrNull;
    String ownerName(int sessionPlayerId) {
      for (final entry in snap.sessionPlayerIdByPlayerId.entries) {
        if (entry.value == sessionPlayerId) {
          for (final p in snap.playersSeatOrder) {
            if (p.id == entry.key) return p.fullName;
          }
        }
      }
      return '';
    }

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.inHandPenalties,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          for (final player in snap.playersSeatOrder) ...[
            Row(
              children: [
                Text(player.fullName,
                    style: const TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(width: 8),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final preset in presets) ...[
                          ActionChip(
                            label: Text(
                                '${_presetLabel(l, preset)} (${preset.points})',
                                style:
                                    TextStyle(color: colors.onErrorContainer)),
                            backgroundColor: colors.errorContainer,
                            side: BorderSide.none,
                            onPressed: () => _addPenalty(player, preset),
                          ),
                          const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          if (currentRound != null)
            for (final penalty in currentRound.penalties)
              Row(
                children: [
                  Expanded(
                    child: Text('${ownerName(penalty.sessionPlayerId)}: '
                        '${_storedPenaltyLabel(l, penalty.typeKey, penalty.label)} '
                        '${penalty.points}'),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    tooltip: l.delete,
                    onPressed: () => _deletePenalty(
                        l,
                        penalty.id,
                        _storedPenaltyLabel(l, penalty.typeKey, penalty.label),
                        penalty.points),
                  ),
                ],
              ),
        ],
      ),
    );
  }

  /// Lider satırı (Android leaderUnit): ilk el oynanmadan gösterilmez,
  /// en iyi toplam tekil değilse (beraberlik) gösterilmez. Fark mutlak
  /// değerdir; düşük kazanan oyunlarda da pozitif yazılır.
  String? _leaderLine(AppLocalizations l, SessionSnapshot snap) {
    final type = GameType.fromStorageKey(snap.session.gameType);
    if (type == null || snap.scoredRoundCount == 0) return null;
    final config = snap.config;
    final players = snap.playersSeatOrder;
    if (players.isEmpty) return null;
    final high = GameDefinitions.winnerHighest(type, config);
    final units = <(String, int)>[
      if (GameDefinitions.isTeams(type, config) && players.length == 4)
        for (final entry in GameDefinitions.teamTotals(
                players.map((p) => p.id).toList(), snap.totalsByPlayerId)
            .entries)
          (l.teamLabel(entry.key + 1), entry.value)
      else
        for (final p in players)
          (
            p.fullName,
            GameDefinitions.displayedTotals(
                    type, config, snap.totalsByPlayerId)[p.id] ??
                0
          ),
    ];
    if (units.length < 2) return null;
    final sorted = [...units]
      ..sort((a, b) => high ? b.$2.compareTo(a.$2) : a.$2.compareTo(b.$2));
    if (sorted[0].$2 == sorted[1].$2) return null;
    return l.leaderGap(sorted[0].$1, (sorted[0].$2 - sorted[1].$2).abs());
  }

  Widget _rankBadge(int rank, bool leader) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(minWidth: 30),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: leader ? colors.primary : colors.secondaryContainer,
        borderRadius: BorderRadius.circular(50),
      ),
      child: Text('#$rank',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: leader ? colors.onPrimary : colors.onSecondaryContainer)),
    );
  }

  /// Toplam kartları (panelin üstünde): oyuncu kartları kazanan yönüne
  /// göre sıralı, sıralama rozetli; lider (ilk elden sonra, eşlide takım
  /// kartı) vurgulanır. Gösterilen toplam başlangıç ofsetini içerir
  /// (Klasik yarış startPoints, Özel start — Android displayTotals);
  /// eşli takım toplamında ofset yalnız Klasik eşli takım hesabında
  /// eklenir (Android teamOffset).
  Widget _totalsSection(AppLocalizations l, SessionSnapshot snap) {
    final type = GameType.fromStorageKey(snap.session.gameType);
    if (type == null) return const SizedBox.shrink();
    final config = snap.config;
    final players = snap.playersSeatOrder;
    if (players.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final high = GameDefinitions.winnerHighest(type, config);
    final displayed =
        GameDefinitions.displayedTotals(type, config, snap.totalsByPlayerId);
    final teams = GameDefinitions.isTeams(type, config) && players.length == 4;
    final started = snap.scoredRoundCount > 0;

    int rankOf(int value, Iterable<int> values) =>
        1 + values.where((v) => high ? v > value : v < value).length;

    final ordered = players.indexed.toList()
      ..sort((a, b) {
        final av = displayed[a.$2.id] ?? 0;
        final bv = displayed[b.$2.id] ?? 0;
        final byTotal = high ? bv.compareTo(av) : av.compareTo(bv);
        return byTotal != 0 ? byTotal : a.$1.compareTo(b.$1);
      });

    Widget totalCard({required bool leader, required Widget child}) => Card(
          color: leader
              ? colors.primaryContainer
              : colors.surfaceContainer.withValues(alpha: .94),
          clipBehavior: Clip.antiAlias,
          child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: child),
        );

    final teamTotals = teams
        ? GameDefinitions.teamTotals(
                players.map((p) => p.id).toList(), snap.totalsByPlayerId)
            .map((team, value) => MapEntry(
                team,
                value +
                    (type == GameType.okeyClassic &&
                            config['teamScoring'] == 'team'
                        ? GameDefinitions.startOffset(type, config)
                        : 0)))
        : const <int, int>{};

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.totalsTitle,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (teams) ...[
            Row(
              children: [
                for (var team = 0; team < 2; team++) ...[
                  if (team > 0) const SizedBox(width: 8),
                  Expanded(
                    child: totalCard(
                      leader: started &&
                          rankOf(teamTotals[team] ?? 0, teamTotals.values) == 1,
                      child: Row(
                        children: [
                          _rankBadge(
                              rankOf(teamTotals[team] ?? 0, teamTotals.values),
                              started &&
                                  rankOf(teamTotals[team] ?? 0,
                                          teamTotals.values) ==
                                      1),
                          const SizedBox(width: 8),
                          Expanded(
                              child: Text(l.teamLabel(team + 1),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                  overflow: TextOverflow.ellipsis)),
                          Text('${teamTotals[team] ?? 0}',
                              style: theme.textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
          ],
          for (final (_, player) in ordered) ...[
            () {
              final total = displayed[player.id] ?? 0;
              final rank = rankOf(total, displayed.values);
              final leader = started && !teams && rank == 1;
              return totalCard(
                leader: leader,
                child: Row(
                  children: [
                    _rankBadge(rank, leader),
                    const SizedBox(width: 8),
                    PlayerAvatar(
                        label: player.initials,
                        colorIndex: player.colorIndex,
                        radius: 16),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(player.fullName,
                            style: TextStyle(
                                fontWeight:
                                    leader ? FontWeight.bold : FontWeight.w500),
                            overflow: TextOverflow.ellipsis)),
                    Text('$total',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w600)),
                  ],
                ),
              );
            }(),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  Widget _actionRow(AppLocalizations l, SessionSnapshot snap) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Wrap(
        alignment: WrapAlignment.end,
        spacing: 8,
        runSpacing: 8,
        children: [
          if (snap.scoredRoundCount > 0)
            FilledButton.tonal(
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
          FilledButton.tonal(
            onPressed: _shareResult,
            child: Text(l.shareResult),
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
    _pendingRestore = widget.restoreScores;
    _pendingPanelRestore = widget.restoreMeta;
    _restoreForScoredCount = widget.restoreForScoredCount;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _feedback().applyKeepScreenOn();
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
    final restoreMeta = (_restoreForScoredCount == null ||
            _restoreForScoredCount == snap.scoredRoundCount)
        ? _pendingPanelRestore
        : null;
    return switch (type) {
      GameType.kut => KutPanel(
          key: ValueKey('panel-${type?.name}-${snap.scoredRoundCount}'),
          players: players,
          config: config,
          l: l,
          roundIndex: snap.scoredRoundCount,
          playedMetas: snap.scoredRounds.map((r) => r.meta).toList(),
          restoreMeta: restoreMeta,
          onSave: save),
      GameType.king => KingPanel(
          key: ValueKey('panel-${type?.name}-${snap.scoredRoundCount}'),
          players: players,
          config: config,
          l: l,
          scoredRoundCount: snap.scoredRoundCount,
          playedMetas: snap.scoredRounds.map((r) => r.meta).toList(),
          restoreMeta: restoreMeta,
          onSave: save),
      GameType.batak => BatakPanel(
          key: ValueKey('panel-${type?.name}-${snap.scoredRoundCount}'),
          players: players,
          config: config,
          l: l,
          roundIndex: snap.scoredRoundCount,
          restoreMeta: restoreMeta,
          onSave: save),
      GameType.pisti => PistiPanel(
          key: ValueKey('panel-${type?.name}-${snap.scoredRoundCount}'),
          players: players,
          config: config,
          l: l,
          restoreMeta: restoreMeta,
          onSave: save),
      GameType.okey101 => Okey101Panel(
          key: ValueKey('panel-${type?.name}-${snap.scoredRoundCount}'),
          players: players,
          config: config,
          l: l,
          roundIndex: snap.scoredRoundCount,
          restoreMeta: restoreMeta,
          onSave: save),
      GameType.okeyClassic => OkeyClassicPanel(
          key: ValueKey('panel-${type?.name}-${snap.scoredRoundCount}'),
          players: players,
          config: config,
          l: l,
          roundIndex: snap.scoredRoundCount,
          restoreMeta: restoreMeta,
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
          restoreMeta: restoreMeta,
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
    final expanded = Adaptive.isExpanded(context);

    final entry = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: AdaptiveContent(
        maxWidth: expanded ? Adaptive.gridMaxWidth : Adaptive.listMaxWidth,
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
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary)),
              ),
            // Android >=840dp: iki sütun (tablo + giriş paneli 400dp).
            if (expanded)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _totalsSection(l, snap)),
                  const SizedBox(width: 20),
                  SizedBox(width: Adaptive.panelWidth, child: entry),
                ],
              )
            else ...[
              _totalsSection(l, snap),
              entry,
            ],
          ],
        ),
      ),
    );
  }
}
