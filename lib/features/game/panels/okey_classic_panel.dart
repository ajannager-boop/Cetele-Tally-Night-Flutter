import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/widgets/common_widgets.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Klasik Okey giriş paneli (§4.4 + §5 Giriş panelleri).
///
/// Reuse: `TileOkeyScoring.scoreClassic` for scoring; config stores finish type,
/// indicator, drop profile, teams.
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
  // TODO: Klasik Okey girişi için tahmin/puan girişi UI
  // TileOkeyScoring.scoreClassic kullanılacak; panel her turda ValueKey ile
  // yeniden kurulur, undo sonrası restoreMeta uygulanır.

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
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
                          value: 0,
                          min: 0,
                          max: 100,
                          onChanged: (_) {}),
                      ),
                    ],
                  ),
                )),
            const Divider(),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {},
                child: Text(l.saveRound),
              ),
            ),
          ],
        ),
      ),
    );
  }
}