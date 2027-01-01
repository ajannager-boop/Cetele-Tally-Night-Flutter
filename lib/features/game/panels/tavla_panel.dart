import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/widgets/common_widgets.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:cetele/features/tavla/tavla_engine.dart';
import 'package:material_ui/material_ui.dart';

/// Tavla giriş paneli (§4.7). Android paneliyle aynı akış:
/// kazanan çiplerle seçilir (ön seçim yok), tip çipleri config'e göre
/// (katmerli yalnız açıksa, pas yalnız küp açık ve kilitli değilse),
/// küp seçici yalnız küp açık ve kilitli değilken görünür.
///
/// Eski oturum fallback'i: cube/katmerli/crawford anahtarları yoksa üçü
/// de açık (yeni varsayılan geleneksel üçü kapalı). Crawford/ölü küp
/// toplamlar + oynanmış Crawford elinden türetilir; kilitliyken küp 1,
/// pas yok, meta'ya crawford=1/deadCube=1 yazılır (aksi halde anahtar
/// yok). Pas bir tiptir: puan = normal baz × teklif öncesi küp.
class TavlaPanel extends StatefulWidget {
  const TavlaPanel({
    super.key,
    required this.players,
    required this.config,
    required this.l,
    required this.onSave,
    this.roundIndex = 0,
    this.totalsByPlayerId = const {},
    this.crawfordPlayed = false,
    this.restoreMeta,
  });

  final List<PlayerRecord> players;
  final Map<String, String> config;
  final AppLocalizations l;
  final void Function(Map<int, int> scores, Map<String, String> meta) onSave;
  final int roundIndex;
  final Map<int, int> totalsByPlayerId;
  final bool crawfordPlayed;
  final Map<String, String>? restoreMeta;

  @override
  State<TavlaPanel> createState() => _TavlaPanelState();
}

class _TavlaPanelState extends State<TavlaPanel> {
  int? _winnerId;
  String _type = TavlaEngine.typeNormal;
  int _cube = 1;

  TavlaRules get _rules => TavlaEngine.rulesFromConfig(widget.config);
  TavlaPoints get _points => TavlaEngine.pointsFromConfig(widget.config);

  int get _target => widget.config['endMode'] == 'target'
      ? (int.tryParse(widget.config['endValue'] ?? '') ?? 0)
      : 0;

  bool get _bothAtMatchPoint =>
      _target > 1 &&
      widget.players
              .where((p) => (widget.totalsByPlayerId[p.id] ?? 0) == _target - 1)
              .length >=
          2;

  bool get _deadCubeGame => _rules.crawford && _rules.cube && _bothAtMatchPoint;

  bool get _crawfordGame =>
      _rules.crawford &&
      _rules.cube &&
      _target > 1 &&
      !_bothAtMatchPoint &&
      !widget.crawfordPlayed &&
      widget.players
          .any((p) => (widget.totalsByPlayerId[p.id] ?? 0) == _target - 1);

  bool get _cubeLocked => _crawfordGame || _deadCubeGame;
  int get _effectiveCube => _cubeLocked || !_rules.cube ? 1 : _cube;

  List<String> get _typeOptions => [
        TavlaEngine.typeNormal,
        TavlaEngine.typeMars,
        if (_rules.katmerli) TavlaEngine.typeKatmerli,
        if (_rules.cube && !_cubeLocked) TavlaEngine.typeDrop,
      ];

  @override
  void initState() {
    super.initState();
    _applyRestore();
    if (!_typeOptions.contains(_type)) _type = TavlaEngine.typeNormal;
  }

  void _applyRestore() {
    final meta = widget.restoreMeta;
    if (meta == null) return;
    final winner = int.tryParse(meta['winner'] ?? '');
    if (winner != null && widget.players.any((p) => p.id == winner)) {
      _winnerId = winner;
    }
    final type = meta['type'];
    if (type != null && TavlaEngine.types.contains(type)) {
      _type = type;
    }
    final cube = int.tryParse(meta['cube'] ?? '');
    if (cube != null && TavlaEngine.cubeValues.contains(cube)) {
      _cube = cube;
    }
  }

  bool get _saveEnabled => _winnerId != null;

  int get _winnerPoints =>
      TavlaEngine.pointsFor(_type, _effectiveCube, _points);

  Map<int, int> _computeScores() => {
        for (final p in widget.players)
          p.id: p.id == _winnerId ? _winnerPoints : 0,
      };

  Map<String, String> _buildMeta() => {
        'winner': _winnerId.toString(),
        'type': _type,
        'cube': _effectiveCube.toString(),
        if (_crawfordGame) 'crawford': '1',
        if (_deadCubeGame) 'deadCube': '1',
      };

  String _typeLabel(String type) => switch (type) {
        TavlaEngine.typeMars => widget.l.tavlaTypeMars,
        TavlaEngine.typeKatmerli => widget.l.tavlaTypeKatmerli,
        TavlaEngine.typeDrop => widget.l.tavlaTypeDrop,
        _ => widget.l.tavlaTypeNormal,
      };

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.tavlaWinnerTitle,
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
                selected: _winnerId == p.id,
                onSelected: () => setState(() => _winnerId = p.id),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(l.tavlaTypeTitle,
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final t in _typeOptions)
              BrandChip(
                label: _typeLabel(t),
                selected: _type == t,
                onSelected: () => setState(() => _type = t),
              ),
          ],
        ),
        if (_type == TavlaEngine.typeDrop) ...[
          const SizedBox(height: 8),
          Text(l.tavlaDropHint,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
        if (_rules.cube && !_cubeLocked) ...[
          const SizedBox(height: 12),
          Text(
              _type == TavlaEngine.typeDrop
                  ? l.tavlaDropCubeTitle
                  : l.tavlaCubeTitle,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final v in TavlaEngine.cubeValues)
                BrandChip(
                  label: '$v',
                  selected: _cube == v,
                  onSelected: () => setState(() => _cube = v),
                ),
            ],
          ),
        ],
        if (_cubeLocked) ...[
          const SizedBox(height: 12),
          Text(_deadCubeGame ? l.tavlaDeadCubeNote : l.tavlaCrawfordNote,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600)),
        ],
        const SizedBox(height: 12),
        Text(l.tavlaPointsFormat(_winnerPoints),
            style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        if (!_saveEnabled) PanelHint(l.saveSelectWinner),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            icon: const Icon(Icons.check_rounded),
            onPressed: _saveEnabled
                ? () => widget.onSave(_computeScores(), _buildMeta())
                : null,
            label: Text(l.genericSaveHand),
          ),
        ),
      ],
    );
  }
}
