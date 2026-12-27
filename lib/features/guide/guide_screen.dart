import 'package:material_ui/material_ui.dart';

import '../../core/theme/brand_background.dart';
import '../../core/widgets/common_widgets.dart';
import '../../l10n/generated/app_localizations.dart';

/// Rehber (§5): 7 oyun akordeonu, aynı anda tek kart açık.
/// `:` ile biten satırlar altın bölüm başlığı olarak çizilir.
class GuideScreen extends StatefulWidget {
  const GuideScreen({super.key});

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  int? _openIndex;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final entries = <(String, String)>[
      (l10n.gameNameKut, l10n.guideKut),
      (l10n.gameNameKing, l10n.guideKing),
      (l10n.gameNameOkey101, l10n.guideOkey101),
      (l10n.gameNameClassicOkey, l10n.guideClassicOkey),
      (l10n.gameNameBatak, l10n.guideBatak),
      (l10n.gameNamePisti, l10n.guidePisti),
      (l10n.gameNameTavla, l10n.guideTavla),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.guideTitle)),
      body: BrandBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: entries.length,
                itemBuilder: (context, index) {
                  final open = _openIndex == index;
                  final (title, body) = entries[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: BrandCard(
                      onTap: () =>
                          setState(() => _openIndex = open ? null : index),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(children: [
                            Expanded(
                              child: Text(title,
                                  style: theme.textTheme.titleMedium),
                            ),
                            Icon(open
                                ? Icons.expand_less
                                : Icons.expand_more),
                          ]),
                          if (open) ...[
                            const SizedBox(height: 8),
                            for (final line in body.split('\n'))
                              Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: line.endsWith(':')
                                    ? Text(
                                        line,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                          color: theme.colorScheme.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      )
                                    : Text(line,
                                        style: theme.textTheme.bodyMedium),
                              ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
