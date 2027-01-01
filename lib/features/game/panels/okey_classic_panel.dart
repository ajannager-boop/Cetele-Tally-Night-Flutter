import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/widgets/common_widgets.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:cetele/features/okey/tile_okey_scoring.dart';
import 'package:material_ui/material_ui.dart';

/// Klasik Okey giriş paneli (§4.4). Android paneliyle aynı akış:
/// bitiren ve gösteren çiplerle seçilir (ikisi de "yok" olabilir, ön
/// seçim yok), bitiş tipi yalnız bitiren varken görünür, doğrulama yok.
///
/// Eski oturum fallback'leri: indicator yoksa açık, teamScoring yoksa
/// eski eşli hesap, dropProfile yoksa 2/4 (custom ise dropBase çözülür).
/// Meta Android formatı: finisher?/finishType/indicator?/dropProfile.
class OkeyClassicPanel extends StatefulWidget {
  const OkeyClassicPanel({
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
  State<OkeyClassicPanel> createState() => _OkeyClassicPanelState();
}

class _OkeyClassicPanelState extends State<OkeyClassicPanel> {
  static const _finishTypes = [
    TileOkeyScoring.classicNormal,
    TileOkeyScoring.classicOkey,
    TileOkeyScoring.classicPairs,
    TileOkeyScoring.classicPairsOkey,
  ];

  int? _finisherId;

  /// Bitiren (ya da "Bitiren yok") açıkça seçilmeden kaydedilemez.
  bool _finisherChosen = false;
  int? _indicatorId;
  String _finishType = TileOkeyScoring.classicNormal;

  bool get _indicatorEnabled => (widget.config['indicator'] ?? 'on') == 'on';

  String get _resolvedDropProfile {
    final raw = widget.config['dropProfile'] ?? '2/4';
    return raw == 'custom' ? 'custom:${widget.config['dropBase'] ?? '2'}' : raw;
  }

  @override
  void initState() {
    super.initState();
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
    final indicator = int.tryParse(meta['indicator'] ?? '');
    if (indicator != null && widget.players.any((p) => p.id == indicator)) {
      _indicatorId = indicator;
    }
    final finishType = meta['finishType'];
    if (finishType != null && _finishTypes.contains(finishType)) {
      _finishType = finishType;
    }
  }

  Map<int, int> _computeScores() {
    final playerIds = widget.players.map((p) => p.id).toList();
    final teams = widget.config['mode'] == 'teams' && playerIds.length == 4;
    final result = TileOkeyScoring.scoreClassic(
      finisherId: _finisherId,
      finishType: _finishType,
      indicatorId: _indicatorEnabled ? _indicatorId : null,
      seatPlayerIds: playerIds,
      dropProfile: _resolvedDropProfile,
      teams: teams,
      indicatorPoints: int.tryParse(widget.config['indicatorPoints'] ?? '') ??
          TileOkeyScoring.indicatorPenalty,
      // Anahtar yoksa eski eşli hesap; yalnız açıkça team yeni hesap.
      legacyTeamScoring: widget.config['teamScoring'] != 'team',
    );
    return {for (final id in playerIds) id: result[id] ?? 0};
  }

  Map<String, String> _buildMeta() => {
        if (_finisherId != null) 'finisher': _finisherId.toString(),
        'finishType': _finishType,
        if (_indicatorEnabled && _indicatorId != null)
          'indicator': _indicatorId.toString(),
        'dropProfile': _resolvedDropProfile,
      };

  String _finishTypeLabel(String type) => switch (type) {
        TileOkeyScoring.classicNormal => widget.l.okeyFinishNormal,
        TileOkeyScoring.classicOkey => widget.l.okeyFinishOkey,
        TileOkeyScoring.classicPairs => widget.l.okeyClassicFinishPairs,
        _ => widget.l.okeyClassicFinishPairsOkey,
      };

  Widget _playerChips({
    required String noneLabel,
    required int? selected,
    required ValueChanged<int?> onSelect,
  }) =>
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          BrandChip(
            label: noneLabel,
            kind: BrandChipKind.player,
            selected: selected == null,
            onSelected: () => onSelect(null),
          ),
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
        _playerChips(
          noneLabel: l.okeyNoFinisher,
          selected: _finisherChosen ? _finisherId : -1,
          onSelect: (id) => setState(() {
            _finisherId = id;
            _finisherChosen = true;
          }),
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
        if (_indicatorEnabled) ...[
          const SizedBox(height: 12),
          Text(l.okeyIndicatorSelect,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          _playerChips(
            noneLabel: l.genericNone,
            selected: _indicatorId,
            onSelect: (id) => setState(() => _indicatorId = id),
          ),
        ],
        const SizedBox(height: 12),
        BrandCard(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final p in widget.players) ...[
                if (p != widget.players.first) const SizedBox(height: 4),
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
          ),
        ),
        const SizedBox(height: 12),
        if (!_finisherChosen) PanelHint(l.saveSelectFinisher),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            icon: const Icon(Icons.check_rounded),
            onPressed: _finisherChosen
                ? () => widget.onSave(_computeScores(), _buildMeta())
                : null,
            label: Text(l.genericSaveHand),
          ),
        ),
      ],
    );
  }
}
