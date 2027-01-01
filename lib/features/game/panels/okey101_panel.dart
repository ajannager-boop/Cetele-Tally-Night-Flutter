import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/widgets/common_widgets.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:cetele/features/okey/tile_okey_scoring.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// 101 Okey giriş paneli (§4.3). Android paneliyle aynı akış:
/// bitiren çiplerle seçilir, "bitiren yok" (deste bitti) geçerli ve
/// başlangıç seçimidir; bitiş tipi yalnız bitiren varken görünür;
/// durum varsayılanı açmadı; kalan taş + elde kalan okey (0..2 stepper)
/// yalnız açan/çift açanda görünür; kaydı engelleyen doğrulama yok.
///
/// Eski oturum fallback'i: pairsNotOpenRule yoksa multiplied (yalnız
/// açıkça flat ise düz). Meta Android formatı: finisher (yoksa anahtar
/// yok), finishType, statuses/jokerCounts/remaining id:değer.
class Okey101Panel extends StatefulWidget {
  const Okey101Panel({
    super.key,
    required this.players,
    required this.config,
    required this.l,
    required this.onSave,
    this.roundIndex = 0,
    this.restoreMeta,
  });

  final List<PlayerRecord> players;
  final Map<String, String> config;
  final AppLocalizations l;
  final void Function(Map<int, int> scores, Map<String, String> meta) onSave;
  final int roundIndex;
  final Map<String, String>? restoreMeta;

  @override
  State<Okey101Panel> createState() => _Okey101PanelState();
}

class _Okey101PanelState extends State<Okey101Panel> {
  static const _finishTypes = [
    TileOkeyScoring.finishNormal,
    TileOkeyScoring.finishOkey,
    TileOkeyScoring.finishPairs,
    TileOkeyScoring.finishPairsOkey,
    TileOkeyScoring.finishElden,
    TileOkeyScoring.finishEldenOkey,
  ];
  static const _statuses = [
    TileOkeyScoring.statusOpen,
    TileOkeyScoring.statusPairs,
    TileOkeyScoring.statusNotOpen,
    TileOkeyScoring.statusPairsNotOpen,
  ];

  int? _finisherId;

  /// Tehlikeli varsayılan yok: bitiren (ya da "Bitiren yok") ve her
  /// oyuncunun durumu açıkça seçilmeden el kaydedilemez.
  bool _finisherChosen = false;
  final Set<int> _statusChosen = {};
  String _finishType = TileOkeyScoring.finishNormal;
  final Map<int, String> _statusByPlayerId = {};
  final Map<int, int> _remainingByPlayerId = {};
  final Map<int, int> _jokerCountByPlayerId = {};

  @override
  void initState() {
    super.initState();
    for (final p in widget.players) {
      _statusByPlayerId[p.id] = TileOkeyScoring.statusNotOpen;
      _remainingByPlayerId[p.id] = 0;
      _jokerCountByPlayerId[p.id] = 0;
    }
    _applyRestore();
  }

  void _applyRestore() {
    final meta = widget.restoreMeta;
    if (meta == null) return;
    _finisherChosen = true;
    final finisher = int.tryParse(meta['finisher'] ?? '');
    if (finisher != null && widget.players.any((p) => p.id == finisher)) {
      _finisherId = finisher;
    }
    final finishType = meta['finishType'];
    if (finishType != null && _finishTypes.contains(finishType)) {
      _finishType = finishType;
    }
    void readMap(String? raw, void Function(int id, String value) apply) {
      if (raw == null || raw.isEmpty) return;
      for (final part in raw.split(',')) {
        final seg = part.split(':');
        if (seg.length != 2) continue;
        final id = int.tryParse(seg[0]);
        if (id != null && _statusByPlayerId.containsKey(id)) {
          apply(id, seg[1]);
        }
      }
    }

    readMap(meta['statuses'], (id, v) {
      if (_statuses.contains(v)) {
        _statusByPlayerId[id] = v;
        _statusChosen.add(id);
      }
    });
    readMap(meta['remaining'], (id, v) {
      final n = int.tryParse(v);
      if (n != null) _remainingByPlayerId[id] = n;
    });
    readMap(meta['jokerCounts'], (id, v) {
      final n = int.tryParse(v);
      if (n != null) _jokerCountByPlayerId[id] = n.clamp(0, 2).toInt();
    });
  }

  List<String> get _missingStatusNames => [
        for (final p in widget.players)
          if (p.id != _finisherId &&
              !(p.id == _partnerId && _partnerWritesZero) &&
              !_statusChosen.contains(p.id))
            p.fullName,
      ];

  bool get _saveEnabled => _finisherChosen && _missingStatusNames.isEmpty;

  bool get _teams =>
      widget.config['mode'] == 'teams' && widget.players.length == 4;

  int? get _partnerId {
    if (!_teams || _finisherId == null) return null;
    final ids = widget.players.map((p) => p.id).toList();
    return ids[(ids.indexOf(_finisherId!) + 2) % 4];
  }

  bool get _elden =>
      _finishType == TileOkeyScoring.finishElden ||
      _finishType == TileOkeyScoring.finishEldenOkey;

  bool get _partnerWritesZero =>
      _partnerId != null &&
      (!_elden || widget.config['eldenPartner'] == 'zero');

  Map<int, int> _computeScores() {
    final playerIds = widget.players.map((p) => p.id).toList();
    final result = TileOkeyScoring.score101(
      finisherId: _finisherId,
      finishType: _finishType,
      statusByPlayerId: _statusByPlayerId,
      remainingByPlayerId: _remainingByPlayerId,
      jokerCountByPlayerId: _jokerCountByPlayerId,
      playerIds: playerIds,
      partnerId: _partnerId,
      kafaSoft: (widget.config['kafa'] ?? 'off') == 'on',
      finisherPoints: int.tryParse(widget.config['finisherPoints'] ?? '') ??
          TileOkeyScoring.finisherPoints,
      notOpenPoints: int.tryParse(widget.config['notOpenPoints'] ?? '') ??
          TileOkeyScoring.notOpenPenalty,
      jokerLeftPoints: int.tryParse(widget.config['jokerLeftPoints'] ?? '') ??
          TileOkeyScoring.jokerLeftPenalty,
      // Anahtar yoksa multiplied (eski oturum); yalnız açık flat düz.
      pairsNotOpenFlat: widget.config['pairsNotOpenRule'] == 'flat',
      eldenPartnerZero: widget.config['eldenPartner'] == 'zero',
      deckOutRule: widget.config['deckOutRule'] ?? TileOkeyScoring.deckOutFull,
    );
    return {for (final id in playerIds) id: result[id] ?? 0};
  }

  Map<String, String> _buildMeta() => {
        if (_finisherId != null) 'finisher': _finisherId.toString(),
        'finishType': _finishType,
        'statuses': _statusByPlayerId.entries
            .map((e) => '${e.key}:${e.value}')
            .join(','),
        'jokerCounts': _jokerCountByPlayerId.entries
            .map((e) => '${e.key}:${e.value}')
            .join(','),
        'remaining': _remainingByPlayerId.entries
            .map((e) => '${e.key}:${e.value}')
            .join(','),
      };

  String _statusLabel(String status) => switch (status) {
        TileOkeyScoring.statusOpen => widget.l.okey101StatusOpen,
        TileOkeyScoring.statusPairs => widget.l.okey101StatusPairs,
        TileOkeyScoring.statusNotOpen => widget.l.okey101StatusNotopen,
        TileOkeyScoring.statusPairsNotOpen =>
          widget.l.okey101StatusPairsNotopen,
        _ => status,
      };

  String _finishTypeLabel(String type) => switch (type) {
        TileOkeyScoring.finishNormal => widget.l.okey101FinishNormal,
        TileOkeyScoring.finishOkey => widget.l.okey101FinishOkey,
        TileOkeyScoring.finishPairs => widget.l.okey101FinishPairs,
        TileOkeyScoring.finishPairsOkey => widget.l.okey101FinishPairsOkey,
        TileOkeyScoring.finishElden => widget.l.okey101FinishElden,
        TileOkeyScoring.finishEldenOkey => widget.l.okey101FinishEldenOkey,
        _ => type,
      };

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    final preview = _computeScores();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.okeyFinisherTitle,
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
              label: l.okey101NoFinisher,
              kind: BrandChipKind.player,
              selected: _finisherChosen && _finisherId == null,
              onSelected: () => setState(() {
                _finisherId = null;
                _finisherChosen = true;
              }),
            ),
            for (final p in widget.players)
              BrandChip(
                label: p.fullName,
                kind: BrandChipKind.player,
                selected: _finisherChosen && _finisherId == p.id,
                onSelected: () => setState(() {
                  _finisherId = p.id;
                  _finisherChosen = true;
                }),
              ),
          ],
        ),
        if (_finisherId != null) ...[
          const SizedBox(height: 12),
          Text(l.okey101FinishTypeTitle,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in _finishTypes)
                BrandChip(
                  label: _finishTypeLabel(t),
                  selected: _finishType == t,
                  onSelected: () => setState(() => _finishType = t),
                ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        for (final p in widget.players) _playerRow(p, preview),
        if (!_finisherChosen)
          PanelHint(l.saveSelectFinisher)
        else if (_missingStatusNames.isNotEmpty)
          PanelHint(l.okey101SelectStatuses(_missingStatusNames.join(', '))),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            icon: const Icon(Icons.check_rounded),
            onPressed: _saveEnabled
                ? () => widget.onSave(_computeScores(), _buildMeta())
                : null,
            label: Text(l.genericSaveHand),
          ),
        ),
      ],
    );
  }

  Widget _playerRow(PlayerRecord p, Map<int, int> preview) {
    final isFinisher = p.id == _finisherId;
    final isZeroPartner = p.id == _partnerId && _partnerWritesZero;
    final status = _statusByPlayerId[p.id]!;
    final showRemaining = !isFinisher &&
        !isZeroPartner &&
        (status == TileOkeyScoring.statusOpen ||
            status == TileOkeyScoring.statusPairs);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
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
              Text(
                  _finisherChosen &&
                          (isFinisher ||
                              isZeroPartner ||
                              _statusChosen.contains(p.id))
                      ? '${preview[p.id] ?? 0}'
                      : '—',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          if (isZeroPartner) ...[
            const SizedBox(height: 6),
            Text(widget.l.okey101PartnerZero,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600)),
          ],
          if (!isFinisher && !isZeroPartner) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in _statuses)
                  BrandChip(
                    label: _statusLabel(s),
                    kind: BrandChipKind.player,
                    selected: _statusChosen.contains(p.id) && status == s,
                    onSelected: () => setState(() {
                      _statusByPlayerId[p.id] = s;
                      _statusChosen.add(p.id);
                    }),
                  ),
              ],
            ),
          ],
          if (showRemaining) ...[
            const SizedBox(height: 6),
            TextFormField(
              key: ValueKey('okey101-remaining-${p.id}'),
              initialValue: '${_remainingByPlayerId[p.id] ?? 0}',
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(4),
              ],
              decoration:
                  InputDecoration(labelText: widget.l.okey101RemainingLabel),
              onChanged: (value) => setState(
                  () => _remainingByPlayerId[p.id] = int.tryParse(value) ?? 0),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(widget.l.okey101JokerLeft)),
                IntStepper(
                  value: _jokerCountByPlayerId[p.id] ?? 0,
                  min: 0,
                  max: 2,
                  onChanged: (v) =>
                      setState(() => _jokerCountByPlayerId[p.id] = v),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
