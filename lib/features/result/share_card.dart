import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/model/game_definitions.dart';
import '../../core/model/game_type.dart';
import '../../core/model/player.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../l10n/generated/app_localizations.dart';
import '../home/home_screen.dart' show gameDisplayName;

/// Android ScoreShare.buildScoreBitmap paritesi: 1080px genişliğinde
/// gece masası skor kartı. Widget 540dp çizilir, yakalama 2x yapılır.
class ScoreShareCard extends StatelessWidget {
  const ScoreShareCard({
    super.key,
    required this.type,
    required this.config,
    required this.players,
    required this.totals,
    this.dateText,
  });
  final GameType type;
  final Map<String, String> config;
  final List<PlayerRecord> players;
  final Map<int, int> totals;
  final String? dateText;

  static const width = 540.0;
  static double heightFor(int rows) => 200 + 60.0 * rows + 70;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ids = players.map((p) => p.id).toList();
    final winners = GameDefinitions.winners(type, config, ids, totals);
    final ranking = GameDefinitions.ranking(type, config, ids, totals);
    final displayed = GameDefinitions.displayedTotals(type, config, totals);
    // Takım oyununda kart bireysel değil takım sıralaması gösterir;
    // eşli taraf skoru iki oyuncuda da yazılı olduğundan bireysel
    // sıralama yanıltıcıydı.
    final teams = GameDefinitions.isTeams(type, config) && ids.length == 4;
    final offset = GameDefinitions.startOffset(type, config);
    final teamScores = teams
        ? GameDefinitions.teamScores(type, config, ids, totals).map((k, v) =>
            MapEntry(
                k,
                v +
                    (type == GameType.okeyClassic &&
                            config['teamScoring'] == 'team'
                        ? offset
                        : 0)))
        : const <int, int>{};
    final teamOrder = [0, 1]..sort((a, b) {
        final va = teamScores[a] ?? 0;
        final vb = teamScores[b] ?? 0;
        return GameDefinitions.winnerHighest(type, config)
            ? vb.compareTo(va)
            : va.compareTo(vb);
      });
    String teamName(int team) => '${l10n.teamLabel(team + 1)} · ${[
          for (var i = 0; i < players.length; i++)
            if (GameDefinitions.teamOf(i) == team) players[i].fullName,
        ].join(' & ')}';
    final rows = <({String name, int score, bool winner})>[
      if (teams)
        for (final team in teamOrder)
          (
            name: teamName(team),
            score: teamScores[team] ?? 0,
            winner: [
              for (var i = 0; i < players.length; i++)
                if (GameDefinitions.teamOf(i) == team) players[i].id,
            ].any(winners.contains),
          )
      else
        for (final id in ranking)
          (
            name: players.firstWhere((p) => p.id == id).fullName,
            score: displayed[id] ?? 0,
            winner: winners.contains(id),
          ),
    ];
    final winnerNames = players
        .where((p) => winners.contains(p.id))
        .map((p) => p.fullName)
        .join(', ');
    final title =
        type == GameType.custom && (config['name']?.isNotEmpty ?? false)
            ? config['name']!
            : gameDisplayName(l10n, type);

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: Container(
        width: width,
        height: heightFor(rows.length),
        color: BrandColors.night,
        child: Stack(children: [
          const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: ColoredBox(
                  color: BrandColors.gold, child: SizedBox(height: 7))),
          Positioned.fill(
            child: CustomPaint(
              painter: _ShareTallyPainter(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(30, 34, 30, 25),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(children: [
                    GradientBadge(
                      colors: gameAccent(type),
                      size: 52,
                      child: GameGlyph(type: type, size: 32),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontFamily: 'serif',
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: BrandColors.cream)),
                    ),
                  ]),
                  const SizedBox(height: 14),
                  Text(
                    winners.isEmpty
                        ? '🏆 ${l10n.tieResult}'
                        : '🏆 ${l10n.shareWinnerFormat(winnerNames)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: BrandColors.gold),
                  ),
                  if (dateText != null) ...[
                    const SizedBox(height: 6),
                    Text(dateText!,
                        style: TextStyle(
                            fontSize: 18,
                            color: BrandColors.cream.withValues(alpha: .75))),
                  ],
                  const Spacer(),
                  Row(children: [
                    Expanded(
                        child: Text(
                            teams
                                ? l10n.shareColumnTeam
                                : l10n.shareColumnPlayer,
                            style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                                color: BrandColors.gold))),
                    Text(l10n.shareColumnScore,
                        style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: BrandColors.gold)),
                  ]),
                  const SizedBox(height: 8),
                  Divider(
                      height: 1,
                      color: BrandColors.gold.withValues(alpha: .43)),
                  for (final (index, row) in rows.indexed)
                    SizedBox(
                      height: 60,
                      child: Row(children: [
                        SizedBox(
                          width: 55,
                          child: Text('${index + 1}',
                              style: const TextStyle(
                                  fontSize: 23,
                                  fontWeight: FontWeight.bold,
                                  color: BrandColors.gold)),
                        ),
                        Expanded(
                          child: Text(
                            row.winner ? '🏆 ${row.name}' : row.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 23,
                                fontWeight: row.winner
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: row.winner
                                    ? BrandColors.gold
                                    : BrandColors.cream),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text('${row.score}',
                            style: TextStyle(
                                fontSize: 23,
                                fontWeight: row.winner
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: row.winner
                                    ? BrandColors.gold
                                    : BrandColors.cream)),
                      ]),
                    ),
                  const Spacer(),
                  Text(l10n.shareFooter,
                      style: const TextStyle(
                          fontSize: 17, color: BrandColors.gold)),
                ]),
          ),
        ]),
      ),
    );
  }
}

class _ShareTallyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    drawTallyMarks(canvas, Offset(size.width * 0.82, size.height - 92), 0.55,
        BrandColors.cream.withValues(alpha: .07));
  }

  @override
  bool shouldRepaint(_ShareTallyPainter old) => false;
}

/// RepaintBoundary'den 1080px genişliğinde PNG üretir.
Future<Uint8List?> captureShareCardPng(GlobalKey boundaryKey) async {
  final context = boundaryKey.currentContext;
  if (context == null) return null;
  final boundary = context.findRenderObject() as RenderRepaintBoundary?;
  if (boundary == null) return null;
  final ratio = boundary.size.width > 0
      ? (1080 / boundary.size.width).clamp(1.0, 8.0)
      : 2.0;
  final image = await boundary.toImage(pixelRatio: ratio);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data?.buffer.asUint8List();
}

/// Kart önizlemesi + PNG paylaşımı; paylaşım başarısızsa metin panoya.
Future<void> showScoreShareDialog(
  BuildContext context, {
  required GameType type,
  required Map<String, String> config,
  required List<PlayerRecord> players,
  required Map<int, int> totals,
  required String fallbackText,
  String? dateText,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final boundaryKey = GlobalKey();
  var sharing = false;
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.shareChooserTitle),
      content: SingleChildScrollView(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: RepaintBoundary(
            key: boundaryKey,
            child: ScoreShareCard(
              type: type,
              config: config,
              players: players,
              totals: totals,
              dateText: dateText,
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: Text(l10n.commonCancel),
        ),
        FilledButton.icon(
          icon: const Icon(Icons.share_rounded),
          label: Text(l10n.shareResult),
          onPressed: () async {
            if (sharing) return;
            sharing = true;
            Uint8List? png;
            try {
              png = await captureShareCardPng(boundaryKey);
            } catch (_) {
              png = null;
            }
            var shared = false;
            var dismissed = false;
            if (png != null) {
              try {
                final result = await SharePlus.instance.share(ShareParams(
                  files: [
                    XFile.fromData(png,
                        name: 'cetele-skor.png', mimeType: 'image/png')
                  ],
                  text: fallbackText,
                ));
                dismissed = result.status == ShareResultStatus.dismissed;
                shared = !dismissed &&
                    result.status != ShareResultStatus.unavailable;
              } catch (_) {
                shared = false;
              }
            }
            // İptal pano ezmez; yalnız gerçek hata/desteksizlik fallback.
            if (!shared && !dismissed) {
              await Clipboard.setData(ClipboardData(text: fallbackText));
              if (dialogContext.mounted) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                    SnackBar(content: Text(l10n.copiedClipboard)));
              }
            }
            if (dialogContext.mounted) Navigator.pop(dialogContext);
          },
        ),
      ],
    ),
  );
}
