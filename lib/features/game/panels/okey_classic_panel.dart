import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/widgets/common_widgets.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:cetele/features/okey/tile_okey_scoring.dart';
import 'package:material_ui/material_ui.dart';

/// Klasik Okey giriş paneli (§4.4 + §5 Giriş panelleri).
///
/// Reuse: `TileOkeyScoring.scoreClassic` for scoring. Giriş: bitiren (opsiyonel)
/// ve bitiş tipi (normal/okey/pairs/pairs_okey). Gösterge pre-selection'i
/// atlanır (Paket 9 rule).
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
  String _finishType = TileOkeyScoring.classicNormal;

  @override
  void initState() {
    super.initState();
    _applyRestore();
  }

  /// Undo sonrası dolu form (§5): geri alınan elin meta'su geri yüklenir.
  void _applyRestore() {
    final meta = widget.restoreMeta;
    if (meta == null) return;
    final finisher = int.tryParse(meta['finisherId'] ?? '');
    if (finisher != null && widget.players.any((p) => p.id == finisher)) {
      _finisherId = finisher;
    }
    final finishType = meta['finishType'];
    if (finishType != null && _finishTypes.contains(finishType)) {
      _finishType = finishType;
    }
  }

  bool get _saveEnabled => _finisherId == null || _finisherId! >= 0;

  Map<int, int> _computeScores() {
    final playerIds = widget.players.map((p) => p.id).toList();
    final teams = widget.config['mode'] == 'teams' && playerIds.length == 4;
    final result = TileOkeyScoring.scoreClassic(
      finisherId: _finisherId,
      finishType: _finishType,
      indicatorId: null,
      seatPlayerIds: playerIds,
      dropProfile: widget.config['dropProfile'] ?? '2/4',
      teams: teams,
      legacyTeamScoring: false,
    );
    return {for (final id in playerIds) id: result[id] ?? 0};
  }

  Map<String, String> _buildMeta() => {
        'finisherId': _finisherId?.toString() ?? '',
        'finishType': _finishType,
      };

  String _finishTypeLabel(String type) => switch (type) {
        TileOkeyScoring.classicNormal => 'Normal',
        TileOkeyScoring.classicOkey => 'Okey',
        TileOkeyScoring.classicPairs => 'Çift',
        _ => 'Çift okey',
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
              key: ValueKey('okeyclassic-finisher-$_finisherId'),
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
              key: ValueKey('okeyclassic-finish-$_finishType'),
              initialValue: _finishType,
              decoration: const InputDecoration(labelText: 'Bitiş tipi'),
              items: _finishTypes
                  .map((t) => DropdownMenuItem<String>(
                      value: t, child: Text(_finishTypeLabel(t))))
                  .toList(),
              onChanged: (v) => setState(() => _finishType = v ?? _finishType),
            ),
            const Divider(),
            const SizedBox(height: 12),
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
