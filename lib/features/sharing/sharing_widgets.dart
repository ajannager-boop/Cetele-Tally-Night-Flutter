import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/providers.dart';
import '../../core/db/session_repository.dart';
import '../../core/model/game_type.dart';
import '../../core/model/player.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_navigator.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/game_name.dart';
import '../../l10n/generated/app_localizations.dart';
import '../account/account_service.dart';
import '../account/profile_service.dart';
import '../home/home_screen.dart' show formatActiveGameDate;
import 'shared_game_screen.dart';
import 'sharing_models.dart';
import 'sharing_service.dart';
import 'tags_screen.dart';

/// Paylaşılan oyunun görünen adı: özel oyun adı varsa o, yoksa tip adı.
String sharedGameTitle(
    AppLocalizations l10n, String gameType, String? gameName) {
  if (gameName != null && gameName.trim().isNotEmpty) return gameName.trim();
  final type = GameType.fromStorageKey(gameType);
  return type == null ? l10n.gameNameCustom : gameNameOf(l10n, type);
}

String tagStatusLabel(AppLocalizations l10n, TagStatus? status) =>
    switch (status) {
      TagStatus.pending => l10n.tagStatusPending,
      TagStatus.accepted => l10n.tagStatusAccepted,
      TagStatus.rejected => l10n.tagStatusRejected,
      TagStatus.removed => l10n.tagStatusRemoved,
      null => l10n.tagStatusNone,
    };

/// Kurulumda paylaşım anahtarı (§5.1): bağlı oyuncu varsa varsayılan
/// açık ve görünür kapatılabilir; hesapsızda paylaşımın giriş istediği
/// belirtilir (§5.4). Bağlı oyuncu yoksa hiç görünmez.
class SharingSetupCard extends ConsumerWidget {
  const SharingSetupCard({
    super.key,
    required this.selectedPlayers,
    required this.sharing,
    required this.onChanged,
  });

  final List<PlayerRecord> selectedPlayers;
  final bool sharing;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(accountUserProvider).value;
    // Kendi bağlı oyuncusu etiketlenmez; paylaşım yalnız başkası
    // bağlıysa anlamlıdır, kart da yalnız o zaman görünür.
    final linked = selectedPlayers
        .where((p) => p.isLinked && p.linkedUid != user?.uid)
        .toList();
    if (linked.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: BrandCard(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        borderColor: BrandColors.gold.withValues(alpha: .35),
        child: SwitchListTile(
          key: const ValueKey('sharing-setup-switch'),
          contentPadding: EdgeInsets.zero,
          secondary: const Icon(Icons.alternate_email_rounded),
          title: Text(l10n.sharingSetupTitle),
          subtitle: Text(
            user == null
                ? l10n.sharingSetupGuest
                : '${l10n.sharingSetupBody}\n'
                    '${linked.map((p) => '@${liveUsernameOf(ref, p.linkedUid) ?? p.linkedUsername ?? p.fullName}').join(', ')}',
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          value: sharing,
          onChanged: onChanged,
        ),
      ),
    );
  }
}

/// Sahip oyun ekranı paylaşım kartı: aç/kapat (geri alma dahil),
/// duraklatma notu ve oyuncu başına kabul/red durumu (§5.3).
class OwnerSharingCard extends ConsumerWidget {
  const OwnerSharingCard({super.key, required this.snapshot});

  final SessionSnapshot snapshot;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(accountUserProvider).value;
    // Kendi bağlı oyuncusu etiket durumu satırında yer almaz.
    final linked = snapshot.playersSeatOrder
        .where((p) => p.isLinked && p.linkedUid != user?.uid)
        .toList();
    final session = snapshot.session;
    if (linked.isEmpty && !session.sharingEnabled) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tags = ref.watch(ownerTagsProvider(session.id)).value ?? const [];
    final tagByUid = {for (final t in tags) t.taggedUid: t};

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: BrandCard(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        borderColor: BrandColors.gold.withValues(alpha: .35),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              key: const ValueKey('sharing-owner-switch'),
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.alternate_email_rounded),
              title: Text(
                  session.sharingEnabled ? l10n.sharingOn : l10n.sharingOff),
              subtitle: Text(
                session.sharingEnabled && user == null
                    ? l10n.sharingPausedGuest
                    : l10n.sharingOwnerNote,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              value: session.sharingEnabled,
              onChanged: (value) async {
                await ref.read(sessionRepositoryProvider).setSharing(
                      session.id,
                      enabled: value,
                      ownerUid: value
                          ? (user?.uid ?? session.sharedOwnerUid)
                          : session.sharedOwnerUid,
                    );
                if (context.mounted) {
                  ref.invalidate(sessionSnapshotProvider(session.id));
                }
                if (!value && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.sharingWithdrawn)));
                }
              },
            ),
            if (session.sharingEnabled)
              for (final player in linked)
                Padding(
                  padding: const EdgeInsets.only(left: 8, top: 2),
                  child: Row(children: [
                    Icon(
                      switch (tagByUid[player.linkedUid]?.status) {
                        TagStatus.accepted => Icons.visibility_rounded,
                        TagStatus.pending => Icons.schedule_rounded,
                        TagStatus.rejected ||
                        TagStatus.removed =>
                          Icons.visibility_off_rounded,
                        null => Icons.error_outline_rounded,
                      },
                      size: 18,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        resolveParticipantLabel(
                            snapshotName: player.fullName,
                            snapshotUsername: player.linkedUsername,
                            liveUsername:
                                liveUsernameOf(ref, player.linkedUid)),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    Text(
                      tagStatusLabel(l10n, tagByUid[player.linkedUid]?.status),
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ]),
                ),
          ],
        ),
      ),
    );
  }
}

/// Ana ekran "Etiketler" girişi + bekleyen rozeti (§5.3).
class TagsEntryCard extends ConsumerWidget {
  const TagsEntryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(accountUserProvider).value;
    if (user == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final pending = ref.watch(pendingTagCountProvider);
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: BrandCard(
        key: const ValueKey('tags-entry'),
        onTap: () => AppNavigator.pushUnique<void>(
            context, 'tags', (_) => const TagsScreen()),
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          Badge(
            isLabelVisible: pending > 0,
            label: Text('$pending'),
            child: const GradientBadge(
              colors: (Color(0xFF6E520E), BrandColors.gold),
              size: 48,
              child: Icon(Icons.alternate_email_rounded,
                  color: BrandColors.cream, size: 26),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.tagsTitle, style: theme.textTheme.titleMedium),
                Text(
                  pending > 0 ? l10n.tagsPendingSection : l10n.joinedGamesTitle,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurfaceVariant),
        ]),
      ),
    );
  }
}

/// Ana ekran "Katıldığım oyunlar" (§5.2): yalnız aktif kabul edilmiş
/// etiketler canlı toplamlarla görünür. Bitenler Etiketler ekranında
/// final tablosuyla kalır, ana ekranı doldurmaz.
class JoinedGamesSection extends ConsumerWidget {
  const JoinedGamesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(accountUserProvider).value;
    if (user == null) return const SizedBox.shrink();
    final joined = ref.watch(activeJoinedTagsProvider);
    if (joined.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 18, 0, 10),
          child: Row(children: [
            Icon(Icons.visibility_rounded,
                size: 20,
                color: theme.brightness == Brightness.dark
                    ? BrandColors.gold
                    : theme.colorScheme.secondary),
            const SizedBox(width: 8),
            Text(l10n.joinedGamesTitle, style: theme.textTheme.titleLarge),
          ]),
        ),
        for (final tag in joined) ...[
          _JoinedGameCard(tag: tag),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _JoinedGameCard extends ConsumerWidget {
  const _JoinedGameCard({required this.tag});

  final GameTag tag;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final shared = ref.watch(sharedSessionProvider(tag.sessionId)).value;
    final title = sharedGameTitle(l10n, tag.gameType, tag.gameName);
    final String subtitle;
    if (shared == null) {
      subtitle = l10n.loadingMessage;
    } else if (shared.deleted) {
      subtitle = l10n.sharedEnded;
    } else {
      final totals = shared.participants
          .map((p) =>
              '${resolveDisplayName(snapshotName: p.name, snapshotUsername: p.username, liveUsername: liveUsernameOf(ref, p.uid))} ${p.total}')
          .join(' · ');
      subtitle =
          '${shared.isFinished ? l10n.sharedFinished : l10n.sharedLive} · $totals';
    }
    return BrandCard(
      key: ValueKey('joined-${tag.sessionId}'),
      padding: const EdgeInsets.all(14),
      onTap: () => AppNavigator.pushUnique<void>(
        context,
        'shared-${tag.sessionId}',
        (_) => SharedGameScreen(tag: tag),
      ),
      child: Row(children: [
        GradientBadge(
          colors: (BrandColors.green, const Color(0xFF12A150)),
          size: 48,
          child: Icon(
            shared?.deleted == true
                ? Icons.visibility_off_rounded
                : Icons.visibility_rounded,
            color: BrandColors.cream,
            size: 24,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleMedium),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              Text(
                formatActiveGameDate(context,
                    DateTime.fromMillisecondsSinceEpoch(tag.createdAt)),
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        IconButton(
          key: ValueKey('joined-remove-${tag.sessionId}'),
          tooltip: l10n.tagRemove,
          icon: Icon(Icons.delete_rounded, color: theme.colorScheme.error),
          onPressed: () => confirmRemoveTags(context, ref, [tag]),
        ),
        Icon(Icons.chevron_right_rounded,
            color: theme.colorScheme.onSurfaceVariant),
      ]),
    );
  }
}

/// Etiketli oyun kaldırma onayı + kaldırma (tekli ve toplu aynı
/// yol): kabul edilmiş/biten oyunda `removed`, bekleyende
/// `rejected` durumuna geçer, belge silinmez (terminal kural).
/// Kaldırılan etiket sayısı döner; vazgeçilirse 0.
Future<int> confirmRemoveTags(
  BuildContext context,
  WidgetRef ref,
  List<GameTag> tags,
) async {
  if (tags.isEmpty) return 0;
  final l10n = AppLocalizations.of(context)!;
  final theme = Theme.of(context);
  final single = tags.length == 1;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title:
          Text(single ? l10n.tagRemove : l10n.tagRemoveManyTitle(tags.length)),
      content: Text(single ? l10n.tagRemoveConfirm : l10n.tagRemoveManyConfirm),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          key: const ValueKey('tag-remove-confirm'),
          style: FilledButton.styleFrom(
            backgroundColor: theme.colorScheme.error,
            foregroundColor: theme.colorScheme.onError,
          ),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(l10n.tagRemove),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return 0;
  final result = await ref.read(sharingServiceProvider).removeTags(tags);
  if (context.mounted) {
    final message = result.failed > 0
        ? l10n.tagRemoveFailed(result.failed)
        : l10n.tagRemoved(result.removed);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
  return result.removed;
}

/// Engelleme onay diyaloğu (§5.3): engellenen etiketleyemez/etiketlenemez.
Future<void> confirmBlock(
  BuildContext context,
  WidgetRef ref, {
  required String blockedUid,
  required String displayName,
  String? username,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.blockAction),
      content: Text(l10n.blockConfirmBody(displayName)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(l10n.blockAction),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  await ref.read(sharingServiceProvider).setBlocked(
        blockedUid: blockedUid,
        blocked: true,
        blockedName: displayName,
        blockedUsername: username,
      );
  if (context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.blockDone)));
  }
}
