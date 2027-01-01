import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/brand_background.dart';
import '../../core/widgets/app_navigator.dart';
import '../../core/widgets/common_widgets.dart';
import '../../l10n/generated/app_localizations.dart';
import '../account/profile_service.dart';
import '../home/home_screen.dart' show formatActiveGameDate;
import 'shared_game_screen.dart';
import 'sharing_models.dart';
import 'sharing_service.dart';
import 'sharing_widgets.dart';

/// "Etiketler" listesi (§5.3): bekleyenler kabul/red, kabul edilenler
/// oyuna gider. Reddedilen/kaldırılan etiket listede kalmaz (belge
/// terminal kuralı için durur, görünümden düşer). Kabul öncesi
/// skor/katılımcı görünmez; kart yalnız oyun tipi, sahip ve tarih taşır.
class TagsScreen extends ConsumerStatefulWidget {
  const TagsScreen({super.key});

  @override
  ConsumerState<TagsScreen> createState() => _TagsScreenState();
}

class _TagsScreenState extends ConsumerState<TagsScreen> {
  bool _selecting = false;
  final Set<String> _selected = {};
  bool _removing = false;

  void _toggleSelected(String tagId) {
    setState(() {
      if (!_selected.remove(tagId)) _selected.add(tagId);
    });
  }

  void _exitSelection() {
    setState(() {
      _selecting = false;
      _selected.clear();
    });
  }

  Future<void> _removeSelected(List<GameTag> tags) async {
    final chosen = tags.where((t) => _selected.contains(t.id)).toList();
    if (_removing || chosen.isEmpty) return;
    setState(() => _removing = true);
    final removed = await confirmRemoveTags(context, ref, chosen);
    if (!mounted) return;
    setState(() => _removing = false);
    if (removed > 0) _exitSelection();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tagsAsync = ref.watch(myTagsProvider);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: BrandAppBar(title: l10n.tagsTitle, backTooltip: l10n.commonBack),
      body: BrandBackground(
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.only(top: 64),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
              child: tagsAsync.when(
                loading: () => const BrandLoading(),
                error: (error, stack) => Center(child: Text(l10n.loadingError)),
                data: (allTags) {
                  final tags =
                      allTags.where((t) => t.isVisibleInTagList).toList();
                  if (tags.isEmpty) {
                    return EmptyState(
                      icon: Icons.alternate_email_rounded,
                      message: l10n.tagsEmpty,
                    );
                  }
                  final pending =
                      tags.where((t) => t.status == TagStatus.pending);
                  final finished = ref.watch(finishedJoinedTagsProvider);
                  final finishedIds = finished.map((t) => t.id).toSet();
                  final accepted = tags.where((t) =>
                      t.status == TagStatus.accepted &&
                      !finishedIds.contains(t.id));
                  Widget section(String title, Iterable<GameTag> items) =>
                      items.isEmpty
                          ? const SizedBox.shrink()
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Padding(
                                  padding:
                                      const EdgeInsets.fromLTRB(4, 16, 4, 8),
                                  child: Text(title,
                                      style: theme.textTheme.titleMedium),
                                ),
                                for (final tag in items) ...[
                                  _TagCard(
                                    tag: tag,
                                    selecting: _selecting,
                                    selected: _selected.contains(tag.id),
                                    onToggle: () => _toggleSelected(tag.id),
                                    onLongPress: () => setState(() {
                                      _selecting = true;
                                      _selected.add(tag.id);
                                    }),
                                  ),
                                  const SizedBox(height: 10),
                                ],
                              ],
                            );
                  final selectedCount =
                      tags.where((t) => _selected.contains(t.id)).length;
                  return ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (_selecting)
                        SelectionToolbar(
                          count: selectedCount,
                          allSelected: selectedCount == tags.length,
                          onSelectAll: () => setState(() => _selected
                            ..clear()
                            ..addAll(tags.map((t) => t.id))),
                          onCancel: _exitSelection,
                          // Kısa etiket: dar ekranda çubuk taşmaz.
                          actionLabel: l10n.playerRemoveAction,
                          actionKey: const ValueKey('tags-remove-selected'),
                          selectAllKey: const ValueKey('tags-select-all'),
                          busy: _removing,
                          onAction: () => _removeSelected(tags),
                        )
                      else
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            key: const ValueKey('tags-select-mode'),
                            onPressed: () => setState(() => _selecting = true),
                            icon: const Icon(Icons.checklist_rounded, size: 18),
                            label: Text(l10n.selectionSelect),
                          ),
                        ),
                      section(l10n.tagsPendingSection, pending),
                      section(l10n.tagsAcceptedSection, accepted),
                      section(l10n.tagsFinishedSection, finished),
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
}

class _TagCard extends ConsumerStatefulWidget {
  const _TagCard({
    required this.tag,
    required this.selecting,
    required this.selected,
    required this.onToggle,
    required this.onLongPress,
  });

  final GameTag tag;
  final bool selecting;
  final bool selected;
  final VoidCallback onToggle;
  final VoidCallback onLongPress;

  @override
  ConsumerState<_TagCard> createState() => _TagCardState();
}

class _TagCardState extends ConsumerState<_TagCard> {
  bool _busy = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final tag = widget.tag;
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    // Sahip kullanıcı adını değiştirdiyse snapshot eski kalır;
    // görüntüleme anında canlı profilden tazelenir.
    final liveOwnerUsername = liveUsernameOf(ref, tag.ownerUid);
    final ownerLabel = resolveOwnerLabel(
      ownerName: tag.ownerName,
      ownerUsername: tag.ownerUsername,
      liveUsername: liveOwnerUsername,
    );
    final title = sharedGameTitle(l10n, tag.gameType, tag.gameName);
    final date = formatActiveGameDate(
        context, DateTime.fromMillisecondsSinceEpoch(tag.createdAt));
    final shared = tag.status == TagStatus.accepted
        ? ref.watch(sharedSessionProvider(tag.sessionId)).value
        : null;
    final statusLabel = shared?.isFinishedJoinedGame == true
        ? '${l10n.sharedFinished} · ${l10n.sharedFinalTable}'
        : shared?.deleted == true
            ? l10n.sharedEnded
            : tagStatusLabel(l10n, tag.status);

    Future<void> respond(TagStatus status) async {
      if (_busy) return;
      setState(() {
        _busy = true;
        _error = null;
      });
      try {
        await ref.read(sharingServiceProvider).respondToTag(tag, status);
      } catch (_) {
        if (mounted) setState(() => _error = l10n.loadingError);
      } finally {
        if (mounted) setState(() => _busy = false);
      }
    }

    return BrandCard(
      key: ValueKey('tag-${tag.id}'),
      padding: const EdgeInsets.all(14),
      borderColor: widget.selected ? theme.colorScheme.primary : null,
      onTap: widget.selecting
          ? widget.onToggle
          : tag.status == TagStatus.accepted
              ? () => AppNavigator.pushUnique<void>(
                    context,
                    'shared-${tag.sessionId}',
                    (_) => SharedGameScreen(tag: tag),
                  )
              : null,
      onLongPress: widget.selecting ? null : widget.onLongPress,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            if (widget.selecting) ...[
              Checkbox(
                key: ValueKey('tag-check-${tag.id}'),
                value: widget.selected,
                onChanged: (_) => widget.onToggle(),
              ),
              const SizedBox(width: 4),
            ],
            CircleAvatar(
              radius: 22,
              child: Text(ownerLabel.replaceFirst('@', '').isEmpty
                  ? '?'
                  : ownerLabel
                      .replaceFirst('@', '')
                      .characters
                      .first
                      .toUpperCase()),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.tagInvitedYou(ownerLabel),
                      style: theme.textTheme.titleSmall),
                  Text(
                    '$title · $date',
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            if (!widget.selecting) ...[
              IconButton(
                key: ValueKey('tag-remove-${tag.id}'),
                tooltip: l10n.tagRemove,
                icon:
                    Icon(Icons.delete_rounded, color: theme.colorScheme.error),
                onPressed:
                    _busy ? null : () => confirmRemoveTags(context, ref, [tag]),
              ),
              PopupMenuButton<String>(
                onSelected: (action) {
                  if (action == 'block') {
                    confirmBlock(
                      context,
                      ref,
                      blockedUid: tag.ownerUid,
                      displayName: ownerLabel,
                      username: liveOwnerUsername ?? tag.ownerUsername,
                    );
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'block', child: Text(l10n.blockAction)),
                ],
              ),
            ],
          ]),
          if (tag.status == TagStatus.pending && !widget.selecting) ...[
            const SizedBox(height: 8),
            Text(
              l10n.tagHiddenNote,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 10),
            if (_error != null) ...[
              Semantics(
                liveRegion: true,
                child: Text(_error!,
                    style: TextStyle(color: theme.colorScheme.error)),
              ),
              const SizedBox(height: 8),
            ],
            Row(children: [
              Expanded(
                child: FilledButton(
                  key: ValueKey('tag-accept-${tag.id}'),
                  onPressed: _busy ? null : () => respond(TagStatus.accepted),
                  child: Text(l10n.tagAccept),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  key: ValueKey('tag-reject-${tag.id}'),
                  onPressed: _busy ? null : () => respond(TagStatus.rejected),
                  child: Text(l10n.tagReject),
                ),
              ),
            ]),
          ] else
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                statusLabel,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
        ],
      ),
    );
  }
}
