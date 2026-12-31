import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_background.dart';
import '../../core/widgets/common_widgets.dart';
import '../../l10n/generated/app_localizations.dart';
import '../account/profile_service.dart';
import '../home/home_screen.dart' show formatActiveGameDate;
import 'sharing_models.dart';
import 'sharing_service.dart';
import 'sharing_widgets.dart';

/// İzleyici oyun ekranı (§5.2): salt okunur canlı toplamlar + eller,
/// bitince final skor tablosu süresiz görünür. Skor girişi kontrolleri
/// hiç yoktur; sahip el girdikçe listener ile güncellenir.
class SharedGameScreen extends ConsumerWidget {
  const SharedGameScreen({super.key, required this.tag});

  final GameTag tag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final sharedAsync = ref.watch(sharedSessionProvider(tag.sessionId));
    final roundsAsync = ref.watch(sharedRoundsProvider(tag.sessionId));
    final title = sharedGameTitle(l10n, tag.gameType, tag.gameName);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: BrandAppBar(title: title, backTooltip: l10n.commonBack),
      body: BrandBackground(
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.only(top: 64),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
              child: sharedAsync.when(
                loading: () => const BrandLoading(),
                // İzin/zaman aşımı/ağ hatası geri alma değildir:
                // gerçek tombstone kuralca kabul edene okunur ve
                // data dalında "sona erdi" gösterir. Hata durumunda
                // yanlış "sahip geri aldı" deme, yeniden deneme sun.
                error: (error, stack) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Semantics(
                          liveRegion: true, child: Text(l10n.loadingError)),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        key: const ValueKey('shared-retry'),
                        onPressed: () {
                          ref.invalidate(sharedSessionProvider(tag.sessionId));
                          ref.invalidate(sharedRoundsProvider(tag.sessionId));
                        },
                        icon: const Icon(Icons.refresh_rounded),
                        label: Text(l10n.commonRetry),
                      ),
                    ],
                  ),
                ),
                data: (shared) {
                  if (shared == null) {
                    // Ayna belgesi henüz yok (sahip uygulamayı açınca
                    // yeniden yazılır): geri alma sayma, bekliyor göster.
                    return SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          EmptyState(
                            key: const ValueKey('shared-waiting'),
                            icon: Icons.hourglass_empty_rounded,
                            message: l10n.sharedWaiting,
                            subtitle: l10n.sharedWaitingBody,
                          ),
                          FilledButton.icon(
                            key: const ValueKey('shared-retry'),
                            onPressed: () {
                              ref.invalidate(
                                  sharedSessionProvider(tag.sessionId));
                              ref.invalidate(
                                  sharedRoundsProvider(tag.sessionId));
                            },
                            icon: const Icon(Icons.refresh_rounded),
                            label: Text(l10n.commonRetry),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    );
                  }
                  if (shared.deleted) {
                    return EmptyState(
                      icon: Icons.visibility_off_rounded,
                      message: l10n.sharedEnded,
                      subtitle: l10n.sharedEndedBody,
                    );
                  }
                  final rounds = roundsAsync.value ?? const [];
                  // Ayna/final snapshot adları eski olabilir; sahip ve
                  // katılımcı kullanıcı adları canlı profilden çözülür.
                  final ownerLabel = resolveOwnerLabel(
                    ownerName: shared.ownerName,
                    ownerUsername: shared.ownerUsername,
                    liveUsername: liveUsernameOf(ref, shared.ownerUid),
                  );
                  String participantLabel(SharedParticipant p) =>
                      resolveParticipantLabel(
                        snapshotName: p.name,
                        snapshotUsername: p.username,
                        liveUsername: liveUsernameOf(ref, p.uid),
                      );
                  String finalLabel(FinalScoreEntry e) =>
                      resolveParticipantLabel(
                        snapshotName: e.name,
                        snapshotUsername: e.username,
                        liveUsername: liveUsernameOf(ref, e.uid),
                      );
                  // El satırları yalnız snapshot adı taşır; adı eski
                  // kullanıcı adı olan katılımcının eli de tazelenir.
                  final roundNameFix = <String, String>{
                    for (final p in shared.participants)
                      if (resolveDisplayName(
                            snapshotName: p.name,
                            snapshotUsername: p.username,
                            liveUsername: liveUsernameOf(ref, p.uid),
                          ) !=
                          p.name)
                        p.name: resolveDisplayName(
                          snapshotName: p.name,
                          snapshotUsername: p.username,
                          liveUsername: liveUsernameOf(ref, p.uid),
                        ),
                  };
                  String roundName(String name) => roundNameFix[name] ?? name;
                  return ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Row(children: [
                        Chip(
                          avatar: Icon(
                            shared.isFinished
                                ? Icons.emoji_events_rounded
                                : Icons.sensors_rounded,
                            size: 18,
                          ),
                          label: Text(shared.isFinished
                              ? l10n.sharedFinished
                              : l10n.sharedLive),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.sharedReadOnly,
                            style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant),
                          ),
                        ),
                      ]),
                      const SizedBox(height: 6),
                      Text(
                        [
                          if (ownerLabel.isNotEmpty)
                            l10n.sharedOwnerLabel(ownerLabel),
                          l10n.sharedLastUpdate(formatActiveGameDate(
                            context,
                            DateTime.fromMillisecondsSinceEpoch(
                                shared.updatedAt),
                          )),
                        ].join(' · '),
                        style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 14),
                      if (shared.isFinished &&
                          shared.finalScoreboard != null) ...[
                        Text(l10n.sharedFinalTable,
                            style: theme.textTheme.titleMedium),
                        const SizedBox(height: 8),
                        BrandCard(
                          padding: const EdgeInsets.all(14),
                          borderColor: BrandColors.gold.withValues(alpha: .35),
                          child: Column(
                            children: [
                              for (final entry in shared.finalScoreboard!)
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 4),
                                  child: Row(children: [
                                    SizedBox(
                                      width: 36,
                                      child: Text('${entry.rank}.',
                                          style: theme.textTheme.titleSmall),
                                    ),
                                    if (entry.winner)
                                      const Padding(
                                        padding: EdgeInsets.only(right: 6),
                                        child: Icon(Icons.emoji_events_rounded,
                                            size: 18, color: BrandColors.gold),
                                      ),
                                    Expanded(child: Text(finalLabel(entry))),
                                    Text('${entry.total}',
                                        style: theme.textTheme.titleSmall),
                                  ]),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      Text(l10n.sharedTotals,
                          style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      BrandCard(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          children: [
                            for (final participant in shared.participants)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child: Row(children: [
                                  PlayerAvatar(
                                    label: _initials(participant.name),
                                    colorIndex: participant.colorIndex,
                                    radius: 18,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(participantLabel(participant)),
                                  ),
                                  Text('${participant.total}',
                                      style: theme.textTheme.titleSmall),
                                ]),
                              ),
                          ],
                        ),
                      ),
                      if (rounds.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        Text(l10n.sharedRounds,
                            style: theme.textTheme.titleMedium),
                        const SizedBox(height: 8),
                        for (final round in rounds.reversed) ...[
                          BrandCard(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l10n.sharedRoundLabel(round.roundIndex),
                                    style: theme.textTheme.titleSmall),
                                const SizedBox(height: 4),
                                Text(round.scores
                                    .map((s) =>
                                        '${roundName(s.name)} ${s.points}')
                                    .join(' · ')),
                                if (round.penalties.isNotEmpty)
                                  Text(
                                    round.penalties
                                        .map((p) =>
                                            '${roundName(p.name)} ${p.label} ${p.points}')
                                        .join(' · '),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ],
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        key: const ValueKey('shared-leave'),
                        onPressed: () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (dialogContext) => AlertDialog(
                              title: Text(l10n.tagRemove),
                              content: Text(l10n.tagRemoveConfirm),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(dialogContext, false),
                                  child: Text(l10n.commonCancel),
                                ),
                                FilledButton(
                                  onPressed: () =>
                                      Navigator.pop(dialogContext, true),
                                  child: Text(l10n.tagRemove),
                                ),
                              ],
                            ),
                          );
                          if (confirmed != true || !context.mounted) return;
                          await ref
                              .read(sharingServiceProvider)
                              .respondToTag(tag, TagStatus.removed);
                          if (context.mounted) Navigator.of(context).pop();
                        },
                        icon: const Icon(Icons.logout_rounded),
                        label: Text(l10n.sharedLeave),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    return parts.take(2).map((p) => p.characters.first.toUpperCase()).join();
  }
}
