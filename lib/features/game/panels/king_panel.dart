import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/widgets/common_widgets.dart';
import 'package:cetele/features/king/king_engine.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// King giriş paneli (§4.2). Android KingPanel ile aynı akış:
/// sabit modda sıra `buildSequence`'den, seçimli modda seçen koltuğu
/// el sırasıyla döner ve bölüm haklara göre çiplerden seçilir (oynanmış
/// cezalar sayaçla, seçilemeyenler pasif). Koz rengi yalnız koz elinde.
/// Sayı toplamı uyuşmazsa onay diyaloğuyla "yine de kaydet" mümkündür.
///
/// Tek Başına: koz elinde threshold'a ulaşılırsa meta'ya `kingMade=1`
/// yazılır; oyunu bitirme/kazanan yazma oyun ekranındadır (kurala göre
/// ignored'da skor yazılmaz). Eski oturum fallback'leri: kingMode yoksa
/// fixed, kingMadeRule yoksa celebrate, threshold yoksa 10.
class KingPanel extends StatefulWidget {
  const KingPanel({
    super.key,
    required this.players,
    required this.config,
    required this.l,
    required this.scoredRoundCount,
    required this.onSave,
    this.playedMetas = const [],
    this.restoreMeta,
  });

  final List<PlayerRecord> players;
  final Map<String, String> config;
  final AppLocalizations l;
  final int scoredRoundCount;
  final void Function(Map<int, int> scores, Map<String, String> meta) onSave;

  /// Oynanmış skorlu ellerin meta'ları (seçimli mod hakları bunlardan
  /// türetilir; undo hakları geri getirir).
  final List<Map<String, String>> playedMetas;
  final Map<String, String>? restoreMeta;

  @override
  State<KingPanel> createState() => _KingPanelState();
}

class _KingPanelState extends State<KingPanel> {
  final Map<int, int> _counts = {};
  int? _rifkiSelectedId;
  int? _sonIkiTwelfthId;
  int? _sonIkiThirteenthId;
  String _trump = 'spades';
  String? _selectedSectionKey;

  bool get _choiceMode =>
      (widget.config['kingMode'] ?? KingEngine.modeFixed) ==
      KingEngine.modeChoice;
  int get _threshold => (int.tryParse(widget.config['threshold'] ?? '') ?? 10)
      .clamp(1, 13)
      .toInt();
  int get _selectorSeat => KingEngine.selectorSeatForHand(
      widget.scoredRoundCount, widget.players.length);

  List<(int, String)> get _playedSelections => [
        for (final meta in widget.playedMetas)
          if (int.tryParse(meta['selector'] ?? '') != null &&
              (meta['section'] ?? '').isNotEmpty)
            (int.parse(meta['selector']!), meta['section']!),
      ];

  List<KingSection> get _availableSections {
    if (!_choiceMode) {
      final seq = KingEngine.buildSequence(widget.players.length);
      final idx = widget.scoredRoundCount % 20;
      if (idx >= seq.length) return const [];
      return [KingEngine.sectionWithPoints(seq[idx].section, widget.config)];
    }
    return KingEngine.choiceAvailableSections(
      _selectorSeat,
      _playedSelections,
      widget.scoredRoundCount,
      firstFourOnly: KingEngine.firstFourPenaltyOnly(widget.config),
    ).map((s) => KingEngine.sectionWithPoints(s, widget.config)).toList();
  }

  KingSection? get _section {
    final available = _availableSections;
    if (available.isEmpty) return null;
    return available.where((s) => s.key == _selectedSectionKey).firstOrNull ??
        available.first;
  }

  int get _takerSeat {
    if (_choiceMode) return _selectorSeat;
    final seq = KingEngine.buildSequence(widget.players.length);
    final idx = widget.scoredRoundCount % 20;
    return idx < seq.length ? seq[idx].takerSeat : 0;
  }

  @override
  void initState() {
    super.initState();
    for (final p in widget.players) {
      _counts[p.id] = 0;
    }
    _applyRestore();
  }

  void _applyRestore() {
    final meta = widget.restoreMeta;
    if (meta == null) return;
    _selectedSectionKey = meta['section'];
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
    if (rifki != null && _counts.containsKey(rifki)) {
      _rifkiSelectedId = rifki;
    }
    final twelfth = int.tryParse(meta['twelfth'] ?? '');
    if (twelfth != null && _counts.containsKey(twelfth)) {
      _sonIkiTwelfthId = twelfth;
    }
    final thirteenth = int.tryParse(meta['thirteenth'] ?? '');
    if (thirteenth != null && _counts.containsKey(thirteenth)) {
      _sonIkiThirteenthId = thirteenth;
    }
  }

  bool get _kingMade =>
      _section != null &&
      _section!.key == KingEngine.koz.key &&
      KingEngine.kingMadeReached(_section!, _counts, _threshold);

  bool get _hasMismatch =>
      _section != null &&
      _section!.kind == KingKind.counts &&
      !KingEngine.countsTotalIsValid(_section!, _counts);

  Map<int, int> _computeScores() {
    final section = _section!;
    final ids = widget.players.map((p) => p.id).toList();
    return switch (section.kind) {
      KingKind.counts => KingEngine.scoresForCounts(section, _counts),
      KingKind.selectOne =>
        KingEngine.scoresForRifki(_rifkiSelectedId!, ids, section.unitPoints),
      KingKind.selectTwo => KingEngine.scoresForSonIki(
          _sonIkiTwelfthId!, _sonIkiThirteenthId!, ids, section.unitPoints),
    };
  }

  Map<String, String> _buildMeta() {
    final section = _section!;
    return {
      'section': section.key,
      'takerSeat': _takerSeat.toString(),
      if (section.kind == KingKind.counts)
        'counts': _counts.entries.map((e) => '${e.key}:${e.value}').join(','),
      if (section.kind == KingKind.selectOne)
        'rifki': _rifkiSelectedId.toString(),
      if (section.kind == KingKind.selectTwo) ...{
        'twelfth': _sonIkiTwelfthId.toString(),
        'thirteenth': _sonIkiThirteenthId.toString(),
      },
      if (_choiceMode) 'selector': _selectorSeat.toString(),
      if (section.key == KingEngine.koz.key) 'trump': _trump,
      if (_kingMade) 'kingMade': '1',
    };
  }

  bool get _saveEnabled {
    final section = _section;
    if (section == null) return false;
    return switch (section.kind) {
      KingKind.counts => true,
      KingKind.selectOne => _rifkiSelectedId != null,
      // Aynı kişi 12. ve 13. eli ikisini de alabilir (-360).
      KingKind.selectTwo =>
        _sonIkiTwelfthId != null && _sonIkiThirteenthId != null,
    };
  }

  Future<void> _save() async {
    final section = _section!;
    if (section.kind == KingKind.counts && _hasMismatch) {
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
    widget.onSave(_computeScores(), _buildMeta());
  }

  String _sectionLabel(String key) => switch (key) {
        'el' => widget.l.sectionEl,
        'kupa' => widget.l.sectionKupa,
        'erkek' => widget.l.sectionErkek,
        'kiz' => widget.l.sectionKiz,
        'rifki' => widget.l.sectionRifki,
        'soniki' => widget.l.sectionSonIki,
        _ => widget.l.sectionKoz,
      };

  Widget _playerChips(int? selected, ValueChanged<int> onSelect) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final p in widget.players)
            ChoiceChip(
              label: Text(p.fullName),
              selected: selected == p.id,
              onSelected: (_) => onSelect(p.id),
            ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    final section = _section;
    if (section == null) {
      return BrandCard(
        child: Padding(
            padding: const EdgeInsets.all(12), child: Text(l.saveInvalid)),
      );
    }
    final selector = widget.players.isEmpty
        ? null
        : widget.players[_selectorSeat % widget.players.length];
    final playCounts = KingEngine.penaltyPlayCounts(_playedSelections);
    final availableKeys = _availableSections.map((s) => s.key).toSet();
    final kozBlockedByFirstFour =
        KingEngine.firstFourPenaltyOnly(widget.config) &&
            widget.scoredRoundCount < 4 &&
            !availableKeys.contains(KingEngine.koz.key);
    final shownSections = [
      ...KingEngine.penaltySections,
      if (!kozBlockedByFirstFour) KingEngine.koz,
    ];

    return BrandCard(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_choiceMode) ...[
              Text(l.selectorLabel,
                  style: Theme.of(context).textTheme.titleSmall),
              if (selector != null) Text(selector.fullName),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final shown in shownSections)
                    ChoiceChip(
                      label: Text(shown.key == KingEngine.koz.key
                          ? _sectionLabel(shown.key)
                          : '${_sectionLabel(shown.key)} (${playCounts[shown.key] ?? 0})'),
                      selected: shown.key == section.key,
                      onSelected: availableKeys.contains(shown.key)
                          ? (_) =>
                              setState(() => _selectedSectionKey = shown.key)
                          : null,
                    ),
                ],
              ),
              const SizedBox(height: 12),
            ] else
              Text(l.currentSection(_sectionLabel(section.key)),
                  style: Theme.of(context).textTheme.titleSmall),
            if (section.key == KingEngine.koz.key) ...[
              const SizedBox(height: 8),
              Text(l.trumpSuit, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in const [
                    'spades',
                    'hearts',
                    'diamonds',
                    'clubs'
                  ])
                    ChoiceChip(
                      label: Text(_suitLabel(s)),
                      selected: _trump == s,
                      onSelected: (_) => setState(() => _trump = s),
                    ),
                ],
              ),
              const SizedBox(height: 8),
            ],
            if (section.kind == KingKind.counts) ...[
              for (final p in widget.players)
                Padding(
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
                          max: 13,
                          onChanged: (v) => setState(() => _counts[p.id] = v),
                        ),
                      ),
                    ],
                  ),
                ),
              Text(
                  '${l.handCount}: ${_counts.values.fold(0, (a, b) => a + b)} / ${section.expectedTotal}',
                  style: Theme.of(context).textTheme.bodySmall),
              if (_hasMismatch)
                Text(l.countsMismatch(section.expectedTotal),
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: Theme.of(context).colorScheme.error)),
            ],
            if (section.kind == KingKind.selectOne) ...[
              Text(l.rifkiRequired,
                  style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              _playerChips(_rifkiSelectedId,
                  (id) => setState(() => _rifkiSelectedId = id)),
            ],
            if (section.kind == KingKind.selectTwo) ...[
              Text(l.sonIkiRequired,
                  style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              _playerChips(_sonIkiTwelfthId,
                  (id) => setState(() => _sonIkiTwelfthId = id)),
              const SizedBox(height: 12),
              _playerChips(_sonIkiThirteenthId,
                  (id) => setState(() => _sonIkiThirteenthId = id)),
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
