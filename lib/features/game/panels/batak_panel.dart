import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/widgets/common_widgets.dart';
import 'package:cetele/features/batak/batak_engine.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Batak game-specific entry panel (§4.5 + §5 Giriş panelleri).
///
/// Reuse: `BatakEngine.scoreHand` for scoring; `handTotalIsValid` for
/// the strict total check. Batak total/Pişti validation is NOT relaxed
/// (Paket 8 rule: keep validations strict).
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
  static const defaultMode = BatakEngine.modeAuction;
  static const _suits = ['spades', 'hearts', 'diamonds', 'clubs'];

  String get mode => _mode;
  String _mode = defaultMode;
  int? _bidderId;
  int _bid = 40;
  String _trump = defaultTrump;
  int _soz = defaultSoz;
  final Map<int, int> _hands = {};

  static const defaultTrump = 'spades';
  static const defaultSoz = 3;

  static int defaultBidFor(String mode) =>
      switch (mode) {
        BatakEngine.modeTeams => BatakEngine.bidOptions(BatakEngine.modeTeams).first,
        BatakEngine.modeGommeli => BatakEngine.bidOptions(BatakEngine.modeGommeli).first,
        _ => BatakEngine.bidOptions(BatakEngine.modeAuction).first,
      };

  @override
  void initState() {
    super.initState();
    _mode = widget.config['mode'] ?? defaultMode;
    _bid = defaultBidFor(_mode);
    _trump = widget.config['trump'] ?? 'spades';
    for (final p in widget.players) {
      _hands[p.id] = 0;
    }
    _applyRestore();
  }

  /// Undo sonrası dolu form (§5): geri alınan elin meta'sını alanlara
  /// geri yükler. Panel her turda taze state ile kurulur (ValueKey), bu
  /// yüzden restore initState'te uygulanır.
  void _applyRestore() {
    final meta = widget.restoreMeta;
    if (meta == null) return;
    final mode = meta['mode'];
    if (mode != null && mode.isNotEmpty) _mode = mode;
    final bidder = meta['bidder'];
    if (bidder != null && bidder.isNotEmpty) {
      _bidderId = int.tryParse(bidder);
    }
    final bid = int.tryParse(meta['bid'] ?? '');
    if (bid != null) _bid = bid;
    final trump = meta['trump'];
    if (trump != null && trump.isNotEmpty) _trump = trump;
    final soz = int.tryParse(meta['soz'] ?? '');
    if (soz != null) _soz = soz;
    final hands = meta['hands'];
    if (hands != null && hands.isNotEmpty) {
      for (final part in hands.split(',')) {
        final seg = part.split(':');
        if (seg.length != 2) continue;
        final id = int.tryParse(seg[0]);
        final v = int.tryParse(seg[1]);
        if (id != null && v != null && _hands.containsKey(id)) {
          _hands[id] = v;
        }
      }
    }
  }

  int maxTricksFor(String mode) =>
      mode == BatakEngine.modeGommeli ? BatakEngine.maxTricks : 13;

  List<int> bidOptionsFor(String mode) => BatakEngine.bidOptions(mode);

  int expectedTotalFor(String mode) =>
      mode == BatakEngine.modeGommeli ? 16 : 13;

  int totalHands() => _hands.values.fold(0, (a, b) => a + b);

  bool get totalIsValid => BatakEngine.handTotalIsValid(_mode, _hands);

  bool get bidderValid =>
      _mode == BatakEngine.modeKozMaca || _bidderId != null;

  Map<int, int> scores() => BatakEngine.scoreHand(
        mode: _mode,
        profile: widget.config['profile'] ?? BatakEngine.profileElKadar,
        bidderId: _bidderId,
        bidPoints: _bid,
        tricksByPlayerId: _hands,
        zeroPenaltyEnabled:
            widget.config['zeroPenalty'] == 'on',
        zeroMode: widget.config['zeroMode'] ?? BatakEngine.zeroFixed,
        othersPerTrick: widget.config['othersPerTrick'] != null
            ? int.tryParse(widget.config['othersPerTrick'] ?? '')
            : null,
        zeroFixedPoints: widget.config['zeroFixedPoints'] != null
            ? int.tryParse(widget.config['zeroFixedPoints'] ?? '')
            : null,
      );

  Map<String, String> meta() => {
        'mode': _mode,
        'trump': _mode == BatakEngine.modeKozMaca ? '' : _trump,
        'bid': _bid.toString(),
        'profile': widget.config['profile'] ?? BatakEngine.profileElKadar,
        'soz': _mode == BatakEngine.modeKozMaca ? _soz.toString() : '',
        'hands': _hands.entries
            .map((e) => '${e.key}:${e.value}')
            .join(','),
        'bidder': _bidderId?.toString() ?? '',
      };

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    final total = expectedTotalFor(_mode);
    final totalValid = totalIsValid;
    final bidderOK = bidderValid;
    final enabled = totalValid && bidderOK;

    final modeItems = [
      BatakEngine.modeAuction,
      BatakEngine.modeTeams,
      BatakEngine.modeKozMaca,
      BatakEngine.modeGommeli,
    ];

    return BrandCard(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: modeItems.map((m) {
                final selected = _mode == m;
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: FilterChip(
                    label: Text(_modeLabel(l, m)),
                    selected: selected,
                    onSelected: (v) => setState(() => _mode = m),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            if (_mode != BatakEngine.modeKozMaca)
              DropdownButtonFormField<int?>(
                key: ValueKey('bidder-$_bidderId'),
                initialValue: _bidderId,
                decoration: InputDecoration(
                    labelText: l.bidder,
                    hintText: bidderOK ? l.bid : '${l.bidder} (zorunlu)'),
                items: widget.players.map((p) {
                  return DropdownMenuItem<int?>(
                      value: p.id, child: Text(p.fullName));
                }).toList()..insert(0, const DropdownMenuItem<int?>(value: null, child: Text('-'))),
                onChanged: (v) => setState(() => _bidderId = v),
              ),
            if (_mode != BatakEngine.modeKozMaca)
              DropdownButtonFormField<int>(
                key: ValueKey('bid-$_mode-$_bid'),
                initialValue: _bid.clamp(bidOptionsFor(_mode).first, bidOptionsFor(_mode).last),
                decoration: InputDecoration(labelText: l.bid),
                items: bidOptionsFor(_mode)
                    .map((b) => DropdownMenuItem<int>(
                        value: b, child: Text('$b')))
                    .toList(),
                onChanged: (v) => setState(() => _bid = v ?? _bid),
              ),
            if (_mode == BatakEngine.modeKozMaca) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Expanded(child: SizedBox.shrink()),
                  Text(l.soz),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 80,
                    child: DropdownButtonFormField<int>(
                      key: ValueKey('soz-$_soz'),
                      initialValue: _soz.clamp(1, 13),
                      decoration: const InputDecoration(isDense: true),
                      items: List.generate(13, (i) => i + 1)
                          .map((v) => DropdownMenuItem<int>(
                              value: v, child: Text('$v')))
                          .toList(),
                      onChanged: (v) => setState(() => _soz = v ?? _soz),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              key: ValueKey('trump-$_trump'),
              initialValue: _trump,
              decoration: InputDecoration(
                  labelText: l.trumpSuit,
                  hintText: _mode == BatakEngine.modeKozMaca
                      ? '${l.trumpSuit} (-)'
                      : null),
              items: _suits.map((s) {
                return DropdownMenuItem<String>(
                    value: s, child: Text(_suitLabel(l, s)));
              }).toList(),
              onChanged: _mode == BatakEngine.modeKozMaca
                  ? null
                  : (v) => setState(() => _trump = v ?? _trump),
            ),
            const SizedBox(height: 12),
            ...widget.players.map((p) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      PlayerAvatar(
                          label: p.initials, colorIndex: p.colorIndex),
                      const SizedBox(width: 10),
                      Expanded(child: Text(p.fullName)),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 90,
                        child: IntStepper(
                          value: _hands[p.id] ?? 0,
                          min: 0,
                          max: maxTricksFor(_mode),
                          onChanged: (v) => setState(() => _hands[p.id] = v),
                        ),
                      ),
                    ],
                  ),
                )),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                    '${l.preview}: ${l.rawHands(totalHands())}',
                    style: Theme.of(context).textTheme.bodyMedium),
                if (_mode != BatakEngine.modeKozMaca &&
                    _bidderId != null && totalValid)
                  Text(
                    totalHands() >= _bid ~/ 10
                        ? l.bidMade
                        : l.bidFailed,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(
                            color: totalHands() >= _bid ~/ 10
                                ? Colors.green
                                : Colors.red),
                  ),
              ],
            ),
            if (!totalValid || !bidderOK)
              Text(totalValid ? '${l.bidder} zorunlu' : l.handsMustTotal(total),
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: Theme.of(context).colorScheme.error)),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: enabled ? () => widget.onSave(scores(), meta()) : null,
                child: Text(l.saveRound),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _modeLabel(AppLocalizations l, String mode) => switch (mode) {
        BatakEngine.modeAuction => l.modeAuction,
        BatakEngine.modeTeams => l.modeTeams,
        BatakEngine.modeKozMaca => l.modeKozMaca,
        BatakEngine.modeGommeli => l.modeGommeli,
        _ => mode,
      };

  String _suitLabel(AppLocalizations l, String s) => switch (s) {
        'spades' => l.suitSpades,
        'hearts' => l.suitHearts,
        'diamonds' => l.suitDiamonds,
        _ => l.suitClubs,
      };
}
