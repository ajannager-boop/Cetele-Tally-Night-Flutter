import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/widgets/common_widgets.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:cetele/features/tavla/tavla_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Tavla giriş paneli (§4.7 + §5 Giriş panelleri).
///
/// Reuse: `TavlaEngine.pointsFor`, `TavlaEngine.pointsFromConfig`,
/// `TavlaEngine.cubeValues` for scoring. Giriş: kazanır + tip + küp;
/// kaybeden 0. Panel her turda ValueKey ile yeniden kurulur, undo sonrası
/// restoreMeta uygulanır.
class TavlaPanel extends StatefulWidget {
  const TavlaPanel({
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
  State<TavlaPanel> createState() => _TavlaPanelState();
}

class _TavlaPanelState extends State<TavlaPanel> {
  static const _cubeValues = [1, 2, 4, 8, 16, 32, 64];
  static const _typeOptions = [TavlaEngine.typeNormal, TavlaEngine.typeMars];

  int? _winnerId;
  String _type = TavlaEngine.typeNormal;
  int _cube = 1;
  bool _drop = false;

  @override
  void initState() {
    super.initState();
    _applyRestore();
  }

  /// Undo sonrası dolu form (§5): geri alınan elin meta'su geri yüklenir.
  void _applyRestore() {
    final meta = widget.restoreMeta;
    if (meta == null) return;
    final winner = int.tryParse(meta['winner'] ?? '');
    if (winner != null && widget.players.any((p) => p.id == winner)) {
      _winnerId = winner;
    }
    final type = meta['type'];
    if (type != null && _typeOptions.contains(type)) {
      _type = type;
    }
    final cube = int.tryParse(meta['cube'] ?? '');
    if (cube != null && _cubeValues.contains(cube)) {
      _cube = cube;
    }
    _drop = meta['deadCube'] == '1';
  }

  bool get _saveEnabled => _winnerId != null && _winnerId! >= 0;

  Map<int, int> _computeScores() {
    final playerIds = widget.players.map((p) => p.id).toList();
    // drop ise cube 1 (normal baz = 1); tip normal, küp 1
    final effectiveCube = _drop ? 1 : _cube;
    final effectiveType = _drop ? TavlaEngine.typeNormal : _type;
    final points = TavlaEngine.pointsFor(effectiveType, effectiveCube);
    final scores = <int, int>{
      for (final id in playerIds) id: 0,
    };
    scores[_winnerId!] = points;
    return scores;
  }

  Map<String, String> _buildMeta() => {
        'winner': _winnerId?.toString() ?? '',
        'type': _type,
        'cube': _cube.toString(),
        'deadCube': _drop ? '1' : '0',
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
              key: ValueKey('tavla-winner-$_winnerId'),
              initialValue: _winnerId,
              decoration: InputDecoration(labelText: l.bidder),
              items: [
                const DropdownMenuItem<int?>(value: null, child: Text('-')),
                ...widget.players.map((p) => DropdownMenuItem<int?>(
                    value: p.id, child: Text(p.fullName))),
              ],
              onChanged: (v) => setState(() => _winnerId = v),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              key: ValueKey('tavla-type-$_type'),
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Tip'),
              items: _typeOptions
                  .map((t) => DropdownMenuItem<String>(
                      value: t, child: Text(_typeLabel(t))))
                  .toList(),
              onChanged: (v) => setState(() => _type = v ?? _type),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<int>(
              key: ValueKey('tavla-cube-$_cube'),
              initialValue: _cube,
              decoration: const InputDecoration(labelText: 'Küp'),
              items: _cubeValues
                  .map((v) => DropdownMenuItem<int>(value: v, child: Text('$v')))
                  .toList(),
              onChanged: (v) => setState(() => _cube = v ?? _cube),
            ),
            CheckboxListTile(
              title: const Text('Pas (küp yok)'),
              value: _drop,
              onChanged: (v) => setState(() => _drop = v ?? false),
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

  String _typeLabel(String type) => type == TavlaEngine.typeMars ? 'Mars' : 'Normal';
}
