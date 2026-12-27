import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/widgets/common_widgets.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Tavla giriş paneli (§4.7 + §5 Giriş panelleri).
///
/// Reuse: `TavlaEngine.pointsFor`, `TavlaEngine.pointsFromConfig`,
/// `TavlaRules`, `TavlaPoints` for scoring; config stores cube, katmerli, crawford.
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
  // TODO: Tavla girişi için tahmin/puan girişi UI
  // TavlaEngine.pointsFor kullanılacak; panel her turda ValueKey ile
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