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
    // 20 el dolunca panel kilitlenir, başa sarmaz.
    if (widget.scoredRoundCount >= 20) return const [];
    if (!_choiceMode) {
      final seq = KingEngine.buildSequence(widget.players.length);
      final idx = widget.scoredRoundCount;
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
    final idx = widget.scoredRoundCount;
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
        builder: (dialogContext) => AlertDialog(
          title: Text(widget.l.kingCountsMismatchTitle),
          content: Text(widget.l.kingCountsExpected(
              section.expectedTotal, _counts.values.fold(0, (a, b) => a + b))),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(widget.l.commonCancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(widget.l.kingSaveAnyway),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    widget.onSave(_computeScores(), _buildMeta());
  }

  String _sectionLabel(String key) => switch (key) {
        'el' => widget.l.kingSectionEl,
        'kupa' => widget.l.kingSectionKupa,
        'erkek' => widget.l.kingSectionErkek,
        'kiz' => widget.l.kingSectionKiz,
        'rifki' => widget.l.kingSectionRifki,
        'soniki' => widget.l.kingSectionSoniki,
        _ => widget.l.kingSectionKoz,
      };

  Widget _playerChips(int? selected, ValueChanged<int> onSelect) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final p in widget.players)
            BrandChip(
              label: p.fullName,
              kind: BrandChipKind.player,
              selected: selected == p.id,
              onSelected: () => onSelect(p.id),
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
            padding: const EdgeInsets.all(12), child: Text(l.kingComplete20)),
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_choiceMode) ...[
          Text(l.kingSelectorFormat(selector?.fullName ?? '-'),
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text(l.kingChooseSection,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final shown in shownSections) ...[
                  BrandChip(
                    label: shown.key == KingEngine.koz.key
                        ? _sectionLabel(shown.key)
                        : l.kingSectionPlayedFormat(_sectionLabel(shown.key),
                            playCounts[shown.key] ?? 0),
                    kind: BrandChipKind.player,
                    selected: shown.key == section.key,
                    onSelected: availableKeys.contains(shown.key)
                        ? () => setState(() => _selectedSectionKey = shown.key)
                        : null,
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        // Sabit modda bölüm adı başlıkta (Android); panelde tekrar yok.
        if (section.key == KingEngine.koz.key) ...[
          const SizedBox(height: 8),
          Text(l.kingTrumpTitle,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in const ['spades', 'hearts', 'diamonds', 'clubs'])
                BrandChip(
                  label: _suitLabel(s),
                  selected: _trump == s,
                  onSelected: () => setState(() => _trump = s),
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
                  PlayerAvatar(
                      label: p.initials, colorIndex: p.colorIndex, radius: 18),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text(p.fullName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w500))),
                  const SizedBox(width: 8),
                  IntStepper(
                    value: _counts[p.id] ?? 0,
                    min: 0,
                    max: 13,
                    onChanged: (v) => setState(() => _counts[p.id] = v),
                  ),
                ],
              ),
            ),
          if (_hasMismatch)
            Text(
                l.kingCountsExpected(section.expectedTotal,
                    _counts.values.fold(0, (a, b) => a + b)),
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ],
        if (section.kind == KingKind.selectOne) ...[
          Text(l.kingRifkiSelect,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          _playerChips(
              _rifkiSelectedId, (id) => setState(() => _rifkiSelectedId = id)),
          if (_choiceMode && selector != null) ...[
            const SizedBox(height: 12),
            Text(l.kingSelectorFormat(selector.fullName),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ],
        ],
        if (section.kind == KingKind.selectTwo) ...[
          Text(l.kingSoniki12,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          _playerChips(
              _sonIkiTwelfthId, (id) => setState(() => _sonIkiTwelfthId = id)),
          const SizedBox(height: 12),
          Text(l.kingSoniki13,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          _playerChips(_sonIkiThirteenthId,
              (id) => setState(() => _sonIkiThirteenthId = id)),
          if (_choiceMode) ...[
            const SizedBox(height: 12),
            Text(l.kingSelectorFormat(selector?.fullName ?? '-'),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ],
        ],
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _saveEnabled ? _save : null,
            icon: const Icon(Icons.check_rounded),
            label: Text(l.genericSaveHand),
          ),
        ),
      ],
    );
  }

  String _suitLabel(String s) => switch (s) {
        'spades' => widget.l.suitSpades,
        'hearts' => widget.l.suitHearts,
        'diamonds' => widget.l.suitDiamonds,
        _ => widget.l.suitClubs,
      };
}
