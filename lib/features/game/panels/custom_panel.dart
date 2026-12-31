import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/widgets/common_widgets.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Özel oyun giriş paneli (§5 Giriş panelleri / özel oyun).
///
/// Özel oyunların kuraları dışarıdan tanımlanır (CustomGame/config), bu yüzden
/// paneli dynamik: her oyuncu için bir skor stepperi, kaydet sırasında mevcut
/// config'teki quick presetlere (başlık|puan) ve özgür metne izin verilir.
class CustomPanel extends StatefulWidget {
  const CustomPanel({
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
  State<CustomPanel> createState() => _CustomPanelState();
}

class _CustomPanelState extends State<CustomPanel> {
  final Map<int, int> _scores = {};

  @override
  void initState() {
    super.initState();
    _applyRestore();
  }

  /// Undo sonrası dolu form (§5): geri alınan elin skorları geri yüklenir.
  void _applyRestore() {
    final meta = widget.restoreMeta;
    if (meta == null) return;
    final scores = meta['scores'];
    if (scores == null || scores.isEmpty) return;
    for (final part in scores.split(',')) {
      final seg = part.split(':');
      if (seg.length != 2) continue;
      final id = int.tryParse(seg[0]);
      final v = int.tryParse(seg[1]);
      if (id != null && v != null && widget.players.any((p) => p.id == id)) {
        _scores[id] = v;
      }
    }
  }

  /// Kaydet tüm oyuncuları kapsar: dokunulmamış oyuncu 0 ile yazılır,
  /// el kısmi skorlu kalmaz.
  Map<int, int> _allScores() =>
      {for (final p in widget.players) p.id: _scores[p.id] ?? 0};

  Map<String, String> _buildMeta() => {
        'scores':
            _allScores().entries.map((e) => '${e.key}:${e.value}').join(','),
      };

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...widget.players.map((p) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  PlayerAvatar(label: p.initials, colorIndex: p.colorIndex),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Text(p.fullName,
                          maxLines: 1, overflow: TextOverflow.ellipsis)),
                  const SizedBox(width: 10),
                  IntStepper(
                    value: _scores[p.id] ?? 0,
                    min: -1000000,
                    max: 1000000,
                    onChanged: (v) => setState(() => _scores[p.id] = v),
                  ),
                ],
              ),
            )),
        const Divider(),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            icon: const Icon(Icons.check_rounded),
            onPressed: () => widget.onSave(_allScores(), _buildMeta()),
            label: Text(l.genericSaveHand),
          ),
        ),
      ],
    );
  }
}
