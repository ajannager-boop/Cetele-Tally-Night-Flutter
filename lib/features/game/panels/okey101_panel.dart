import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/widgets/common_widgets.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// 101 Okey giriş paneli (§4.3 + §5 Giriş panelleri).
///
/// Reuse: `TileOkeyScoring.score101` for scoring; config stores finish type,
/// indicator, joker, remaining counts, drop profile.
class Okey101Panel extends StatefulWidget {
  const Okey101Panel({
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
  State<Okey101Panel> createState() => _Okey101PanelState();
}

class _Okey101PanelState extends State<Okey101Panel> {
  // TODO: 101 Okey girişi için tahmin/puan girişi UI
  // TileOkeyScoring.score101 kullanılacak; panel her turda ValueKey ile
  // yeniden kurulur, undo sonrası restoreMeta uygulanır.

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    final total = <int, int>{}; // playerId -> score
    return BrandCard(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.currentSection(''),
                style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            ...widget.players.map((p) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      PlayerAvatar(label: p.initials, colorIndex: p.colorIndex),
                      const SizedBox(width: 10),
                      Expanded(child: Text(p.fullName)),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 80,
                        child: IntStepper(
                          value: total[p.id] ?? 0,
                          min: 0,
                          max: 500,
                          onChanged: (v) =>
                              setState(() => total[p.id] = v),
                        ),
                      ),
                    ],
                  ),
                )),
            const Divider(),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => widget.onSave(total, widget.restoreMeta != null ? {'restored': '1'} : {}),
                child: Text(l.saveRound),
              ),
            ),
          ],
        ),
      ),
    );
  }
}