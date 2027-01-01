import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/widgets/common_widgets.dart';
import 'package:cetele/features/batak/batak_engine.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Batak giriş paneli (§4.5). Android BatakPanel ile aynı akış:
/// mod config'ten gelir (el ortasında değiştirilemez), ihaleci/ihale/koz
/// çiplerle seçilir, sözlü koz maçada her oyuncu kendi sözünü verir,
/// canlı önizleme oyuncu başına skoru gösterir.
///
/// Kablolama (D1): eşli mod `scoreTeamsHand`, sözlü koz maça
/// `scoreKozMacaSozlu` çağırır. Eski oturum fallback'leri: zeroMode
/// yoksa fixed, kozOver yoksa kapalı, teamDefenderScoring yoksa bireysel,
/// zeroPenalty/kozSoz yoksa açık.
class BatakPanel extends StatefulWidget {
  const BatakPanel({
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
  State<BatakPanel> createState() => _BatakPanelState();
}

class _BatakPanelState extends State<BatakPanel> {
  static const _suits = ['spades', 'hearts', 'diamonds', 'clubs'];

  late final String _mode;
  int? _bidderId;
  late int _bid;
  String _trump = 'spades';
  final Map<int, int> _hands = {};
  final Map<int, int> _contracts = {};

  bool get _isTeams => _mode == BatakEngine.modeTeams;
  bool get _isKozMaca => _mode == BatakEngine.modeKozMaca;
  bool get _kozSoz => (widget.config['kozSoz'] ?? 'on') == 'on';
  bool get _kozOver => (widget.config['kozOver'] ?? 'off') == 'on';
  String get _profile => widget.config['profile'] ?? BatakEngine.profileElKadar;
  bool get _zeroPenalty => (widget.config['zeroPenalty'] ?? 'on') == 'on';
  String get _zeroMode => widget.config['zeroMode'] ?? BatakEngine.zeroFixed;
  bool get _defenderTeamTotal => widget.config['teamDefenderScoring'] == 'team';
  int? get _othersPerTrick =>
      int.tryParse(widget.config['othersPerTrick'] ?? '');
  int? get _zeroFixedPoints =>
      int.tryParse(widget.config['zeroFixedPoints'] ?? '');

  @override
  void initState() {
    super.initState();
    _mode = widget.config['mode'] ?? BatakEngine.modeAuction;
    _bid = _isTeams ? 90 : 70;
    for (final p in widget.players) {
      _hands[p.id] = 0;
      _contracts[p.id] = 3;
    }
    _applyRestore();
    final options = BatakEngine.bidOptions(_mode);
    if (!options.contains(_bid)) _bid = options.first;
  }

  void _applyRestore() {
    final meta = widget.restoreMeta;
    if (meta == null) return;
    _bidderId = int.tryParse(meta['bidder'] ?? '');
    if (_bidderId != null && !widget.players.any((p) => p.id == _bidderId)) {
      _bidderId = null;
    }
    final bid = int.tryParse(meta['bid'] ?? '');
    if (bid != null) _bid = bid;
    final trump = meta['trump'];
    if (trump != null && _suits.contains(trump)) _trump = trump;
    void readMap(String? raw, Map<int, int> into) {
      if (raw == null || raw.isEmpty) return;
      for (final part in raw.split(',')) {
        final seg = part.split(':');
        if (seg.length != 2) continue;
        final id = int.tryParse(seg[0]);
        final v = int.tryParse(seg[1]);
        if (id != null && v != null && into.containsKey(id)) into[id] = v;
      }
    }

    readMap(meta['hands'], _hands);
    readMap(meta['contracts'], _contracts);
  }

  int get _expected => BatakEngine.expectedHandTotal(_mode);
  bool get _totalValid => BatakEngine.handTotalIsValid(_mode, _hands);
  bool get _saveEnabled => _totalValid && (_isKozMaca || _bidderId != null);

  Map<int, int> _preview() {
    if (_isKozMaca) {
      if (_kozSoz) {
        return BatakEngine.scoreKozMacaSozlu(_hands, _contracts,
            overPenalty: _kozOver);
      }
      return BatakEngine.scoreHand(
        mode: _mode,
        profile: _profile,
        bidderId: null,
        bidPoints: _bid,
        tricksByPlayerId: _hands,
        zeroPenaltyEnabled: _zeroPenalty,
        zeroMode: _zeroMode,
        othersPerTrick: _othersPerTrick,
        zeroFixedPoints: _zeroFixedPoints,
      );
    }
    if (_bidderId == null) {
      // İhaleci seçilmeden ham el sayısı gösterilir (Android ile aynı).
      return Map.of(_hands);
    }
    if (_isTeams) {
      return BatakEngine.scoreTeamsHand(
        profile: _profile,
        bidderId: _bidderId!,
        bidPoints: _bid,
        tricksByPlayerId: _hands,
        seatOrder: widget.players.map((p) => p.id).toList(),
        zeroPenaltyEnabled: _zeroPenalty,
        zeroMode: _zeroMode,
        defenderTeamTotal: _defenderTeamTotal,
        othersPerTrick: _othersPerTrick,
        zeroFixedPoints: _zeroFixedPoints,
      );
    }
    return BatakEngine.scoreHand(
      mode: _mode,
      profile: _profile,
      bidderId: _bidderId,
      bidPoints: _bid,
      tricksByPlayerId: _hands,
      zeroPenaltyEnabled: _zeroPenalty,
      zeroMode: _zeroMode,
      othersPerTrick: _othersPerTrick,
      zeroFixedPoints: _zeroFixedPoints,
    );
  }

  Map<String, String> _meta() => {
        'mode': _mode,
        'trump': _isKozMaca ? 'spades' : _trump,
        if (_isTeams) 'teams': '1',
        if (_bidderId != null) 'bidder': _bidderId.toString(),
        if (_isKozMaca && _kozSoz) ...{
          'contracts':
              _contracts.entries.map((e) => '${e.key}:${e.value}').join(','),
          'kozSoz': '1',
          if (_kozOver) 'kozOver': '1',
        },
        'bid': _bid.toString(),
        'hands': _hands.entries.map((e) => '${e.key}:${e.value}').join(','),
      };

  bool get _bidMade {
    if (_bidderId == null) return false;
    if (_isTeams) {
      final ids = widget.players.map((p) => p.id).toList();
      final seat = ids.indexOf(_bidderId!);
      if (seat < 0 || ids.length != 4) return false;
      final teamEl =
          (_hands[_bidderId] ?? 0) + (_hands[ids[(seat + 2) % 4]] ?? 0);
      return teamEl >= _bid ~/ 10;
    }
    return (_hands[_bidderId] ?? 0) >= _bid ~/ 10;
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    final preview = _preview();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!_isKozMaca) ...[
          Text(l.batakBidderTitle,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final p in widget.players)
                BrandChip(
                  label: p.fullName,
                  kind: BrandChipKind.player,
                  selected: _bidderId == p.id,
                  onSelected: () => setState(() => _bidderId = p.id),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(l.batakBidTitle,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          // Tüm ihale seçenekleri görünür (yatay kaydırma gizlemez).
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final b in BatakEngine.bidOptions(_mode))
                BrandChip(
                  label: '$b',
                  kind: BrandChipKind.player,
                  selected: _bid == b,
                  onSelected: () => setState(() => _bid = b),
                ),
            ],
          ),
          if (_isTeams && _bidderId != null) ...[
            const SizedBox(height: 12),
            Text(
              l.batakTeamsPartnerHint(widget
                  .players[
                      (widget.players.indexWhere((p) => p.id == _bidderId) +
                              2) %
                          widget.players.length]
                  .fullName),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ],
        ],
        if (_isKozMaca && _kozSoz) ...[
          Text(l.batakContractTitle,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          for (final p in widget.players)
            _stepperRow(
              p,
              _contracts[p.id] ?? 3,
              1,
              13,
              (v) => setState(() => _contracts[p.id] = v),
            ),
          Text(l.batakKozSozNote,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant)),
          const SizedBox(height: 12),
        ],
        if (!_isKozMaca) ...[
          Text(l.batakTrumpTitle,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in _suits)
                BrandChip(
                  label: _suitLabel(l, s),
                  selected: _trump == s,
                  onSelected: () => setState(() => _trump = s),
                ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        Text(l.batakHandsTitle,
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        for (final p in widget.players)
          _stepperRow(
            p,
            _hands[p.id] ?? 0,
            0,
            _expected,
            (v) => setState(() => _hands[p.id] = v),
          ),
        if (!_totalValid)
          Text(
              l.kingCountsExpected(
                  _expected, _hands.values.fold(0, (a, b) => a + b)),
              style: TextStyle(color: Theme.of(context).colorScheme.error)),
        const SizedBox(height: 12),
        BrandCard(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.batakPreviewTitle,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              // El girilmeden "İhale battı -8" gibi yanıltıcı önizleme yok.
              if (_hands.values.every((v) => v == 0)) ...[
                const SizedBox(height: 4),
                Text(l.batakEnterHands,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant)),
              ] else ...[
                if (!_isKozMaca && _bidderId != null) ...[
                  const SizedBox(height: 4),
                  Text(_bidMade ? l.batakMade : l.batakFailed,
                      style: TextStyle(
                          color: _bidMade
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.error)),
                ],
                for (final p in widget.players) ...[
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                          child: Text(p.fullName,
                              maxLines: 1, overflow: TextOverflow.ellipsis)),
                      Text('${preview[p.id] ?? 0}',
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (!_isKozMaca && _bidderId == null) PanelHint(l.batakSelectBidder),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            icon: const Icon(Icons.check_rounded),
            onPressed:
                _saveEnabled ? () => widget.onSave(_preview(), _meta()) : null,
            label: Text(l.genericSaveHand),
          ),
        ),
      ],
    );
  }

  Widget _stepperRow(PlayerRecord p, int value, int min, int max,
          ValueChanged<int> onChanged) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            PlayerAvatar(
                label: p.initials, colorIndex: p.colorIndex, radius: 18),
            const SizedBox(width: 8),
            Expanded(
                child: Text(p.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w500))),
            const SizedBox(width: 8),
            IntStepper(value: value, min: min, max: max, onChanged: onChanged),
          ],
        ),
      );

  String _suitLabel(AppLocalizations l, String s) => switch (s) {
        'spades' => l.suitSpades,
        'hearts' => l.suitHearts,
        'diamonds' => l.suitDiamonds,
        _ => l.suitClubs,
      };
}
