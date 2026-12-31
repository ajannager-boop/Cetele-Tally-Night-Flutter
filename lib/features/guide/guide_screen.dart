import 'package:material_ui/material_ui.dart';

import '../../core/model/game_type.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_background.dart';
import '../../core/widgets/adaptive.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/game_name.dart';
import '../../l10n/generated/app_localizations.dart';

/// Rehber: oyun rozeti + glif, geniş ekranda iki sütun, tek kart açık.
/// Başlık kuralı Android birebir: ':' ile biten, ≤32 karakter, noktasız satır
/// altın bölüm başlığı olur ve ':' düşer.
class GuideScreen extends StatefulWidget {
  const GuideScreen({super.key});

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  GameType? _open;

  String _body(AppLocalizations l10n, GameType type) => switch (type) {
        GameType.kut => l10n.guideKut,
        GameType.king => l10n.guideKing,
        GameType.okey101 => l10n.guideOkey101,
        GameType.okeyClassic => l10n.guideClassicOkey,
        GameType.batak => l10n.guideBatak,
        GameType.pisti => l10n.guidePisti,
        GameType.tavla => l10n.guideTavla,
        GameType.custom => l10n.guideKut,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    const types = [
      GameType.kut,
      GameType.king,
      GameType.okey101,
      GameType.okeyClassic,
      GameType.batak,
      GameType.pisti,
      GameType.tavla,
    ];
    final wide = Adaptive.isWide(context);
    final step = wide ? 2 : 1;
    final rows = <List<GameType>>[
      for (var i = 0; i < types.length; i += step)
        types.sublist(i, (i + step).clamp(0, types.length)),
    ];

    Widget card(GameType type) {
      final open = _open == type;
      return BrandCard(
        onTap: () => setState(() => _open = open ? null : type),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              GradientBadge(
                colors: gameAccent(type),
                size: 52,
                child: GameGlyph(type: type, size: 34),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(gameNameOf(l10n, type),
                    style: theme.textTheme.titleLarge),
              ),
              Icon(
                open
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                color: BrandColors.gold,
              ),
            ]),
            if (open) ...[
              const SizedBox(height: 8),
              for (final raw in _body(l10n, type).split('\n'))
                if (raw.trim().isNotEmpty)
                  Builder(builder: (context) {
                    final line = raw.trim();
                    final isHeading = line.endsWith(':') &&
                        line.length <= 32 &&
                        !line.contains('.');
                    return Padding(
                      padding:
                          EdgeInsets.only(bottom: 6, top: isHeading ? 8 : 0),
                      child: isHeading
                          ? Text(
                              line.substring(0, line.length - 1),
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: BrandColors.gold,
                                fontWeight: FontWeight.w700,
                              ),
                            )
                          : Text(line, style: theme.textTheme.bodyMedium),
                    );
                  }),
            ],
          ],
        ),
      );
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: BrandAppBar(title: l10n.guideTitle, backTooltip: l10n.commonBack),
      body: BrandBackground(
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.only(top: 64),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final row in rows) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: card(row.first)),
                        if (wide) ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: row.length > 1
                                ? card(row[1])
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
