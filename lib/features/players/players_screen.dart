import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/providers.dart';
import '../../core/model/player.dart';
import '../../core/settings/player_repository.dart';
import '../../core/text_normalize.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_background.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/app_navigator.dart';
import '../../l10n/generated/app_localizations.dart';
import '../account/account_service.dart';
import '../account/profile_service.dart';
import '../profile/player_profile_screen.dart';
import '../sharing/sharing_widgets.dart';
import 'linked_player_search.dart';

final playersProvider = StreamProvider<List<PlayerRecord>>(
    (ref) => ref.watch(playerRepositoryProvider).players);

class PlayersScreen extends ConsumerStatefulWidget {
  const PlayersScreen({super.key});
  @override
  ConsumerState<PlayersScreen> createState() => _PlayersScreenState();
}

class _PlayersScreenState extends ConsumerState<PlayersScreen> {
  String _query = '';
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Karşı taraf kullanıcı adını değiştirdiyse bağlı kayıt tazelenir.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = ref.read(accountUserProvider).value?.uid;
      if (uid == null) return;
      refreshIdentityPlayers(
        repo: ref.read(playerRepositoryProvider),
        profiles: ref.read(profileServiceProvider),
        uid: uid,
      );
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final players = ref.watch(playersProvider);
    final selfUid = ref.watch(accountUserProvider).value?.uid;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar:
          BrandAppBar(title: l10n.playersTitle, backTooltip: l10n.commonBack),
      floatingActionButton: FloatingActionButton(
          onPressed: () => showDialog<void>(
              context: context, builder: (_) => const PlayerEditDialog()),
          backgroundColor: BrandColors.gold,
          foregroundColor: const Color(0xFF2E1F00),
          tooltip: l10n.playersAdd,
          child: const Icon(Icons.add_rounded)),
      body: BrandBackground(
          child: SafeArea(
              top: false,
              minimum: const EdgeInsets.only(top: 64),
              child: Center(
                  child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1080),
                      child: players.when(
                        loading: () => const BrandLoading(),
                        error: (error, stack) =>
                            Center(child: Text(l10n.loadingError)),
                        data: (allItems) {
                          final items = _query.trim().isEmpty
                              ? allItems
                              : allItems
                                  .where((p) =>
                                      turkishContains(p.fullName, _query))
                                  .toList();
                          return Column(children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                              child: TextField(
                                controller: _searchController,
                                textInputAction: TextInputAction.search,
                                onChanged: (v) => setState(() => _query = v),
                                decoration: InputDecoration(
                                  hintText: l10n.playersSearchHint,
                                  prefixIcon: const Icon(Icons.search_rounded),
                                  suffixIcon: _query.isEmpty
                                      ? null
                                      : IconButton(
                                          tooltip: l10n.commonCancel,
                                          icon: const Icon(Icons.close_rounded),
                                          onPressed: () => setState(() {
                                            _query = '';
                                            _searchController.clear();
                                          }),
                                        ),
                                ),
                              ),
                            ),
                            Expanded(
                                child: items.isEmpty
                                    ? EmptyState(
                                        icon: allItems.isEmpty
                                            ? Icons.person_rounded
                                            : Icons.search_rounded,
                                        message: allItems.isEmpty
                                            ? l10n.playersEmptyTitle
                                            : l10n.playersNoResultTitle,
                                        subtitle: allItems.isEmpty
                                            ? l10n.playersEmptySub
                                            : l10n.playersNoResultSub)
                                    : LayoutBuilder(
                                        builder: (context, constraints) {
                                          Widget playerCard(
                                              PlayerRecord player) {
                                            // Kendi oyuncusu silinemez/
                                            // bağlantısı koparılamaz/
                                            // engellenemez: silinse bile
                                            // kimlik tazeleme geri
                                            // oluşturur, seçenek gösterilmez.
                                            final isSelf =
                                                player.isSelfOf(selfUid);
                                            return Padding(
                                              padding: const EdgeInsets.only(
                                                  bottom: 8),
                                              child: BrandCard(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 14,
                                                        vertical: 10),
                                                onTap: () => AppNavigator
                                                    .pushUnique<void>(
                                                        context,
                                                        'profile-${player.id}',
                                                        (_) =>
                                                            PlayerProfileScreen(
                                                                player:
                                                                    player)),
                                                child: Row(children: [
                                                  PlayerAvatar(
                                                      label: player.initials,
                                                      colorIndex:
                                                          player.colorIndex,
                                                      radius: 26),
                                                  const SizedBox(width: 12),
                                                  Expanded(
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Text(player.fullName,
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style: Theme.of(
                                                                    context)
                                                                .textTheme
                                                                .bodyLarge
                                                                ?.copyWith(
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w500)),
                                                        if (isSelf)
                                                          Text(
                                                              '${l10n.playerYouBadge} · ${player.linkedCode ?? ''}'),
                                                        if (player.isLinked &&
                                                            !isSelf)
                                                          Text(player
                                                                  .linkedCode ??
                                                              ''),
                                                      ],
                                                    ),
                                                  ),
                                                  IconButton(
                                                    tooltip: l10n.commonEdit,
                                                    icon: const Icon(
                                                        Icons.edit_rounded),
                                                    onPressed: () => showDialog<
                                                            void>(
                                                        context: context,
                                                        builder: (_) =>
                                                            PlayerEditDialog(
                                                                player:
                                                                    player)),
                                                  ),
                                                  if (player.isLinked &&
                                                      !isSelf)
                                                    PopupMenuButton<String>(
                                                      onSelected: (action) =>
                                                          _linkedAction(
                                                              player, action),
                                                      itemBuilder: (_) => [
                                                        PopupMenuItem(
                                                            value: 'block',
                                                            child: Text(l10n
                                                                .blockAction)),
                                                        PopupMenuItem(
                                                            value: 'unlink',
                                                            child: Text(l10n
                                                                .playerUnlinkAction)),
                                                      ],
                                                    ),
                                                  if (!isSelf)
                                                    IconButton(
                                                      key: ValueKey(
                                                          'player-delete-${player.id}'),
                                                      tooltip: l10n
                                                          .playerRemoveAction,
                                                      icon: Icon(
                                                          Icons.delete_rounded,
                                                          color:
                                                              Theme.of(context)
                                                                  .colorScheme
                                                                  .error),
                                                      onPressed: () =>
                                                          _confirmDelete(
                                                              player),
                                                    ),
                                                ]),
                                              ),
                                            );
                                          }

                                          final twoColumns =
                                              constraints.maxWidth >= 600;
                                          if (!twoColumns) {
                                            return ListView.builder(
                                              padding:
                                                  const EdgeInsets.fromLTRB(
                                                      16, 0, 16, 80),
                                              itemCount: items.length,
                                              itemBuilder: (context, index) =>
                                                  playerCard(items[index]),
                                            );
                                          }
                                          // Android: >=600dp iki sütun.
                                          return GridView.builder(
                                            padding: const EdgeInsets.fromLTRB(
                                                16, 0, 16, 80),
                                            gridDelegate:
                                                SliverGridDelegateWithFixedCrossAxisCount(
                                              crossAxisCount: 2,
                                              crossAxisSpacing: 8,
                                              mainAxisExtent: 84 *
                                                  (MediaQuery.textScalerOf(
                                                                  context)
                                                              .scale(14) /
                                                          14)
                                                      .clamp(1.0, 1.8),
                                            ),
                                            itemCount: items.length,
                                            itemBuilder: (context, index) =>
                                                playerCard(items[index]),
                                          );
                                        },
                                      )),
                          ]);
                        },
                      ))))),
    );
  }

  Future<void> _linkedAction(PlayerRecord player, String action) async {
    final selfUid = ref.read(accountUserProvider).value?.uid;
    if (player.isSelfOf(selfUid)) return;
    if (action == 'block' && player.linkedUid != null) {
      await confirmBlock(context, ref,
          blockedUid: player.linkedUid!,
          displayName: player.fullName,
          username: player.linkedUsername);
    } else if (action == 'unlink') {
      await ref
          .read(playerRepositoryProvider)
          .unlinkPlayer(player, selfUid: selfUid);
    }
  }

  Future<void> _confirmDelete(PlayerRecord player) async {
    final selfUid = ref.read(accountUserProvider).value?.uid;
    if (player.isSelfOf(selfUid)) return;
    final l10n = AppLocalizations.of(context)!;
    final yes = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
                title: Text(l10n.playerDeleteTitle(player.fullName)),
                content: Text(l10n.playerDeleteConfirm),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(dialogContext, false),
                      child: Text(l10n.commonCancel)),
                  FilledButton(
                      onPressed: () => Navigator.pop(dialogContext, true),
                      child: Text(l10n.playerRemoveAction))
                ]));
    if (yes == true && mounted) {
      await ref
          .read(playerRepositoryProvider)
          .archive(player, selfUid: selfUid);
    }
  }
}

class PlayerEditDialog extends ConsumerStatefulWidget {
  const PlayerEditDialog({super.key, this.player});
  final PlayerRecord? player;
  @override
  ConsumerState<PlayerEditDialog> createState() => _PlayerEditDialogState();
}

class _PlayerEditDialogState extends ConsumerState<PlayerEditDialog> {
  late final TextEditingController _first =
      TextEditingController(text: widget.player?.firstName ?? '');
  late final TextEditingController _last =
      TextEditingController(text: widget.player?.lastName ?? '');
  bool _busy = false;
  String? _error;
  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    final first = PlayerRepository.normalizeSpaces(_first.text);
    final last = PlayerRepository.normalizeSpaces(_last.text);
    final l10n = AppLocalizations.of(context)!;
    if (first.isEmpty) {
      setState(() => _error = l10n.playerNameRequired);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final repository = ref.read(playerRepositoryProvider);
    try {
      final duplicate = await repository.isDuplicate(first, last,
          excludeId: widget.player?.id);
      if (duplicate) {
        if (!mounted) return;
        setState(() {
          _busy = false;
          _error = l10n.playerDuplicate;
        });
        return;
      }
      int? createdId;
      if (widget.player == null) {
        createdId = await repository.addPlayer(first, last);
      } else {
        await repository.updatePlayer(PlayerRecord(
            id: widget.player!.id,
            firstName: first,
            lastName: last,
            colorIndex: widget.player!.colorIndex));
      }
      if (mounted) Navigator.of(context).pop(createdId);
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = l10n.loadingError;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
        title: Text(
            widget.player == null ? l10n.playersAdd : l10n.playersEditTitle),
        content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(
                  restorationId: 'player-first-name',
                  controller: _first,
                  autofocus: widget.player == null,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [LengthLimitingTextInputFormatter(40)],
                  textCapitalization: TextCapitalization.words,
                  onChanged: (_) => setState(() => _error = null),
                  decoration: InputDecoration(
                      labelText: l10n.fieldFirstName, errorText: _error)),
              TextField(
                  restorationId: 'player-last-name',
                  controller: _last,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) {
                    if (!_busy) _save();
                  },
                  inputFormatters: [LengthLimitingTextInputFormatter(40)],
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(labelText: l10n.fieldLastName)),
              if (widget.player == null) ...[
                const SizedBox(height: 16),
                const Divider(),
                LinkedPlayerSearch(
                  onLinked: (id) {
                    if (mounted) Navigator.of(context).pop(id);
                  },
                ),
              ],
            ]))),
        actions: [
          TextButton(
              onPressed: _busy ? null : () => Navigator.pop(context),
              child: Text(l10n.commonCancel)),
          FilledButton(
              onPressed: _busy ? null : _save,
              child: _busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(l10n.commonSave))
        ]);
  }
}
