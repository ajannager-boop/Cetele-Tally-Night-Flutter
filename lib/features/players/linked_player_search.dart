import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/providers.dart';
import '../../core/model/player.dart';
import '../../l10n/generated/app_localizations.dart';
import '../account/account_service.dart';
import '../account/profile_service.dart';

/// Oyuncu eklemede kayıtlı kullanıcı arama (§4.0): yazmaya başlayınca
/// benzer kullanıcılar alt listede; boşken/kısa sorguda liste yok.
/// Seçim profil kartı onayına gider, onayda oyuncu hesaba bağlanır ve
/// [onLinked] oyuncu id'siyle çağrılır. Kodla ekleme yedek yoldur (§4.2).
class LinkedPlayerSearch extends ConsumerStatefulWidget {
  const LinkedPlayerSearch({super.key, required this.onLinked});

  final void Function(int playerId) onLinked;

  @override
  ConsumerState<LinkedPlayerSearch> createState() => _LinkedPlayerSearchState();
}

class _LinkedPlayerSearchState extends ConsumerState<LinkedPlayerSearch> {
  final _query = TextEditingController();
  final _code = TextEditingController();
  Timer? _debounce;
  List<UserProfile> _results = const [];
  bool _searching = false;
  bool _searched = false;
  String? _error;
  int _searchToken = 0;
  bool _busy = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    _code.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value, String selfUid) {
    _debounce?.cancel();
    final q = normalizeUsername(value);
    if (q.length < 3) {
      setState(() {
        _results = const [];
        _searched = false;
        _searching = false;
      });
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      final token = ++_searchToken;
      setState(() => _searching = true);
      try {
        final results = (await ref
                .read(profileServiceProvider)
                .searchByUsername(q, selfUid: selfUid))
            // Servis de eler; kendi hesabı sonuçta asla görünmez.
            .where((p) => p.uid != selfUid)
            .toList();
        if (!mounted || token != _searchToken) return;
        setState(() {
          _results = results;
          _searched = true;
          _searching = false;
          _error = null;
        });
      } catch (_) {
        // Ham Firestore hatası kullanıcıya gösterilmez (indeks inşası vb.).
        if (!mounted || token != _searchToken) return;
        setState(() {
          _searching = false;
          _error = l10n.playerSearchError;
        });
      }
    });
  }

  Future<void> _confirmAndLink(UserProfile profile) async {
    if (_busy) return;
    _busy = true;
    try {
      await _confirmAndLinkInner(profile);
    } finally {
      _busy = false;
    }
  }

  Future<void> _confirmAndLinkInner(UserProfile profile) async {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.read(playerRepositoryProvider);
    // Kendi kodunu/kullanıcı adını girerse ikinci kayıt açılmaz:
    // kendi oyuncusu hesabına bağlı olarak seçilir, etiket gerekmez.
    if (profile.uid == ref.read(accountUserProvider).value?.uid) {
      final id = await repo.ensureSelfPlayer(profile);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.playerAlreadyLinked)));
      widget.onLinked(id);
      return;
    }
    final existing = await repo.loadActiveOnce();
    if (!mounted) return;
    if (existing.any((p) => p.linkedUid == profile.uid)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.playerAlreadyLinked)));
      final id = await repo.addLinkedPlayer(profile);
      if (mounted) widget.onLinked(id);
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.playerLinkConfirmTitle),
        content: ProfileCardTile(profile: profile),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.commonAdd),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final id = await repo.addLinkedPlayer(profile);
    if (mounted) widget.onLinked(id);
  }

  Future<void> _resolveCode() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _error = null);
    try {
      final profile =
          await ref.read(profileServiceProvider).resolveCode(_code.text);
      if (mounted) await _confirmAndLink(profile);
    } on ProfileException {
      if (mounted) setState(() => _error = l10n.playerCodeNotFound);
    } catch (_) {
      if (mounted) setState(() => _error = l10n.playerSearchError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final user = ref.watch(accountUserProvider).value;
    if (user == null) {
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          l10n.playerSearchGuest,
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(l10n.playerSearchTitle, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        TextField(
          key: const ValueKey('player-username-search'),
          controller: _query,
          autocorrect: false,
          decoration: InputDecoration(
            hintText: l10n.playerSearchHint,
            prefixIcon: const Icon(Icons.alternate_email_rounded),
            prefixText: '@',
          ),
          onChanged: (v) => _onQueryChanged(v, user.uid),
        ),
        if (_searching)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: LinearProgressIndicator(),
          ),
        if (_results.isNotEmpty)
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 240),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _results.length,
              itemBuilder: (context, index) {
                final profile = _results[index];
                return ListTile(
                  key: ValueKey('player-search-${profile.username}'),
                  contentPadding: EdgeInsets.zero,
                  leading: ProfileAvatar(profile: profile),
                  title: Text('@${profile.username}'),
                  subtitle: Text('${profile.displayLabel} · ${profile.code}'),
                  onTap: () => _confirmAndLink(profile),
                );
              },
            ),
          )
        else if (_searched && !_searching)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child:
                Text(l10n.playerSearchEmpty, style: theme.textTheme.bodySmall),
          ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const ValueKey('player-code-input'),
                controller: _code,
                autocorrect: false,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: l10n.playerCodeLabel,
                  hintText: l10n.playerCodeHint,
                ),
              ),
            ),
            const SizedBox(width: 8),
            OutlinedButton(
              onPressed: _resolveCode,
              child: Text(l10n.playerCodeAdd),
            ),
          ],
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Semantics(
                liveRegion: true,
                child: Text(_error!,
                    style: TextStyle(color: theme.colorScheme.error))),
          ),
      ],
    );
  }
}

/// Kurulum satırında bağlı oyuncu işareti: güncel @kullanıcıadı,
/// sahibin kendi oyuncusunda ayrıca "Sen". Bağlantısız oyuncuda boş.
class LinkedPlayerBadge extends ConsumerWidget {
  const LinkedPlayerBadge({super.key, required this.player});

  final PlayerRecord player;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!player.isLinked) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isSelf =
        ref.watch(accountUserProvider).value?.uid == player.linkedUid;
    final username =
        liveUsernameOf(ref, player.linkedUid) ?? player.linkedUsername;
    final label = [
      if (isSelf) l10n.playerYouBadge,
      if (username != null && username.isNotEmpty) '@$username',
    ].join(' · ');
    if (label.isEmpty) return const SizedBox.shrink();
    return Padding(
      key: ValueKey('linked-badge-${player.id}'),
      padding: const EdgeInsets.only(top: 2),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.alternate_email_rounded,
            size: 14, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
      ]),
    );
  }
}

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.profile, this.radius = 20});

  final UserProfile profile;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundImage:
          profile.photoUrl == null ? null : NetworkImage(profile.photoUrl!),
      child: profile.photoUrl == null
          ? Text(profile.displayLabel
              .replaceFirst('@', '')
              .characters
              .first
              .toUpperCase())
          : null,
    );
  }
}

/// Profil kartı (§4.2 onay ekranı): avatar + @ad + görünen ad + kod.
class ProfileCardTile extends StatelessWidget {
  const ProfileCardTile({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: ProfileAvatar(profile: profile, radius: 24),
      title: Text(profile.displayLabel),
      subtitle: Text('@${profile.username} · ${profile.code}'),
    );
  }
}
