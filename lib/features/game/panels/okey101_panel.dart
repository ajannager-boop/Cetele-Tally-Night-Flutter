import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/widgets/common_widgets.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:cetele/features/okey/tile_okey_scoring.dart';
import 'package:material_ui/material_ui.dart';

/// 101 Okey giriş paneli (§4.3 + §5 Giriş panelleri).
///
/// Reuse: `TileOkeyScoring.score101` for scoring. Giriş: bitiren + bitiş tipi,
/// oyuncu başına açılış durumu ve kalan taş; joker bırakanlar işaretlenir.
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

  int? _finisherId;
  String _finishType = TileOkeyScoring.finishNormal;
  final Map<int, String> _statusByPlayerId = {};
  final Map<int, int> _remainingByPlayerId = {};
  final Set<int> _jokerLeftIds = {};

  @override
  void initState() {
    super.initState();
    for (final p in widget.players) {
      _statusByPlayerId[p.id] = TileOkeyScoring.statusOpen;
      _remainingByPlayerId[p.id] = 0;
    }
    _applyRestore();
  }

  /// Undo sonrası dolu form (§5): geri alınan elin meta'sı geri yüklenir.
  void _applyRestore() {
    final meta = widget.restoreMeta;
    if (meta == null) return;
    final finisher = int.tryParse(meta['finisherId'] ?? '');
    if (finisher != null &&
        widget.players.any((p) => p.id == finisher)) {
      _finisherId = finisher;
    }
    final finishType = meta['finishType'];
    if (finishType != null &&
        _finishTypes.contains(finishType)) {
      _finishType = finishType;
    }
    final statuses = meta['statuses'];
    if (statuses != null && statuses.isNotEmpty) {
      for (final part in statuses.split(',')) {
        final seg = part.split(':');
        if (seg.length != 2) continue;
        final id = int.tryParse(seg[0]);
        if (id != null && _statusByPlayerId.containsKey(id)) {
          _statusByPlayerId[id] = seg[1];
        }
      }
    }
    final remaining = meta['remaining'];
    if (remaining != null && remaining.isNotEmpty) {
      for (final part in remaining.split(',')) {
        final seg = part.split(':');
        if (seg.length != 2) continue;
        final id = int.tryParse(seg[0]);
        final value = int.tryParse(seg[1]);
        if (id != null && value != null) {
          _remainingByPlayerId[id] = value;
        }
      }
    }
    final jokers = meta['jokerCounts'];
    if (jokers != null && jokers.isNotEmpty) {
      for (final part in jokers.split(',')) {
        final id = int.tryParse(part);
        if (id != null) _jokerLeftIds.add(id);
      }
    }
  }

  bool get _saveEnabled =>
      _finisherId != null &&
      _finisherId! >= 0 &&
      _statusByPlayerId.length == widget.players.length;

  Map<int, int> _computeScores() {
    if (_finisherId == null || _finisherId! < 0) {
      return {for (final p in widget.players) p.id: 0};
    }
    final playerIds = widget.players.map((p) => p.id).toList();
    final teams = widget.config['mode'] == 'teams' && playerIds.length == 4;
    final partnerId = teams
        ? playerIds[(playerIds.indexOf(_finisherId!) + 2) % 4]
        : null;
    final result = TileOkeyScoring.score101(
      finisherId: _finisherId,
      finishType: _finishType,
      statusByPlayerId: _statusByPlayerId,
      remainingByPlayerId: _remainingByPlayerId,
      jokerLeftIds: _jokerLeftIds,
      playerIds: playerIds,
      partnerId: partnerId,
      kafaSoft: (widget.config['kafa'] ?? 'off') == 'on',
      finisherPoints: int.tryParse(widget.config['finisherPoints'] ?? '') ??
          TileOkeyScoring.finisherPoints,
      notOpenPoints: int.tryParse(widget.config['notOpenPoints'] ?? '') ??
          TileOkeyScoring.notOpenPenalty,
      jokerLeftPoints: int.tryParse(widget.config['jokerLeftPoints'] ?? '') ??
          TileOkeyScoring.jokerLeftPenalty,
      pairsNotOpenFlat: (widget.config['pairsNotOpenRule'] ?? 'flat') == 'flat',
      eldenPartnerZero:
          (widget.config['eldenPartner'] ?? 'penalty') == 'zero',
      deckOutRule: widget.config['deckOutRule'] ?? TileOkeyScoring.deckOutFull,
    );
    return {for (final id in playerIds) id: result[id] ?? 0};
  }

  Map<String, String> _buildMeta() => {
        'finisherId': _finisherId?.toString() ?? '',
        'finishType': _finishType,
        'statuses': _statusByPlayerId.entries
            .map((e) => '${e.key}:${e.value}')
            .join(','),
        'remaining': _remainingByPlayerId.entries
            .map((e) => '${e.key}:${e.value}')
            .join(','),
        'jokerCounts': _jokerLeftIds.join(','),
      };

  String _statusLabel(String status) => switch (status) {
        TileOkeyScoring.statusOpen => 'Açtı',
        TileOkeyScoring.statusPairs => 'Çift',
        TileOkeyScoring.statusNotOpen => 'Açmadı',
        TileOkeyScoring.statusPairsNotOpen => 'Çift açmadı',
        _ => status,
      };

  String _finishTypeLabel(String type) => switch (type) {
        TileOkeyScoring.finishNormal => 'Normal',
        TileOkeyScoring.finishOkey => 'Okey',
        TileOkeyScoring.finishPairs => 'Çift',
        TileOkeyScoring.finishPairsOkey => 'Çift okey',
        TileOkeyScoring.finishElden => 'Elden',
        TileOkeyScoring.finishEldenOkey => 'Elden okey',
        _ => type,
      };

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    return BrandCard(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<int?>(
              key: ValueKey('okey101-finisher-$_finisherId'),
              initialValue: _finisherId,
              decoration: InputDecoration(labelText: l.bidder),
              items: [
                const DropdownMenuItem<int?>(value: null, child: Text('-')),
                ...widget.players.map((p) => DropdownMenuItem<int?>(
                    value: p.id, child: Text(p.fullName))),
              ],
              onChanged: (v) => setState(() => _finisherId = v),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              key: ValueKey('okey101-finish-$_finishType'),
              initialValue: _finishType,
              decoration: const InputDecoration(labelText: 'Bitiş tipi'),
              items: _finishTypes
                  .map((t) => DropdownMenuItem<String>(
                      value: t, child: Text(_finishTypeLabel(t))))
                  .toList(),
              onChanged: (v) => setState(() => _finishType = v ?? _finishType),
            ),
            const SizedBox(height: 8),
            ...widget.players.map((p) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      PlayerAvatar(
                          label: p.initials, colorIndex: p.colorIndex),
                      const SizedBox(width: 10),
                      Expanded(child: Text(p.fullName)),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 150,
                        child: DropdownButtonFormField<String>(
                          key: ValueKey('okey101-status-${p.id}'),
                          initialValue: _statusByPlayerId[p.id],
                          decoration:
                              const InputDecoration(isDense: true),
                          items: [
                            TileOkeyScoring.statusOpen,
                            TileOkeyScoring.statusPairs,
                            TileOkeyScoring.statusNotOpen,
                            TileOkeyScoring.statusPairsNotOpen,
                          ]
                              .map((s) => DropdownMenuItem<String>(
                                  value: s, child: Text(_statusLabel(s))))
                              .toList(),
                          onChanged: (v) => setState(() =>
                              _statusByPlayerId[p.id] =
                                  v ?? TileOkeyScoring.statusOpen),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 90,
                        child: IntStepper(
                          value: _remainingByPlayerId[p.id] ?? 0,
                          min: 0,
                          max: TileOkeyScoring.maxRemaining,
                          onChanged: (v) =>
                              setState(() => _remainingByPlayerId[p.id] = v),
                        ),
                      ),
                      Checkbox(
                        value: _jokerLeftIds.contains(p.id),
                        onChanged: (v) => setState(() {
                          if (v ?? false) {
                            _jokerLeftIds.add(p.id);
                          } else {
                            _jokerLeftIds.remove(p.id);
                          }
                        }),
                      ),
                    ],
                  ),
                )),
            const Divider(),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _saveEnabled
                    ? () => widget.onSave(_computeScores(), _buildMeta())
                    : null,
                child: Text(l.saveRound),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
