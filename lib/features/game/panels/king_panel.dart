import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/widgets/common_widgets.dart';
import 'package:cetele/features/king/king_engine.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// King game-specific score-entry panel (§4.2 + §5 Giriş panelleri).
///
/// Reuse: `KingEngine` for section resolution, counts scoring, rifki/soniki
/// selection scoring and king-made detection. Validation gating plus the
/// "save anyway" confirm dialog mirrors `BatakPanel` but is King-specific:
/// counts sections validate against `expectedTotal` (mismatch may still be
/// saved via the confirm dialog), rifki/soniki require player selection, and
/// a koz hand reaching the king-made threshold with
/// `kingMadeRule == 'ignored'` stores only meta (`onSave({}, meta)`).
class KingPanel extends StatefulWidget {
  const KingPanel({
    super.key,
    required this.players,
    required this.config,
    required this.l,
    required this.scoredRoundCount,
    required this.onSave,
    this.restoreMeta,
  });

  final List<PlayerRecord> players;
  final Map<String, String> config;
  final AppLocalizations l;
  final int scoredRoundCount;
  final void Function(Map<int, int> scores, Map<String, String> meta) onSave;

  /// Undo sonrası dolu form (§5): geri alınan elin meta'sı.
  final Map<String, String>? restoreMeta;

  @override
  State<KingPanel> createState() => _KingPanelState();
}

class _KingPanelState extends State<KingPanel> {
  static const int _kingMadeThreshold = 10;

  final Map<int, int> _counts = {}; // playerId -> stepper value
  int? _rifkiSelectedId;
  int? _sonIkiTwelfthId;
  int? _sonIkiThirteenthId;
  String _trump = 'spades';

  KingSection? _section;
  int _takerSeat = 0;

  @override
  void initState() {
    super.initState();
    _trump = widget.config['trump'] ?? 'spades';
    for (final p in widget.players) {
      _counts[p.id] = 0;
    }
    _resolveSection();
    _applyRestore();
  }

  /// Undo sonrası dolu form (§5): geri alınan elin seçimleri/sayaçları
  /// alanlara geri yükler. Panel her turda taze state ile kurulur.
  void _applyRestore() {
    final meta = widget.restoreMeta;
    if (meta == null) return;
    final trump = meta['trump'];
    if (trump != null && trump.isNotEmpty) _trump = trump;
    final counts = meta['counts'];
    if (counts != null && counts.isNotEmpty) {
      for (final part in counts.split(',')) {
        final seg = part.split(':');
        if (seg.length != 2) continue;
        final id = int.tryParse(seg[0]);
        final v = int.tryParse(seg[1]);
        if (id != null && v != null && _counts.containsKey(id)) {
          _counts[id] = v;
        }
      }
    }
    final rifki = int.tryParse(meta['rifki'] ?? '');
    if (rifki != null && rifki != 0 && _counts.containsKey(rifki)) {
      _rifkiSelectedId = rifki;
    }
    final twelfth = int.tryParse(meta['twelfth'] ?? '');
    if (twelfth != null && twelfth != 0 && _counts.containsKey(twelfth)) {
      _sonIkiTwelfthId = twelfth;
    }
    final thirteenth = int.tryParse(meta['thirteenth'] ?? '');
    if (thirteenth != null &&
        thirteenth != 0 &&
        _counts.containsKey(thirteenth)) {
      _sonIkiThirteenthId = thirteenth;
    }
  }

  void _resolveSection() {
    final seq = KingEngine.buildSequence(widget.players.length);
    final idx = widget.scoredRoundCount % 20;
    if (idx < seq.length) {
      _section = KingEngine.sectionWithPoints(seq[idx].section, widget.config);
      _takerSeat = seq[idx].takerSeat;
    }
  }

  String get _kingMadeRule => widget.config['kingMadeRule'] ?? 'ignored';

  bool get _hasMismatch =>
      _section != null && !KingEngine.countsTotalIsValid(_section!, _counts);

  String? get _warning => _section != null &&
          _section!.kind == KingKind.counts &&
          _hasMismatch
      ? widget.l.countsMismatch(_section!.expectedTotal)
      : null;

  bool get _kingMadeActive =>
      _section != null &&
      _kingMadeRule == 'ignored' &&
      _section!.key == KingEngine.koz.key &&
      KingEngine.kingMadeReached(_section!, _counts, _kingMadeThreshold);

  Map<int, int> _computeScores() {
    final section = _section!;
    final ids = _counts.keys.toList();
    switch (section.kind) {
      case KingKind.counts:
        return KingEngine.scoresForCounts(section, _counts);
      case KingKind.selectOne:
        return KingEngine.scoresForRifki(
            _rifkiSelectedId ?? ids.first, ids, section.unitPoints);
      case KingKind.selectTwo:
        return KingEngine.scoresForSonIki(
            _sonIkiTwelfthId ?? ids.first,
            _sonIkiThirteenthId ?? (ids.length > 1 ? ids[1] : ids.first),
            ids,
            section.unitPoints);
    }
  }

  List<DropdownMenuItem<int>> _playerItems() => widget.players
      .map((p) => DropdownMenuItem<int>(value: p.id, child: Text(p.fullName)))
      .toList();

  List<Widget> _buildCountsFields() => widget.players
      .map((p) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                PlayerAvatar(label: p.initials, colorIndex: p.colorIndex),
                const SizedBox(width: 10),
                Expanded(child: Text(p.fullName)),
                const SizedBox(width: 10),
                SizedBox(
                  width: 90,
                  child: IntStepper(
                    value: _counts[p.id] ?? 0,
                    min: 0,
                    max: _section!.expectedTotal,
                    onChanged: (v) => setState(() => _counts[p.id] = v),
                  ),
                ),
              ],
            ),
          ))
      .toList();

  List<Widget> _buildSelectionFields() {
    final items = _playerItems();
    if (_section!.kind == KingKind.selectOne) {
      return [
        DropdownButtonFormField<int?>(
          initialValue: _rifkiSelectedId,
          decoration: InputDecoration(
            labelText: widget.l.rifkiRequired,
            hintText: widget.l.selectorLabel,
          ),
          items: items
              .map((item) => DropdownMenuItem<int>(
                  value: item.value, child: item.child))
              .toList(),
          onChanged: (v) => setState(() => _rifkiSelectedId = v),
        ),
      ];
    }
    return [
      DropdownButtonFormField<int?>(
        initialValue: _sonIkiTwelfthId,
        decoration: InputDecoration(labelText: widget.l.sonIkiRequired),
        items: items
            .map((item) => DropdownMenuItem<int>(
                value: item.value, child: item.child))
            .toList(),
        onChanged: (v) => setState(() => _sonIkiTwelfthId = v),
      ),
      const SizedBox(height: 12),
      DropdownButtonFormField<int?>(
        initialValue: _sonIkiThirteenthId,
        decoration: InputDecoration(labelText: widget.l.selectorLabel),
        items: items
            .map((item) => DropdownMenuItem<int>(
                value: item.value, child: item.child))
            .toList(),
        onChanged: (v) => setState(() => _sonIkiThirteenthId = v),
      ),
    ];
  }

  Widget _buildTrumpField() => DropdownButtonFormField<String>(
        initialValue: _trump,
        decoration: InputDecoration(labelText: widget.l.trumpSuit),
        items: const ['spades', 'hearts', 'diamonds', 'clubs']
            .map((s) =>
                DropdownMenuItem<String>(value: s, child: Text(_suitLabel(s))))
            .toList(),
        onChanged: (v) => setState(() => _trump = v ?? _trump),
      );

  Map<String, String> _buildMeta() {
    final section = _section!;
    final meta = <String, String>{
      'section': section.key,
      'takerSeat': _takerSeat.toString(),
      'trump': _trump,
    };
    switch (section.kind) {
      case KingKind.counts:
        meta['counts'] = _counts.entries
            .map((e) => '${e.key}:${e.value}')
            .join(',');
      case KingKind.selectOne:
        meta['rifki'] = '${_rifkiSelectedId ?? 0}';
      case KingKind.selectTwo:
        meta['twelfth'] = '${_sonIkiTwelfthId ?? 0}';
        meta['thirteenth'] = '${_sonIkiThirteenthId ?? 0}';
    }
    if (_kingMadeActive) meta['kingMade'] = '1';
    return meta;
  }

  bool get _saveEnabled {
    if (_section == null) return false;
    switch (_section!.kind) {
      case KingKind.counts:
        // Mismatch still allows saving via the "save anyway" dialog.
        return true;
      case KingKind.selectOne:
        return _rifkiSelectedId != null;
      case KingKind.selectTwo:
        return _sonIkiTwelfthId != null &&
            _sonIkiThirteenthId != null &&
            _sonIkiTwelfthId != _sonIkiThirteenthId;
    }
  }

  Future<void> _save() async {
    final section = _section!;
    if (section.kind == KingKind.counts && _hasMismatch && !_kingMadeActive) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(widget.l.countsMismatch(section.expectedTotal)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(widget.l.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(widget.l.saveAnyway),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    final scores = _kingMadeActive ? <int, int>{} : _computeScores();
    widget.onSave(scores, _buildMeta());
  }

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    final section = _section;
    final warning = _warning;
    final sectionLabel = switch (section?.key) {
      'el' => l.sectionEl,
      'kupa' => l.sectionKupa,
      'erkek' => l.sectionErkek,
      'kiz' => l.sectionKiz,
      'rifki' => l.sectionRifki,
      'soniki' => l.sectionSonIki,
      _ => l.sectionKoz,
    };
    final formFields = section == null
        ? <Widget>[Text(l.saveInvalid)]
        : section.kind == KingKind.counts
            ? _buildCountsFields()
            : _buildSelectionFields();

    return BrandCard(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.currentSection(sectionLabel),
                style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            if (section != null && section.kind == KingKind.counts)
              Text(
                  '${l.handCount}: ${_counts.values.fold(0, (a, b) => a + b)} / ${section.expectedTotal}',
                  style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            ...formFields,
            const SizedBox(height: 8),
            _buildTrumpField(),
            if (warning != null) ...[
              const SizedBox(height: 8),
              Text(warning,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _saveEnabled ? _save : null,
                child: Text(l.saveRound),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _suitLabel(String s) => switch (s) {
        'spades' => widget.l.suitSpades,
        'hearts' => widget.l.suitHearts,
        'diamonds' => widget.l.suitDiamonds,
        _ => widget.l.suitClubs,
      };
}
