import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/install/install_prompt.dart';
import '../../core/sync/sync_models.dart';
import '../../core/sync/sync_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_background.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/common_widgets.dart';
import '../../l10n/generated/app_localizations.dart';
import 'account_service.dart';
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
              onError: (e) =>
                  ref.read(initialAccountErrorProvider.notifier).set(e),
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
                '${l10n.accountErrorUnknown} (${l10n.accountErrorCode('$e')})')),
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
          content: Text(l10n.accountWelcome(user.displayName ?? '')),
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
    await _run(() async {
      await ref.read(accountServiceProvider).deleteAccount();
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
                      child: Center(child: CircularProgressIndicator()),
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
                      onPressed: () => Navigator.maybePop(context),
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
                          const Icon(Icons.verified_user_rounded,
                              color: BrandColors.gold),
                        ],
                      ),
                    ),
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
                    : BrandColors.gold,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(l10n.syncTitle,
                    style: theme.textTheme.titleMedium),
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
              style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant),
            ),
          if (sync.pending > 0)
            Text(
              l10n.syncPending('${sync.pending}'),
              style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant),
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
                style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant)),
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
                style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant)),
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
                style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant)),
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
