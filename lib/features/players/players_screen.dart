import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/providers.dart';
import '../../core/model/player.dart';
import '../../core/settings/player_repository.dart';
import '../../core/theme/brand_background.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/app_navigator.dart';
import '../../l10n/generated/app_localizations.dart';
import '../profile/player_profile_screen.dart';

final playersProvider = StreamProvider<List<PlayerRecord>>(
    (ref) => ref.watch(playerRepositoryProvider).players);

class PlayersScreen extends ConsumerStatefulWidget {
  const PlayersScreen({super.key});
  @override
  ConsumerState<PlayersScreen> createState() => _PlayersScreenState();
}

class _PlayersScreenState extends ConsumerState<PlayersScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final players = ref.watch(playersProvider);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: BrandAppBar(title: l10n.playerListTitle, backTooltip: l10n.back),
      floatingActionButton: FloatingActionButton.extended(
          onPressed: () => showDialog<void>(
              context: context, builder: (_) => const PlayerEditDialog()),
          icon: const Icon(Icons.person_add_alt_1),
          label: Text(l10n.addPlayer)),
      body: BrandBackground(
          child: SafeArea(
              child: Center(
                  child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 840),
                      child: players.when(
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (error, stack) =>
                            Center(child: Text(l10n.loadingError)),
                        data: (allItems) {
                          final q = _query.trim().toLowerCase();
                          final items = q.isEmpty
                              ? allItems
                              : allItems
                                  .where((p) =>
                                      p.fullName.toLowerCase().contains(q))
                                  .toList();
                          return Column(children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                              child: SearchBar(
                                hintText: l10n.playersSearchHint,
                                leading: const Icon(Icons.search),
                                onChanged: (v) => setState(() => _query = v),
                              ),
                            ),
                            Expanded(
                              child: items.isEmpty
                                  ? EmptyState(
                                      icon: Icons.people,
                                      message: l10n.noPlayers)
                                  : ListView.builder(
                                      padding: const EdgeInsets.all(16),
                                      itemCount: items.length,
                                      itemBuilder: (context, index) {
                                        final player = items[index];
                                        return BrandCard(
                                            child: ListTile(
                                          contentPadding: EdgeInsets.zero,
                                          leading: PlayerAvatar(
                                              label: player.initials,
                                              colorIndex: player.colorIndex),
                                          title: Text(player.fullName),
                                          onTap: () =>
                                              AppNavigator.pushUnique<void>(
                                                  context,
                                                  'profile-${player.id}',
                                                  (_) => PlayerProfileScreen(
                                                      player: player)),
                                          trailing: PopupMenuButton<String>(
                                              onSelected: (action) async {
                                                if (action == 'edit') {
                                                  await showDialog<void>(
                                                      context: context,
                                                      builder: (_) =>
                                                          PlayerEditDialog(
                                                              player: player));
                                                } else {
                                                  final yes = await showDialog<
                                                          bool>(
                                                      context: context,
                                                      builder: (_) =>
                                                          AlertDialog(
                                                              title: Text(l10n
                                                                  .archivePlayer),
                                                              content: Text(l10n
                                                                  .archivePlayerConfirm),
                                                              actions: [
                                                                TextButton(
                                                                    onPressed: () =>
                                                                        Navigator.pop(
                                                                            context,
                                                                            false),
                                                                    child: Text(
                                                                        l10n.cancel)),
                                                                FilledButton(
                                                                    onPressed: () =>
                                                                        Navigator.pop(
                                                                            context,
                                                                            true),
                                                                    child: Text(
                                                                        l10n.archivePlayer))
                                                              ]));
                                                  if (yes == true) {
                                                    await ref
                                                        .read(
                                                            playerRepositoryProvider)
                                                        .archive(player);
                                                  }
                                                }
                                              },
                                              itemBuilder: (_) => [
                                                    PopupMenuItem(
                                                        value: 'edit',
                                                        child: Text(
                                                            l10n.editPlayer)),
                                                    PopupMenuItem(
                                                        value: 'archive',
                                                        child: Text(
                                                            l10n.archivePlayer))
                                                  ]),
                                        ));
                                      }),
                            ),
                          ]);
                        },
                      ))))),
    );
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
      setState(() => _error = l10n.requiredName);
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
        setState(() {
          _busy = false;
          _error = l10n.duplicatePlayer;
        });
        return;
      }
      if (widget.player == null) {
        await repository.addPlayer(first, last);
      } else {
        await repository.updatePlayer(PlayerRecord(
            id: widget.player!.id,
            firstName: first,
            lastName: last,
            colorIndex: widget.player!.colorIndex));
      }
      if (mounted) Navigator.of(context).pop();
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
        title: Text(widget.player == null ? l10n.addPlayer : l10n.editPlayer),
        content: SizedBox(
            width: 420,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(
                  restorationId: 'player-first-name',
                  controller: _first,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(labelText: l10n.firstName)),
              TextField(
                  restorationId: 'player-last-name',
                  controller: _last,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(labelText: l10n.lastName)),
              if (_error != null)
                Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(_error!,
                        style: TextStyle(
                            color: Theme.of(context).colorScheme.error)))
            ])),
        actions: [
          TextButton(
              onPressed: _busy ? null : () => Navigator.pop(context),
              child: Text(l10n.cancel)),
          FilledButton(
              onPressed: _busy ? null : _save,
              child: _busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(l10n.save))
        ]);
  }
}
