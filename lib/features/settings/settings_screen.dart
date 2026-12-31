import 'package:flutter/foundation.dart' show compute;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_links.dart';
import '../../core/backup/backup_file_service.dart';
import '../../core/backup/backup_manager.dart';
import '../../core/db/providers.dart';
import '../../core/settings/settings.dart';
import '../../core/sync/sync_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_background.dart';
import '../../core/widgets/app_navigator.dart';
import '../../core/widgets/common_widgets.dart';
import '../../l10n/generated/app_localizations.dart';
import '../account/account_screen.dart';
import '../account/profile_service.dart';
import '../account/account_service.dart';
import '../feedback/feedback_screen.dart';
import '../history/history_providers.dart';
import '../sharing/sharing_service.dart';
import '../statistics/statistics_screen.dart';

final appVersionProvider = FutureProvider<String?>((ref) async {
  try {
    final info = await PackageInfo.fromPlatform();
    return info.version;
  } catch (_) {
    return null;
  }
});

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _guard = DoubleTapGuard();

  /// Android: yedek sonucu kart içi metin (snackbar değil).
  String? _backupMessage;

  Future<void> _exportBackup() async {
    if (_guard.isBusy) return;
    await _guard.run(() async {
      final l10n = AppLocalizations.of(context)!;
      try {
        final json =
            await BackupManager.exportJson(ref.read(appDatabaseProvider));
        final saved = await ref.read(backupFileServiceProvider).save(
              fileName: 'cetele-yedek.json',
              text: json,
            );
        if (!mounted) return;
        if (saved) {
          setState(() => _backupMessage = l10n.backupExportDone);
        }
      } catch (_) {
        if (!mounted) return;
        setState(() => _backupMessage = l10n.backupError);
      }
    });
  }

  Future<void> _importBackup() async {
    if (_guard.isBusy) return;
    await _guard.run(() async {
      final l10n = AppLocalizations.of(context)!;
      String? text;
      try {
        text = await ref.read(backupFileServiceProvider).pick();
      } on BackupTooLargeException {
        if (mounted) {
          setState(() => _backupMessage = l10n.backupTooLarge);
        }
        return;
      } catch (_) {
        if (mounted) {
          setState(() => _backupMessage = l10n.backupError);
        }
        return;
      }
      if (!mounted || text == null) return;
      if (text.length > maxBackupBytes) {
        setState(() => _backupMessage = l10n.backupTooLarge);
        return;
      }
      // Tek ayrıştırma, UI isolate'i dışında.
      final document = await compute(BackupManager.parseAndValidate, text);
      if (!mounted) return;
      if (document == null) {
        setState(() => _backupMessage = l10n.backupInvalid);
        return;
      }
      final preview = document.preview;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.backupImport),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.backupImportSummary(
                  preview.playerCount,
                  preview.gameCount,
                  preview.activeGameCount,
                  preview.roundCount)),
              const SizedBox(height: 8),
              Text(l10n.backupImportConfirm),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.commonCancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.commonOk),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      // Import senkron kimliğini koparır: önce aynaları geri al,
      // sonra ilk-senkron seçimini yeniden sorulacak duruma getir.
      await ref.read(sharingServiceProvider).withdrawAllSharing();
      if (!mounted) return;
      final ok = await BackupManager.importDocument(
          ref.read(appDatabaseProvider), document);
      if (!mounted) return;
      if (ok) {
        await resetSyncIdentityAfterImport(ref.read(sharedPreferencesProvider));
        if (!mounted) return;
        ref.invalidate(finishedSessionsProvider);
        ref.invalidate(statisticsProvider);
        setState(() => _backupMessage = l10n.backupImportDone);
      } else {
        setState(() => _backupMessage = l10n.backupError);
      }
    });
  }

  Future<void> _openPrivacy() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await launchUrl(Uri.parse(privacyPolicyUrl),
          mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (!opened && mounted) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.privacyOpenFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final settings = ref.watch(appSettingsProvider);
    final version = ref.watch(appVersionProvider).value;
    final notifier = ref.read(appSettingsProvider.notifier);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar:
          BrandAppBar(title: l10n.settingsTitle, backTooltip: l10n.commonBack),
      body: BrandBackground(
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.only(top: 64),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _AccountSettingsCard(),
                  const SizedBox(height: 16),
                  // Android paritesi: dil/tema kart içinde radyo satırları
                  // (çip değil).
                  BrandCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SectionTitle(l10n.settingsLanguage),
                        const SizedBox(height: 4),
                        for (final (value, label) in [
                          ('system', l10n.settingsLanguageSystem),
                          ('tr', l10n.settingsLanguageTr),
                          ('en', l10n.settingsLanguageEn),
                        ])
                          _SettingsRadioRow(
                            label: label,
                            selected: settings.language == value,
                            onTap: () => notifier.setLanguage(value),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  BrandCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SectionTitle(l10n.settingsTheme),
                        const SizedBox(height: 4),
                        for (final (value, label) in [
                          ('system', l10n.settingsThemeSystem),
                          ('light', l10n.settingsThemeLight),
                          ('dark', l10n.settingsThemeDark),
                        ])
                          _SettingsRadioRow(
                            label: label,
                            selected: settings.theme == value,
                            onTap: () => notifier.setTheme(value),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  BrandCard(
                    child: Column(
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.settingsSound),
                          subtitle: Text(l10n.settingsSoundSub),
                          value: settings.sound,
                          onChanged: notifier.setSound,
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.settingsVibration),
                          subtitle: Text(l10n.settingsVibrationSub),
                          value: settings.vibration,
                          onChanged: notifier.setVibration,
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.settingsKeepScreen),
                          subtitle: Text(l10n.settingsKeepScreenSub),
                          value: settings.keepScreenOn,
                          onChanged: notifier.setKeepScreenOn,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  BrandCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SectionTitle(l10n.backupTitle),
                        const SizedBox(height: 4),
                        Text(l10n.backupSub,
                            style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant)),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton(
                                onPressed: _exportBackup,
                                child: Text(l10n.backupExport),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: _importBackup,
                                child: Text(l10n.backupImport),
                              ),
                            ),
                          ],
                        ),
                        if (_backupMessage != null) ...[
                          const SizedBox(height: 8),
                          Text(_backupMessage!,
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(color: theme.colorScheme.primary)),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  BrandCard(
                    onTap: () => AppNavigator.pushUnique<void>(
                      context,
                      'feedback',
                      (_) => const FeedbackScreen(),
                    ),
                    child: Row(children: [
                      Icon(Icons.feedback_rounded,
                          color: theme.colorScheme.primary),
                      const SizedBox(width: 16),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(l10n.settingsFeedback,
                                style: theme.textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w600)),
                            Text(l10n.settingsFeedbackSub,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant))
                          ])),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  BrandCard(
                    onTap: _openPrivacy,
                    child: Row(children: [
                      Icon(Icons.privacy_tip_rounded,
                          color: theme.colorScheme.primary),
                      const SizedBox(width: 16),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(l10n.settingsPrivacy,
                                style: theme.textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w600)),
                            Text(l10n.settingsPrivacySub,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant))
                          ])),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  BrandCard(
                    child: Row(children: [
                      Icon(Icons.info_rounded,
                          color: theme.colorScheme.primary),
                      const SizedBox(width: 16),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(l10n.settingsAbout,
                                style: theme.textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w600)),
                            Text(l10n.settingsVersion(version ?? '—'),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant)),
                          ])),
                    ]),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ayarlar > Hesap bölümü (§2.2): giriş durumu + hesap ekranı.
class _AccountSettingsCard extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final user = ref.watch(accountUserProvider).value;
    final sync = ref.watch(syncStateProvider);
    return BrandCard(
      onTap: () => AppNavigator.pushUnique<void>(
          context, 'account', (_) => const AccountScreen()),
      child: Row(children: [
        CircleAvatar(
          radius: 24,
          child: _settingsAvatarChild(ref, user?.uid),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.settingsAccount, style: theme.textTheme.titleMedium),
              Text(
                user == null
                    ? l10n.settingsAccountGuest
                    : _settingsIdentity(ref, user.uid, l10n),
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              if (user != null)
                Text(
                  switch (sync.status) {
                    SyncStatus.synced => l10n.syncStatusSynced,
                    SyncStatus.syncing => l10n.syncStatusSyncing,
                    SyncStatus.error => l10n.syncStatusError,
                    SyncStatus.needsChoice => l10n.syncChoiceTitle,
                    SyncStatus.idle => l10n.syncStatusIdle,
                  },
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: sync.status == SyncStatus.error
                        ? theme.colorScheme.error
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ]),
    );
  }
}

/// Android RadioRow paritesi: tam genişlik tıklanabilir satır,
/// radyo düğmesi + bodyLarge etiket, dikey 4dp dolgu.
class _SettingsRadioRow extends StatelessWidget {
  const _SettingsRadioRow(
      {required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: selected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Android SectionTitle: 4×20 altın çubuk + titleLarge, alt 6 boşluk.
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(children: [
          Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(
              color: BrandColors.gold,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Text(text, style: Theme.of(context).textTheme.titleLarge),
        ]),
      );
}

Widget _settingsAvatarChild(WidgetRef ref, String? uid) {
  if (uid == null) return const Icon(Icons.account_circle_rounded, size: 28);
  final profile = ref.watch(userProfileProvider(uid)).value;
  if (profile == null) {
    return const Icon(Icons.account_circle_rounded, size: 28);
  }
  return Text(profile.username.characters.first.toUpperCase());
}

String _settingsIdentity(WidgetRef ref, String uid, AppLocalizations l10n) {
  final profile = ref.watch(userProfileProvider(uid)).value;
  return profile == null ? l10n.accountSignedInAs : '@${profile.username}';
}
