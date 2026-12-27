import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/widgets/common_widgets.dart';
import 'package:cetele/features/pisti/pisti_engine.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Pişti game-specific entry panel (§4.6).
///
/// Reuse: `PistiEngine.scoreHand` for scoring and `PistiEngine.validate` for
/// the strict physical-limit checks. Exactly two sides are always shown.
///
/// Meta Android formatı: yalnız `sides` anahtarı,
/// "side0=p:v:a:j:s:k:m:cards:N|side1=..." (ayraç '|' zorunlu; meta
/// kodlaması ';' ile ayırır). cards yoksa "cards:null".
class PistiPanel extends StatefulWidget {
  const PistiPanel({
    super.key,
    required this.players,
    required this.config,
    required this.l,
    required this.onSave,
    this.restoreMeta,
  });

  final List<PlayerRecord> players;
  final Map<String, String> config;
  final AppLocalizations l;
  final void Function(Map<int, int> scores, Map<String, String> meta) onSave;

  /// Undo sonrası dolu form (§5): geri alınan elin meta'sı (`sides`).
  final Map<String, String>? restoreMeta;

  @override
  State<PistiPanel> createState() => _PistiPanelState();
}

class _PistiPanelState extends State<PistiPanel> {
  static const _pistiMax = 26;
  static const _valePistiMax = 2;
  static const _aceJackMax = 4;
  static const _cardsMax = 52;

  bool get _isTeams =>
      widget.config['mode'] == 'teams' && widget.players.length == 4;

  // Per-side input state (index 0 = Side 1, index 1 = Side 2).
  final List<int> _pisti = List.filled(2, 0);
  final List<int> _valePisti = List.filled(2, 0);
  final List<int> _ace = List.filled(2, 0);
  final List<int> _jack = List.filled(2, 0);
  final List<bool> _sinek2 = List.filled(2, false);
  final List<bool> _karo10 = List.filled(2, false);
  final List<bool> _mostCards = List.filled(2, false);
  final List<int?> _cardsTaken = List.filled(2, null);

  @override
  void initState() {
    super.initState();
    _applyRestore();
  }

  /// Undo sonrası dolu form (§5): geri alınan elin tüm puan ve kart
  /// bilgilerini alanlara geri yükler. Panel her turda taze state ile
  /// kurulur (ValueKey), bu yüzden restore initState'te uygulanır.
  void _applyRestore() {
    final meta = widget.restoreMeta;
    if (meta == null) return;
    final sides = meta['sides'];
    if (sides == null || sides.isEmpty) return;
    final entries = sides.split(RegExp(r'[;|]'));
    for (var i = 0; i < entries.length && i < 2; i++) {
      final body = entries[i].contains('=')
          ? entries[i].substring(entries[i].indexOf('=') + 1)
          : entries[i];
      final fields = body.split(':');
      if (fields.length < 8) continue;
      int f(int idx) => int.tryParse(fields[idx]) ?? 0;
      _pisti[i] = f(0);
      _valePisti[i] = f(1);
      _ace[i] = f(2);
      _jack[i] = f(3);
      _sinek2[i] = fields[4] == '1';
      _karo10[i] = fields[5] == '1';
      _mostCards[i] = fields[6] == '1';
      // Android: "cards:N" / "cards:null" iki alan; eski tek alan da okunur.
      final cardsRaw = fields.length > 8 ? fields[8] : fields[7];
      final cards = int.tryParse(cardsRaw);
      _cardsTaken[i] = (cards != null && cards >= 0) ? cards : null;
    }
  }

  List<int> _playerIdsForSide(int side) {
    if (_isTeams) {
      return side == 0
          ? [widget.players[0].id, widget.players[2].id]
          : [widget.players[1].id, widget.players[3].id];
    }
    return side == 0 ? [widget.players[0].id] : [widget.players[1].id];
  }

  String _sideTitle(int side) {
    final names = _playersForSide(side).map((p) => p.fullName).join(' + ');
    return '${widget.l.sideLabel(side + 1)} - $names';
  }

  List<PlayerRecord> _playersForSide(int side) {
    final ids = _playerIdsForSide(side);
    return ids
        .map((id) => widget.players.firstWhere((p) => p.id == id))
        .toList();
  }

  /// Auto-resolved most-cards flags; null while cardsTaken is missing on
  /// either side (in that case the manual checkbox is in charge).
  (bool, bool)? _resolvedMostCards() {
    final a = _cardsTaken[0];
    final b = _cardsTaken[1];
    if (a != null && b != null) {
      return PistiEngine.resolveMostCards(a, b);
    }
    return null;
  }

  /// Effective most-cards flag for [side] (auto-resolved when both
  /// cardsTaken values are entered, otherwise the manual checkbox).
  bool _effectiveMostCards(int side) {
    final resolved = _resolvedMostCards();
    if (resolved != null) {
      return side == 0 ? resolved.$1 : resolved.$2;
    }
    return _mostCards[side];
  }

  PistiSideInput _sideInput(int side) => PistiSideInput(
        pistiCount: _pisti[side],
        valePistiCount: _valePisti[side],
        aceCount: _ace[side],
        jackCount: _jack[side],
        hasSinek2: _sinek2[side],
        hasKaro10: _karo10[side],
        mostCards: _effectiveMostCards(side),
        cardsTaken: _cardsTaken[side],
      );

  Map<int, int> scores() {
    final points = PistiEngine.pointsFromConfig(widget.config);
    final (s0, s1) =
        PistiEngine.scoreHand(_sideInput(0), _sideInput(1), points);
    final result = <int, int>{};
    for (final side in [0, 1]) {
      final score = side == 0 ? s0 : s1;
      // In teams mode both partners receive the full side score.
      for (final id in _playerIdsForSide(side)) {
        result[id] = score;
      }
    }
    return result;
  }

  Map<String, String> meta() {
    String sideString(int side) {
      final c = _cardsTaken[side];
      return 'side$side=${_pisti[side]}:${_valePisti[side]}:${_ace[side]}'
          ':${_jack[side]}:${_sinek2[side] ? 1 : 0}:${_karo10[side] ? 1 : 0}'
          ':${_effectiveMostCards(side) ? 1 : 0}'
          ':${c != null ? 'cards:$c' : 'cards:null'}';
    }

    return {'sides': '${sideString(0)}|${sideString(1)}'};
  }

  Set<PistiValidationError> _errors() => PistiEngine.validate(
        _sideInput(0),
        _sideInput(1),
        PistiEngine.pointsFromConfig(widget.config),
      );

  String _errorLabel(PistiValidationError e) => switch (e) {
        PistiValidationError.countOutOfRange => 'Counts out of range.',
        PistiValidationError.cardsTotal => 'Cards taken must total 52.',
        PistiValidationError.aceJackTotal =>
          'Aces and jacks exceed 4 in total.',
        PistiValidationError.specialCard =>
          '2 of clubs and 10 of diamonds must appear once each.',
        PistiValidationError.mostCardsDuplicate =>
          'Most cards cannot be awarded to both sides.',
        PistiValidationError.valePistiJacks =>
          'Vale pişti requires at least twice as many jacks.',
        PistiValidationError.cardsTooFew =>
          'Cards taken too few for the claimed points.',
        PistiValidationError.pointsTotal =>
          'Card points do not match the declared combination.',
      };

  Widget _countRow(
      String label, int value, int max, ValueChanged<int> onChanged,
      {double width = 170}) {
    return SizedBox(
      width: width,
      child: Row(
        children: [
          Expanded(child: Text(label)),
          IntStepper(value: value, min: 0, max: max, onChanged: onChanged),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    final errors = _errors();
    final enabled = errors.isEmpty;
    final bothCardsEntered = _resolvedMostCards() != null;

    return BrandCard(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ...List.generate(2, (side) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ..._playersForSide(side).map((p) => Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: PlayerAvatar(
                                  label: p.initials, colorIndex: p.colorIndex),
                            )),
                        const SizedBox(width: 8),
                        Expanded(child: Text(_sideTitle(side))),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 16,
                      runSpacing: 4,
                      children: [
                        _countRow(l.pistiCount, _pisti[side], _pistiMax,
                            (v) => setState(() => _pisti[side] = v)),
                        _countRow(l.valePisti, _valePisti[side], _valePistiMax,
                            (v) => setState(() => _valePisti[side] = v)),
                        _countRow(l.aceCount, _ace[side], _aceJackMax,
                            (v) => setState(() => _ace[side] = v)),
                        _countRow(l.valeCount, _jack[side], _aceJackMax,
                            (v) => setState(() => _jack[side] = v)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Checkbox(
                              value: _sinek2[side],
                              onChanged: (v) =>
                                  setState(() => _sinek2[side] = v ?? false),
                            ),
                            Text(l.sinek2),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Checkbox(
                              value: _karo10[side],
                              onChanged: (v) =>
                                  setState(() => _karo10[side] = v ?? false),
                            ),
                            Text(l.karo10),
                          ],
                        ),
                        // Most cards is auto-resolved once both sides
                        // report cards taken, so the checkbox is hidden.
                        if (!bothCardsEntered)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Checkbox(
                                value: _mostCards[side],
                                onChanged: (v) => setState(
                                    () => _mostCards[side] = v ?? false),
                              ),
                              Text(l.mostCards),
                            ],
                          ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IntStepper(
                              value: _cardsTaken[side] ?? 0,
                              min: 0,
                              max: _cardsMax,
                              onChanged: (v) =>
                                  setState(() => _cardsTaken[side] = v),
                            ),
                            if (_cardsTaken[side] != null)
                              IconButton(
                                icon: const Icon(Icons.clear),
                                tooltip: l.cardsTaken,
                                onPressed: () =>
                                    setState(() => _cardsTaken[side] = null),
                              ),
                            const SizedBox(width: 6),
                            Text(l.cardsTaken),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
            const Divider(),
            if (errors.isNotEmpty) ...[
              Text(l.validationErrors,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Theme.of(context).colorScheme.error)),
              const SizedBox(height: 4),
              ...errors.map((e) => Padding(
                    padding: const EdgeInsets.only(left: 12, top: 2),
                    child: Text('• ${_errorLabel(e)}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.error)),
                  )),
              const SizedBox(height: 4),
              Text(l.fixErrors,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Theme.of(context).colorScheme.error)),
              const SizedBox(height: 8),
            ],
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed:
                    enabled ? () => widget.onSave(scores(), meta()) : null,
                child: Text(l.saveRound),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
