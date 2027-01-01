import 'package:flutter/services.dart';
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
import '../sharing/sharing_widgets.dart';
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

  /// El kaydedilince yeni elin başına dönülür (ceza/bölüm ortasında
  /// kalınmaz).
  final ScrollController _scrollController = ScrollController();
  bool _firstLoad = true;

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.animateTo(0,
          duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    });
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
      final emptyNames = <String>[];
      for (final p in snapshot.playersSeatOrder) {
        final raw = _controllerFor(p.id).text.trim();
        if (raw.isEmpty) emptyNames.add(p.fullName);
        final v = raw.isEmpty ? 0 : int.tryParse(raw);
        if (v == null || v.abs() > 1000000) {
          if (!mounted) return;
          showBrandSnackBar(context, l10n.saveInvalid);
          return;
        }
        scores[p.id] = v;
      }
      // Boş puan sessizce 0-0 el olmaz: açık onay istenir.
      if (emptyNames.isNotEmpty) {
        if (!mounted) return;
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(l10n.customEmptyScoresTitle),
            content: Text(l10n.customEmptyScoresBody(emptyNames.join(', '))),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: Text(l10n.commonCancel)),
              FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: Text(l10n.customEmptyScoresConfirm)),
            ],
          ),
        );
        if (confirmed != true) return;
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
    try {
      await _commitRoundInner(scores, meta);
    } catch (_) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      showBrandSnackBar(context, l10n.genericSaveFailed);
      await _refresh();
    }
  }

  Future<void> _commitRoundInner(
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
    // Küt konuşan bonusu ayrı kalemdir (speaker_bonus); undo silinir.
    final extraPenalties =
        <({int sessionPlayerId, String typeKey, String label, int points})>[];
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
        extraPenalties.add((
          sessionPlayerId: memberId,
          typeKey: 'speaker_bonus',
          label: 'speaker_bonus',
          points: bonus,
        ));
      }
    }
    // El kaydı atomik: tur+skorlar+bonus+config tek transaction.
    await _repo.commitHand(
      sessionId: widget.sessionId,
      roundIndex: roundIndex,
      meta: meta,
      sessionPlayerIdByPlayerId: snapshot.sessionPlayerIdByPlayerId,
      scoresByPlayerId: scores,
      writeScores: !ignoreKingHand,
      extraPenalties: extraPenalties,
      configUpdate: finishKingMade
          ? {
              ...snapshot.config,
              GameDefinitions.keyKingMadeWinner: kingMakerId.toString(),
            }
          : null,
    );
    await _feedback().scoreSaved();
    ref.invalidate(sessionSnapshotProvider(widget.sessionId));
    final fresh = await _repo.loadSnapshot(widget.sessionId);
    if (fresh == null) return;
    // Özel oyun formu yeni ele boş başlar (eski skorlar kalmaz).
    if (mounted) setState(() => _syncForm(fresh));
    final finished = finishKingMade || _shouldFinish(fresh);
    if (finished) {
      await _repo.finishSession(widget.sessionId);
      await _feedback().gameFinished();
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
        final action = await showKutRoundResult(
          context,
          players: players,
          taskKey: meta['task'] ?? '',
          roundIndex: roundIndex,
          totalRounds: totalRounds,
          roundScores: scores,
          penaltyByPlayerId: penaltyByPlayerId,
          speakerBonusByPlayerId: bonusByPlayerId,
          totalsByPlayerId: totals,
          onShare: (shareContext) => showScoreShareDialog(
            shareContext,
            type: GameType.kut,
            config: fresh.config,
            players: players,
            totals: totals,
            fallbackText:
                '${l10n.totals}: ${players.map((p) => '${p.fullName} ${totals[p.id] ?? 0}').join(', ')}',
          ),
        );
        if (!mounted) return;
        _scrollToTop();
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
    _scrollToTop();
    showBrandSnackBar(
      context,
      l10n.genericHandSaved,
      duration: const Duration(seconds: 4),
      actionLabel: l10n.genericUndoSavedHand,
      onAction: () => _undoLatest(roundIndex),
    );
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
        // Skorlar da geri yüklenir (panel meta 'scores' alanı).
        _pendingRestore = Map<int, int>.from(latest.scoresByPlayerId);
        _pendingPanelRestore = {
          ...latest.meta,
          'scores': latest.scoresByPlayerId.entries
              .map((e) => '${e.key}:${e.value}')
              .join(','),
        };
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
    final targetReached =
        GameDefinitions.targetReached(type, config, totals, seatPlayerIds: ids);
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
      try {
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
      } catch (_) {
        if (mounted) {
          showBrandSnackBar(
              context, AppLocalizations.of(context)!.genericSaveFailed);
        }
      }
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
              child: Text(l.commonCancel)),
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

  /// Aktif oyundan çıkış onayı (Android BackHandler; tüm oyunlar).
  Future<void> _confirmExit(AppLocalizations l10n) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.kutExitTitle),
        content: Text(l10n.kutExitConfirm),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.commonCancel)),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.kutExit)),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  /// Şimdi bitir (onaylı).
  Future<void> _manualFinish() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.genericFinishNow),
        content: Text(l10n.genericFinishConfirmMessage),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.commonCancel)),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.commonOk)),
        ],
      ),
    );
    if (confirmed != true) return;
    if (_guard.isBusy) return;
    await _guard.run(() async {
      await _repo.finishSession(widget.sessionId);
      await _feedback().gameFinished();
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
        'el' => l.kingSectionEl,
        'kupa' => l.kingSectionKupa,
        'erkek' => l.kingSectionErkek,
        'kiz' => l.kingSectionKiz,
        'rifki' => l.kingSectionRifki,
        'soniki' => l.kingSectionSoniki,
        _ => l.kingSectionKoz,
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
      padding: const EdgeInsets.only(bottom: 4),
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
    // Android CustomScorePanel: açık zeminde satır, kart yok.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            PlayerAvatar(
                label: p.initials, colorIndex: p.colorIndex, radius: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(p.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w500)),
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 110,
              child: TextFormField(
                key: ValueKey('score-${p.id}-$_formForRound'),
                restorationId: 'score-${widget.sessionId}-${p.id}',
                controller: c,
                keyboardType:
                    const TextInputType.numberWithOptions(signed: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^-?\d*')),
                ],
                autovalidateMode: AutovalidateMode.onUserInteraction,
                decoration: InputDecoration(
                  labelText: l.genericScoreHint,
                  isDense: true,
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
          ],
        ),
        if (quick.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final pen in quick)
                BrandChip(
                  label: '${pen.label} (${pen.points})',
                  selected: false,
                  kind: BrandChipKind.player,
                  onSelected: () => setState(() =>
                      c.text = '${(int.tryParse(c.text) ?? 0) + pen.points}'),
                ),
            ],
          ),
        ],
      ],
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

  /// Küt panelinde gösterilecek bu elin ceza çipleri.
  List<String> _currentPenaltyChips(AppLocalizations l, SessionSnapshot snap) {
    final currentRound = snap.rounds
        .where((r) => r.roundIndex == snap.scoredRoundCount + 1)
        .lastOrNull;
    if (currentRound == null) return const [];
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

    return [
      for (final penalty in currentRound.penalties)
        '${ownerName(penalty.sessionPlayerId)}: '
            '${l.kutPenaltyChipFormat(penalty.points)}',
    ];
  }

  /// Android Küt ceza akışı: "Ceza kime?" diyaloğu, oyuncu seçilince
  /// işler cezası eklenir (meta korunur).
  Future<void> _showKutPenaltyDialog(
      AppLocalizations l, SessionSnapshot snap) async {
    final presets = GameDefinitions.penaltyPresets(GameType.kut, snap.config);
    if (presets.isEmpty) return;
    final preset = presets.first;
    final player = await showDialog<PlayerRecord>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.kutAddPenaltyTo),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('${l.kutPenaltyIsler} · '
                '${l.kutPenaltyPointsFormat(preset.points)}'),
            const SizedBox(height: 12),
            for (final p in snap.playersSeatOrder)
              ListTile(
                leading:
                    PlayerAvatar(label: p.initials, colorIndex: p.colorIndex),
                title: Text(p.fullName),
                onTap: () => Navigator.pop(dialogContext, p),
              ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l.commonCancel)),
        ],
      ),
    );
    if (player != null) await _addPenalty(player, preset);
  }

  /// El içi cezalar (Android PenaltiesSection): oyuncu satırında preset
  /// çipleri (dokununca o oyuncuya eklenir), altında bu elin cezaları
  /// oyuncu/etiket/puan ile ve silme butonuyla listelenir.
  Widget _penaltyPanel(AppLocalizations l, SessionSnapshot snap) {
    final type = GameType.fromStorageKey(snap.session.gameType);
    if (type == null) return const SizedBox.shrink();
    final presets = GameDefinitions.penaltyPresets(type, snap.config);
    if (presets.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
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
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.genericPenaltyTitle,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (type != GameType.kut)
            for (final player in snap.playersSeatOrder) ...[
              // İsim kendi satırında, ceza çipleri tam genişlikte altında:
              // hangi çipin kime ait olduğu belli, sağ yarı boş kalmaz.
              Row(children: [
                PlayerAvatar(
                    label: player.initials,
                    colorIndex: player.colorIndex,
                    radius: 14),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(player.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
              ]),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final preset in presets)
                    BrandChip(
                      label: '${_presetLabel(l, preset)} (${preset.points})',
                      selected: false,
                      kind: BrandChipKind.penalty,
                      onSelected: () => _addPenalty(player, preset),
                    ),
                ],
              ),
              const SizedBox(height: 12),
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
                    icon: const Icon(Icons.close_rounded),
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
        for (final entry in GameDefinitions.teamScores(type, config,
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

  /// Toplam Puanlar (Android totalsBlock): tek kart içinde koltuk
  /// sırasında satırlar, tek harf avatar, sıra rozeti yok. Eşlide
  /// takım toplamları kartın üstünde tek satır. Gösterilen toplam
  /// başlangıç ofsetini içerir; eşli takım ofseti yalnız Klasik
  /// eşli takım hesabında eklenir (Android teamOffset).
  Widget _totalsSection(AppLocalizations l, SessionSnapshot snap) {
    final type = GameType.fromStorageKey(snap.session.gameType);
    if (type == null) return const SizedBox.shrink();
    final config = snap.config;
    final players = snap.playersSeatOrder;
    if (players.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final displayed =
        GameDefinitions.displayedTotals(type, config, snap.totalsByPlayerId);
    final teams = GameDefinitions.isTeams(type, config) && players.length == 4;
    final teamTotals = teams
        ? GameDefinitions.teamScores(type, config,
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
      padding: const EdgeInsets.only(bottom: 12),
      child: BrandCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.totalsTitle,
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            if (teams) ...[
              const SizedBox(height: 8),
              Wrap(spacing: 12, runSpacing: 4, children: [
                Text('${l.teamLabel(1)}: ${teamTotals[0] ?? 0}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('${l.teamLabel(2)}: ${teamTotals[1] ?? 0}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ]),
            ],
            const SizedBox(height: 8),
            // İki sütun ızgara: kartın sağ yarısı boş kalmaz, isim-puan
            // yan yana okunur. Dar alanda tek sütuna düşer.
            LayoutBuilder(builder: (context, constraints) {
              final twoCols =
                  players.length >= 3 && constraints.maxWidth >= 340;
              final itemWidth = twoCols
                  ? (constraints.maxWidth - 16) / 2
                  : constraints.maxWidth;
              return Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  for (final player in players)
                    SizedBox(
                      width: itemWidth,
                      child: Row(children: [
                        PlayerAvatar(
                            label: player.initials.characters.first,
                            colorIndex: player.colorIndex,
                            radius: 16),
                        const SizedBox(width: 8),
                        Expanded(
                            child: Text(player.fullName,
                                maxLines: 1, overflow: TextOverflow.ellipsis)),
                        Text('${displayed[player.id] ?? 0}',
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600)),
                      ]),
                    ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  /// Oynanan eller (son el üstte): ekranın altındaki boşluğu doldurur,
  /// oyuncu el el ne yazıldığını görmeden geri almak zorunda kalmaz.
  Widget _handHistorySection(AppLocalizations l, SessionSnapshot snap) {
    final rounds = [...snap.scoredRounds]
      ..sort((a, b) => b.roundIndex.compareTo(a.roundIndex));
    if (rounds.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final memberToPlayer = {
      for (final e in snap.sessionPlayerIdByPlayerId.entries) e.value: e.key,
    };
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 16),
      child: BrandCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.handHistoryTitle,
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            for (final round in rounds) ...[
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 64,
                    child: Text(l.genericHandFormat(round.roundIndex),
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700)),
                  ),
                  Expanded(
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        for (final player in snap.playersSeatOrder)
                          Text(
                            '${player.fullName}: '
                            '${(round.scoresByPlayerId[player.id] ?? 0) + round.penalties.where((pen) => memberToPlayer[pen.sessionPlayerId] == player.id).fold(0, (sum, pen) => sum + pen.points)}',
                            style: theme.textTheme.bodyMedium,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _actionRow(AppLocalizations l, SessionSnapshot snap) {
    // Android: Geri Al + Skoru Paylaş yan yana, Oyunu Bitir tam genişlik.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: snap.scoredRoundCount > 0
                      ? () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text(l.commonUndo),
                              content: Text(l.undoConfirmMessage),
                              actions: [
                                TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, false),
                                    child: Text(l.commonCancel)),
                                TextButton(
                                    onPressed: () =>
                                        Navigator.pop(context, true),
                                    child: Text(l.commonOk)),
                              ],
                            ),
                          );
                          if (confirmed == true) _undoLatest();
                        }
                      : null,
                  child: Text(l.genericUndoSavedHand),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _shareResult,
                  icon: const Icon(Icons.share_rounded),
                  label: Text(l.shareScoreTitle),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: _manualFinish,
            child: Text(l.genericFinishNow),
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
    final title = type == null
        ? l10n.gameNameCustom
        : type == GameType.custom && (snap.config['name']?.isNotEmpty ?? false)
            ? snap.config['name']!
            : _gameName(l10n, type);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit(l10n);
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: BrandAppBar(
          title: title,
          backTooltip: l10n.commonBack,
          onBack: () => _confirmExit(l10n),
        ),
        body: BrandBackground(
          child: SafeArea(
              minimum: const EdgeInsets.only(top: 64),
              child: _buildBody(snap, l10n)),
        ),
      ),
    );
  }

  Widget _stateScaffold(AppLocalizations l, Widget body) => Scaffold(
        extendBodyBehindAppBar: true,
        appBar: BrandAppBar(title: l.homeTitle, backTooltip: l.commonBack),
        body: BrandBackground(
            child:
                SafeArea(minimum: const EdgeInsets.only(top: 64), child: body)),
      );

  Widget _loadingBody(AppLocalizations l) =>
      _stateScaffold(l, const BrandLoading());

  Widget _errorBody(AppLocalizations l) => _stateScaffold(
        l,
        Center(
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(l.loadingError),
          const SizedBox(height: 16),
          TextButton(
              onPressed: () {
                ref.invalidate(sessionSnapshotProvider(widget.sessionId));
                _refresh();
              },
              child: Text(l.feedbackRetry))
        ])),
      );

  Widget _notFoundBody(AppLocalizations l) => _stateScaffold(
        l,
        Center(
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(l.gameNotFound),
          const SizedBox(height: 16),
          TextButton(
              onPressed: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
              child: Text(l.goHome))
        ])),
      );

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
          totalsByPlayerId: snap.totalsByPlayerId,
          currentPenalties: _currentPenaltyChips(l, snap),
          onAddPenalty: () => _showKutPenaltyDialog(l, snap),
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
        // Android: özel oyunda kaydet aksiyonlardan önce.
        if (!hasPanel)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                    onPressed: _saveRound,
                    icon: const Icon(Icons.check_rounded),
                    label: Text(l.genericSaveHand))),
          ),
        _actionRow(l, snap),
      ],
    );

    final expected = type == GameType.kut
        ? kutAllTaskKeys(config).length
        : (type == null ? 0 : GameDefinitions.expectedRounds(type, config));
    final handTitle = expected > 0
        ? l.genericHandOfFormat(snap.scoredRoundCount + 1, expected)
        : l.genericHandFormat(snap.scoredRoundCount + 1);

    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      child: AdaptiveContent(
        maxWidth: expanded ? Adaptive.gridMaxWidth : Adaptive.listMaxWidth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Android HandHeader: "El X / Y" solda, serif headlineSmall.
            // Küt'te panel hapı turu zaten gösterir; tekrar yok.
            if (type != GameType.kut) ...[
              Text(handTitle,
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
            ],
            _buildGameHeader(l, snap),
            if (leaderLine != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(leaderLine,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary)),
              ),
            OwnerSharingCard(snapshot: snap),
            // Android >=840dp: iki sütun (tablo + giriş paneli 400dp).
            if (expanded)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(children: [
                      _totalsSection(l, snap),
                      _handHistorySection(l, snap),
                    ]),
                  ),
                  const SizedBox(width: 16),
                  SizedBox(width: Adaptive.panelWidth, child: entry),
                ],
              )
            else ...[
              _totalsSection(l, snap),
              entry,
              _handHistorySection(l, snap),
            ],
          ],
        ),
      ),
    );
  }
}
