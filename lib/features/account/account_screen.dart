import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/providers.dart';
import '../../core/install/install_prompt.dart';
import '../../core/settings/settings.dart';
import '../../core/sync/sync_models.dart';
import '../../core/sync/sync_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_background.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/common_widgets.dart';
import '../../l10n/generated/app_localizations.dart';
import '../sharing/sharing_service.dart';
import 'account_service.dart';
import 'profile_service.dart';
import 'google_button.dart';

String accountErrorText(AppLocalizations l10n, AccountError error) =>
    switch (error) {
      AccountError.cancelled => l10n.accountErrorCancelled,
      AccountError.offline => l10n.accountErrorOffline,
      AccountError.popupBlocked => l10n.accountErrorPopup,
      AccountError.notConfigured => l10n.accountErrorNotConfigured,
      AccountError.requiresRecentLogin => l10n.accountErrorRecentLogin,
      AccountError.unknown => l10n.accountErrorUnknown,
    };

/// Giriş ekranı (şartname v2 §2.3): Google ile giriş + hesapsız devam eşit
/// görünürlükte; altında ana ekrana/masaüstüne kur bölümü (web, kurulu
/// değilse). Zorunlu giriş duvarı yok — bu ekran yalnız isteğe bağlı açılır.
class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      // GIS düğmesinin sonucu dinleyici üzerinden Firebase'e bağlanır.
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!ref.read(firebaseReadyProvider)) {
          final ready = await ensureFirebaseInitialized();
          if (!mounted) return;
          ref.read(firebaseReadyProvider.notifier).set(ready);
          ref.read(firebaseInitFailedProvider.notifier).set(!ready);
          if (!ready) return;
        }
        await ref.read(accountServiceProvider).startWebGoogleSignIn(
          onError: (e) {
            if (mounted) {
              ref.read(initialAccountErrorProvider.notifier).set(e);
            }
          },
        );
      });
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } on AccountException catch (e) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      final code = e.code;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(code == null || code.isEmpty
              ? accountErrorText(l10n, e.error)
              : '${accountErrorText(l10n, e.error)} (${l10n.accountErrorCode(code)})'),
          duration: const Duration(seconds: 8),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                '${l10n.accountErrorUnknown} (${l10n.accountErrorCode('unknown')})')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signIn() => _run(() async {
        if (!ref.read(firebaseReadyProvider)) {
          final ready = await ensureFirebaseInitialized();
          ref.read(firebaseReadyProvider.notifier).set(ready);
          ref.read(firebaseInitFailedProvider.notifier).set(!ready);
          if (!ready) {
            throw const AccountException(
                AccountError.notConfigured, 'firebase-init-failed');
          }
        }
        final user = await ref.read(accountServiceProvider).signInWithGoogle();
        if (!mounted || user == null) return;
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text((user.displayName ?? '').trim().isEmpty
              ? l10n.accountWelcomeGuest
              : l10n.accountWelcome(user.displayName!.trim())),
        ));
      });

  Future<void> _signOut() async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.accountSignOutTitle),
        content: Text(l10n.accountSignOutBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.accountSignOut),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _run(() async {
      await ref.read(accountServiceProvider).signOut();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.accountSignedOut)));
    });
  }

  Future<void> _deleteAccount() async {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.accountDeleteTitle),
        content: Text(l10n.accountDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.accountDeleteConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final uid = ref.read(accountUserProvider).value?.uid;
    await _run(() async {
      // Senkron kilidi: silme sürerken bulut ağacına yazı gitmez;
      // sonra yerel kuyruk/prefs/bağlantı temizliği yapılır.
      await withSyncBlocked(() async {
        await ref.read(accountServiceProvider).deleteAccount();
        if (uid != null) {
          await cleanupAfterAccountDeletion(
            db: ref.read(appDatabaseProvider),
            prefs: ref.read(sharedPreferencesProvider),
            uid: uid,
          );
        }
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.accountDeleted)));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final userAsync = ref.watch(accountUserProvider);
    final user = userAsync.value;
    final firebaseReady = ref.watch(firebaseReadyProvider);
    final firebaseInitFailed = ref.watch(firebaseInitFailedProvider);
    final initialAccountError = ref.watch(initialAccountErrorProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar:
          BrandAppBar(title: l10n.accountTitle, backTooltip: l10n.commonBack),
      body: BrandBackground(
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.only(top: 64),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Center(
                    child: GradientBadge(
                      colors: (BrandColors.green, const Color(0xFF12A150)),
                      size: 84,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.asset(
                          'assets/images/cetele_logo.png',
                          width: 64,
                          cacheWidth:
                              (64 * MediaQuery.devicePixelRatioOf(context))
                                  .round(),
                          height: 64,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (userAsync.isLoading && firebaseReady) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: BrandLoading(),
                    ),
                  ] else if (user == null) ...[
                    Text(
                      l10n.accountGuestTitle,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.accountGuestBody,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (initialAccountError != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        initialAccountError.code == null
                            ? accountErrorText(l10n, initialAccountError.error)
                            : '${accountErrorText(l10n, initialAccountError.error)} (${l10n.accountErrorCode(initialAccountError.code!)})',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    if (kIsWeb)
                      GoogleWebSignInButton(
                        locale: Localizations.localeOf(context).languageCode,
                      )
                    else
                      FilledButton.icon(
                        onPressed: _busy ? null : _signIn,
                        icon: const Icon(Icons.login_rounded),
                        label: Text(l10n.accountSignInGoogle),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                      ),
                    if (!firebaseReady && firebaseInitFailed) ...[
                      const SizedBox(height: 10),
                      Text(
                        l10n.accountErrorNotConfigured,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () async {
                        await ref
                            .read(sharedPreferencesProvider)
                            .setBool('account_intro_dismissed', true);
                        if (context.mounted) Navigator.maybePop(context);
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                      child: Text(l10n.accountContinueGuest),
                    ),
                  ] else ...[
                    BrandCard(
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundImage: user.photoUrl == null
                                ? null
                                : NetworkImage(user.photoUrl!),
                            child: user.photoUrl == null
                                ? const Icon(Icons.person_rounded, size: 28)
                                : null,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user.displayName ?? l10n.accountSignedInAs,
                                  style: theme.textTheme.titleMedium,
                                ),
                                if (user.email != null)
                                  Text(
                                    user.email!,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Icon(Icons.verified_user_rounded,
                              color: theme.colorScheme.secondary),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _ProfileCard(user: user),
                    const SizedBox(height: 16),
                    _SyncCard(uid: user.uid),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _busy ? null : _signOut,
                      icon: const Icon(Icons.logout_rounded),
                      label: Text(l10n.accountSignOut),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: _busy ? null : _deleteAccount,
                      icon: Icon(Icons.delete_forever_rounded,
                          color: theme.colorScheme.error),
                      label: Text(
                        l10n.accountDelete,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                  ],
                  if (isWebPlatform && !isStandalonePwa) ...[
                    const SizedBox(height: 28),
                    const _InstallSection(),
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

/// Ana ekrana / masaüstüne kur bölümü (Elver örneği, §2.3).
class _InstallSection extends StatefulWidget {
  const _InstallSection();

  @override
  State<_InstallSection> createState() => _InstallSectionState();
}

class _InstallSectionState extends State<_InstallSection> {
  bool _showSteps = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return BrandCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const GradientBadge(
                colors: (Color(0xFF0E5A6E), Color(0xFF1B9AAA)),
                size: 48,
                child: Icon(Icons.install_mobile_rounded,
                    color: BrandColors.cream, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(l10n.accountInstallTitle,
                    style: theme.textTheme.titleMedium),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            l10n.accountInstallBody,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: () async {
              if (canPromptInstall && await promptInstall()) return;
              if (mounted) setState(() => _showSteps = true);
            },
            icon: const Icon(Icons.download_rounded),
            label: Text(l10n.accountInstallButton),
          ),
          if (_showSteps || isIosSafari) ...[
            const SizedBox(height: 12),
            Text(
              isIosSafari
                  ? l10n.accountInstallIosSteps
                  : l10n.accountInstallManualSteps,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ],
      ),
    );
  }
}

/// Senkron durumu + manuel senkron + ilk giriş seçimi (§3.5-3.6).
class _SyncCard extends ConsumerWidget {
  const _SyncCard({required this.uid});

  final String uid;

  String _timeText(BuildContext context, int ms) {
    final dt = DateTime.fromMillisecondsSinceEpoch(ms);
    final localizations = MaterialLocalizations.of(context);
    return '${localizations.formatShortDate(dt)} '
        '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(dt))}';
  }

  Future<void> _choose(
      BuildContext context, WidgetRef ref, FirstSyncChoice choice) async {
    final l10n = AppLocalizations.of(context)!;
    if (choice == FirstSyncChoice.uploadReplace) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.syncUploadConfirmTitle),
          content: Text(l10n.syncUploadConfirmBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.syncChoiceUpload),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    await resolveFirstSync(ref, uid, choice);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final sync = ref.watch(syncStateProvider);
    final statusText = switch (sync.status) {
      SyncStatus.synced => l10n.syncStatusSynced,
      SyncStatus.syncing => l10n.syncStatusSyncing,
      SyncStatus.error => l10n.syncStatusError,
      SyncStatus.needsChoice => l10n.syncChoiceTitle,
      SyncStatus.idle => l10n.syncStatusIdle,
    };
    return BrandCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                sync.status == SyncStatus.error
                    ? Icons.sync_problem_rounded
                    : Icons.cloud_done_rounded,
                color: sync.status == SyncStatus.error
                    ? theme.colorScheme.error
                    : theme.colorScheme.secondary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(l10n.syncTitle, style: theme.textTheme.titleMedium),
              ),
              if (sync.status == SyncStatus.syncing)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(statusText, style: theme.textTheme.bodyMedium),
          if (sync.lastSyncedAt != null)
            Text(
              l10n.syncLastAt(_timeText(context, sync.lastSyncedAt!)),
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          if (sync.pending > 0)
            Text(
              l10n.syncPending('${sync.pending}'),
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          if (sync.status == SyncStatus.error && sync.errorCode != null)
            Text(
              l10n.accountErrorCode(sync.errorCode!),
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.error),
            ),
          if (sync.status == SyncStatus.needsChoice &&
              sync.assessment != null) ...[
            const SizedBox(height: 10),
            Text(
              l10n.syncChoiceBody(
                '${sync.assessment!.localPlayers}',
                '${sync.assessment!.localSessions}',
                '${sync.assessment!.cloudPlayers}',
                '${sync.assessment!.cloudSessions}',
              ),
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => _choose(context, ref, FirstSyncChoice.merge),
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52)),
              child: Text(l10n.syncChoiceMerge),
            ),
            const SizedBox(height: 4),
            Text(l10n.syncChoiceMergeBody,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () =>
                  _choose(context, ref, FirstSyncChoice.downloadReplace),
              style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52)),
              child: Text(l10n.syncChoiceDownload),
            ),
            const SizedBox(height: 4),
            Text(l10n.syncChoiceDownloadBody,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () =>
                  _choose(context, ref, FirstSyncChoice.uploadReplace),
              style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52)),
              child: Text(l10n.syncChoiceUpload),
            ),
            const SizedBox(height: 4),
            Text(l10n.syncChoiceUploadBody,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ] else ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: sync.status == SyncStatus.syncing
                  ? null
                  : () => runSync(ref, uid),
              icon: const Icon(Icons.sync_rounded),
              label: Text(l10n.syncNowButton),
              style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52)),
            ),
          ],
        ],
      ),
    );
  }
}

/// Profil kartı / ilk giriş kullanıcı adı kurulumu (§4.0-4.1).
class _ProfileCard extends ConsumerStatefulWidget {
  const _ProfileCard({required this.user});

  final AccountUser user;

  @override
  ConsumerState<_ProfileCard> createState() => _ProfileCardState();
}

class _ProfileCardState extends ConsumerState<_ProfileCard> {
  late final TextEditingController _username = TextEditingController(
      text: suggestUsername(widget.user.displayName, widget.user.email));
  Timer? _debounce;
  bool _searchable = true;
  bool _busy = false;
  bool? _available;
  bool _checking = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _username.dispose();
    super.dispose();
  }

  void _onChanged(String _) {
    _debounce?.cancel();
    setState(() {
      _available = null;
      _error = null;
    });
    _debounce = Timer(const Duration(milliseconds: 400), _check);
  }

  Future<void> _check() async {
    final name = normalizeUsername(_username.text);
    if (!isValidUsername(name)) {
      if (mounted) {
        setState(() {
          _available = null;
          _checking = false;
        });
      }
      return;
    }
    setState(() => _checking = true);
    try {
      final available =
          await ref.read(profileServiceProvider).isUsernameAvailable(name);
      if (!mounted) return;
      setState(() {
        _available = available;
        _checking = false;
      });
    } catch (_) {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _claim() async {
    final l10n = AppLocalizations.of(context)!;
    final name = normalizeUsername(_username.text);
    if (!isValidUsername(name)) {
      setState(() => _error = l10n.profileUsernameInvalid);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final claimed = await ref.read(profileServiceProvider).claimProfile(
            user: widget.user,
            username: name,
            searchable: _searchable,
          );
      // Kendi oyuncusu hesabına otomatik bağlanır (ekranı bekletmez).
      unawaited(ref
          .read(playerRepositoryProvider)
          .ensureSelfPlayer(claimed)
          .catchError((_) => 0));
      ref.invalidate(userProfileProvider(widget.user.uid));
    } on ProfileException catch (e) {
      if (!mounted) return;
      setState(() => _error = switch (e.error) {
            ProfileError.usernameTaken => l10n.profileUsernameTaken,
            ProfileError.invalidUsername => l10n.profileUsernameInvalid,
            _ => l10n.accountErrorUnknown,
          });
    } catch (e) {
      if (mounted) setState(() => _error = l10n.accountErrorUnknown);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _changeUsername(UserProfile profile) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: profile.username);
    Timer? debounce;
    bool? available;
    bool checking = false;
    String? error;
    bool saving = false;
    final changed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          final name = normalizeUsername(controller.text);
          final valid = isValidUsername(name);
          final same = name == profile.username;
          Future<void> check() async {
            if (!valid || same) return;
            setDialogState(() => checking = true);
            try {
              final result = await ref
                  .read(profileServiceProvider)
                  .isUsernameAvailable(name);
              if (dialogContext.mounted) {
                setDialogState(() {
                  available = result;
                  checking = false;
                });
              }
            } catch (_) {
              if (dialogContext.mounted) {
                setDialogState(() => checking = false);
              }
            }
          }

          return AlertDialog(
            title: Text(l10n.profileChangeUsername),
            content: SingleChildScrollView(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(l10n.profileChangeUsernameBody),
              const SizedBox(height: 14),
              TextField(
                key: const ValueKey('profile-change-username-input'),
                controller: controller,
                autocorrect: false,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: l10n.profileUsernameLabel,
                  hintText: l10n.profileUsernameHint,
                  prefixText: '@',
                  helperText: same
                      ? l10n.profileUsernameSame
                      : checking
                          ? l10n.profileChecking
                          : !valid
                              ? l10n.profileUsernameInvalid
                              : available == true
                                  ? l10n.profileUsernameAvailable
                                  : available == false
                                      ? l10n.profileUsernameTaken
                                      : null,
                  helperStyle: TextStyle(
                    color: available == true && !same
                        ? (Theme.of(dialogContext).brightness == Brightness.dark
                            ? BrandColors.mint
                            : BrandColors.green)
                        : Theme.of(dialogContext).colorScheme.error,
                  ),
                ),
                onChanged: (_) {
                  debounce?.cancel();
                  setDialogState(() {
                    available = null;
                    error = null;
                  });
                  debounce = Timer(const Duration(milliseconds: 400), check);
                },
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(error!,
                      style: TextStyle(
                          color: Theme.of(dialogContext).colorScheme.error)),
                ),
            ])),
            actions: [
              TextButton(
                onPressed:
                    saving ? null : () => Navigator.pop(dialogContext, false),
                child: Text(l10n.commonCancel),
              ),
              FilledButton(
                key: const ValueKey('profile-change-username-save'),
                onPressed: saving || !valid || same || available == false
                    ? null
                    : () async {
                        setDialogState(() {
                          saving = true;
                          error = null;
                        });
                        try {
                          final updated = await ref
                              .read(profileServiceProvider)
                              .changeUsername(
                                  profile: profile, newUsername: name);
                          unawaited(ref
                              .read(playerRepositoryProvider)
                              .ensureSelfPlayer(updated)
                              .catchError((_) => 0));
                          if (dialogContext.mounted) {
                            Navigator.pop(dialogContext, true);
                          }
                        } on ProfileException catch (e) {
                          if (dialogContext.mounted) {
                            setDialogState(() {
                              saving = false;
                              error = switch (e.error) {
                                ProfileError.usernameTaken =>
                                  l10n.profileUsernameTaken,
                                ProfileError.invalidUsername =>
                                  l10n.profileUsernameInvalid,
                                _ => l10n.accountErrorUnknown,
                              };
                            });
                          }
                        } catch (e) {
                          if (dialogContext.mounted) {
                            setDialogState(() {
                              saving = false;
                              error = l10n.accountErrorUnknown;
                            });
                          }
                        }
                      },
                child: saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(l10n.commonSave),
              ),
            ],
          );
        },
      ),
    );
    debounce?.cancel();
    // Diyalog çıkış animasyonu sürerken controller ağaçta olabilir.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) => controller.dispose());
    });
    if (changed == true && mounted) {
      ref.invalidate(userProfileProvider(widget.user.uid));
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.profileChangeUsernameDone)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final profileAsync = ref.watch(userProfileProvider(widget.user.uid));
    return BrandCard(
      child: profileAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: BrandLoading(),
        ),
        error: (error, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.profileLoadError),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () =>
                  ref.invalidate(userProfileProvider(widget.user.uid)),
              child: Text(l10n.syncNowButton),
            ),
          ],
        ),
        data: (profile) {
          if (profile == null) {
            final name = normalizeUsername(_username.text);
            final valid = isValidUsername(name);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.profileSetupTitle,
                    style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(l10n.profileSetupBody,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                const SizedBox(height: 14),
                TextField(
                  key: const ValueKey('profile-username-input'),
                  controller: _username,
                  autocorrect: false,
                  decoration: InputDecoration(
                    labelText: l10n.profileUsernameLabel,
                    hintText: l10n.profileUsernameHint,
                    prefixText: '@',
                    helperText: _checking
                        ? l10n.profileChecking
                        : !valid
                            ? l10n.profileUsernameInvalid
                            : _available == true
                                ? l10n.profileUsernameAvailable
                                : _available == false
                                    ? l10n.profileUsernameTaken
                                    : null,
                    helperStyle: TextStyle(
                      color: _available == true
                          ? (theme.brightness == Brightness.dark
                              ? BrandColors.mint
                              : BrandColors.green)
                          : theme.colorScheme.error,
                    ),
                  ),
                  onChanged: _onChanged,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.profileSearchableTitle),
                  subtitle: Text(l10n.profileSearchableBody),
                  value: _searchable,
                  onChanged: (v) => setState(() => _searchable = v),
                ),
                if (_error != null)
                  Text(_error!,
                      style: TextStyle(color: theme.colorScheme.error)),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed:
                      _busy || !valid || _available == false ? null : _claim,
                  style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52)),
                  child: _busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(l10n.profileClaimButton),
                ),
              ],
            );
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.profileTitle, style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundImage: profile.photoUrl == null
                        ? null
                        : NetworkImage(profile.photoUrl!),
                    child: profile.photoUrl == null
                        ? const Icon(Icons.person_rounded)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('@${profile.username}',
                            style: theme.textTheme.titleSmall),
                        Text('${l10n.profileCodeLabel}: ${profile.code}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    key: const ValueKey('profile-change-username'),
                    onPressed: _busy ? null : () => _changeUsername(profile),
                    icon: const Icon(Icons.edit_rounded),
                    label: Text(l10n.profileChangeUsername),
                  ),
                  IconButton(
                    tooltip: l10n.profileCopyCode,
                    icon: const Icon(Icons.copy_rounded),
                    onPressed: () async {
                      await Clipboard.setData(
                          ClipboardData(text: profile.code));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.profileCodeCopied)));
                      }
                    },
                  ),
                ],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.profileSearchableTitle),
                subtitle: Text(l10n.profileSearchableBody),
                value: profile.searchable,
                onChanged: _busy
                    ? null
                    : (v) async {
                        setState(() => _busy = true);
                        try {
                          await ref
                              .read(profileServiceProvider)
                              .setSearchable(profile, v);
                          ref.invalidate(userProfileProvider(widget.user.uid));
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text(l10n.accountErrorUnknown)));
                          }
                        } finally {
                          if (mounted) setState(() => _busy = false);
                        }
                      },
              ),
              SwitchListTile(
                key: const ValueKey('profile-taggable-switch'),
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.profileTaggableTitle),
                subtitle: Text(l10n.profileTaggableBody),
                value: profile.taggable,
                onChanged: _busy
                    ? null
                    : (v) async {
                        setState(() => _busy = true);
                        try {
                          await ref
                              .read(profileServiceProvider)
                              .setTaggable(profile, v);
                          ref.invalidate(userProfileProvider(widget.user.uid));
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text(l10n.accountErrorUnknown)));
                          }
                        } finally {
                          if (mounted) setState(() => _busy = false);
                        }
                      },
              ),
              const _BlockedList(),
            ],
          );
        },
      ),
    );
  }
}

/// Engellenenler (§5.3): engellenen etiketleyemez/etiketlenemez;
/// engel buradan kaldırılır.
class _BlockedList extends ConsumerWidget {
  const _BlockedList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final blocks = ref.watch(myBlocksProvider).value ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(),
        Text(l10n.blockedTitle, style: theme.textTheme.titleSmall),
        if (blocks.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              l10n.blockedEmpty,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        for (final block in blocks)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.block_rounded),
            title: Text(block.blockedName ??
                (block.blockedUsername != null
                    ? '@${block.blockedUsername}'
                    : block.blockedUid)),
            subtitle: block.blockedUsername == null
                ? null
                : Text('@${block.blockedUsername}'),
            trailing: TextButton(
              onPressed: () async {
                await ref.read(sharingServiceProvider).setBlocked(
                      blockedUid: block.blockedUid,
                      blocked: false,
                    );
                if (context.mounted) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(SnackBar(content: Text(l10n.unblockDone)));
                }
              },
              child: Text(l10n.unblockAction),
            ),
          ),
      ],
    );
  }
}
