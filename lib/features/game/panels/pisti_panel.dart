import 'package:cetele/core/model/player.dart';
import 'package:flutter/services.dart';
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

  bool get _isPristine =>
      _pisti.every((v) => v == 0) &&
      _valePisti.every((v) => v == 0) &&
      _ace.every((v) => v == 0) &&
      _jack.every((v) => v == 0) &&
      _sinek2.every((v) => !v) &&
      _karo10.every((v) => !v) &&
      _mostCards.every((v) => !v) &&
      _cardsTaken.every((v) => v == null);

  Set<PistiValidationError> _errors() => PistiEngine.validate(
        _sideInput(0),
        _sideInput(1),
        PistiEngine.pointsFromConfig(widget.config),
      );

  Widget _stepperRow(
      String label, int value, int max, ValueChanged<int> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        Expanded(child: Text(label)),
        IntStepper(value: value, min: 0, max: max, onChanged: onChanged),
      ]),
    );
  }

  Widget _checkRow(String label, bool value, ValueChanged<bool> onChanged) {
    return Semantics(
      button: true,
      checked: value,
      label: label,
      onTap: () => onChanged(!value),
      child: ExcludeSemantics(
        child: InkWell(
          onTap: () => onChanged(!value),
          borderRadius: BorderRadius.circular(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(children: [
              Checkbox(value: value, onChanged: (v) => onChanged(v ?? false)),
              Expanded(child: Text(label)),
            ]),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    final theme = Theme.of(context);
    final errors = _errors();
    final enabled = errors.isEmpty;
    final resolved = _resolvedMostCards();
    final points = PistiEngine.pointsFromConfig(widget.config);
    final cardsTotal = (_cardsTaken[0] ?? 0) + (_cardsTaken[1] ?? 0);
    final tieCards = resolved != null && _cardsTaken[0] == _cardsTaken[1];
    final cardsPointsTotal = [0, 1].fold(
        0,
        (sum, side) =>
            sum +
            PistiEngine.scoreSide(_sideInput(side), points) -
            _pisti[side] * points.pisti -
            _valePisti[side] * points.valePisti);
    final warnings = <String>[
      if (errors.contains(PistiValidationError.cardsTotal))
        l.pistiWarnCards(cardsTotal),
      if (errors.contains(PistiValidationError.aceJackTotal))
        l.pistiWarnAceJack,
      if (errors.contains(PistiValidationError.specialCard) ||
          errors.contains(PistiValidationError.mostCardsDuplicate))
        l.pistiWarnDuplicate,
      if (errors.contains(PistiValidationError.valePistiJacks))
        l.pistiWarnValeJacks,
      if (errors.contains(PistiValidationError.countOutOfRange) ||
          errors.contains(PistiValidationError.cardsTooFew))
        l.pistiWarnCountRange,
      if (errors.contains(PistiValidationError.pointsTotal))
        l.pistiWarnTotal(points.cardPointsTotal(mostCardsAwarded: !tieCards),
            cardsPointsTotal),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var side = 0; side < 2; side++) ...[
          Text(
            _isTeams
                ? l.teamLabel(side + 1)
                : _playersForSide(side).firstOrNull?.fullName ?? '',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          _stepperRow(l.pistiCount, _pisti[side], _pistiMax,
              (v) => setState(() => _pisti[side] = v)),
          _stepperRow(l.pistiVale, _valePisti[side], _valePistiMax,
              (v) => setState(() => _valePisti[side] = v)),
          _stepperRow(l.pistiAces, _ace[side], _aceJackMax,
              (v) => setState(() => _ace[side] = v)),
          _stepperRow(l.pistiJacks, _jack[side], _aceJackMax,
              (v) => setState(() => _jack[side] = v)),
          _checkRow(l.pistiSinek2, _sinek2[side],
              (v) => setState(() => _sinek2[side] = v)),
          _checkRow(l.pistiKaro10, _karo10[side],
              (v) => setState(() => _karo10[side] = v)),
          if (resolved == null)
            _checkRow(l.pistiMostCards, _mostCards[side],
                (v) => setState(() => _mostCards[side] = v)),
          const SizedBox(height: 8),
          TextFormField(
            key: ValueKey('pisti-cards-$side'),
            initialValue: _cardsTaken[side]?.toString() ?? '',
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(2),
            ],
            decoration: InputDecoration(labelText: l.pistiCardsTaken),
            onChanged: (value) => setState(() =>
                _cardsTaken[side] = value.isEmpty ? null : int.tryParse(value)),
          ),
          if (resolved != null) ...[
            const SizedBox(height: 8),
            Text(
              l.pistiMostCardsResult((side == 0 ? resolved.$1 : resolved.$2)
                  ? l.pistiYes
                  : l.pistiNo),
              style: theme.textTheme.bodySmall
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            l.pistiSideScoreFormat(
                PistiEngine.scoreSide(_sideInput(side), points)),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 16),
        ],
        // Hiç giriş yokken uzun doğrulama listesi yerine tek ipucu.
        if (_isPristine)
          PanelHint(l.pistiStartHint)
        else if (warnings.isNotEmpty) ...[
          BrandCard(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.pistiWarningTitle,
                    style: TextStyle(
                        color: theme.colorScheme.error,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                for (final warning in warnings) Text(warning),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        FilledButton.icon(
          onPressed: enabled ? () => widget.onSave(scores(), meta()) : null,
          icon: const Icon(Icons.check_rounded),
          label: Text(l.genericSaveHand),
        ),
      ],
    );
  }
}
