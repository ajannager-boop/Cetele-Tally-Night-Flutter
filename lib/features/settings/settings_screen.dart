import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_links.dart';
import '../../core/backup/backup_file_service.dart';
import '../../core/backup/backup_manager.dart';
import '../../core/db/providers.dart';
import '../../core/settings/settings.dart';
import '../../core/theme/brand_background.dart';
import '../../core/widgets/app_navigator.dart';
import '../../core/widgets/common_widgets.dart';
import '../../l10n/generated/app_localizations.dart';
import '../account/account_screen.dart';
import '../account/account_service.dart';
import '../feedback/feedback_screen.dart';
import '../history/history_providers.dart';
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

  Future<void> _exportBackup() async {
    if (_guard.isBusy) return;
    await _guard.run(() async {
      final l10n = AppLocalizations.of(context)!;
      final messenger = ScaffoldMessenger.of(context);
      try {
        final json =
            await BackupManager.exportJson(ref.read(appDatabaseProvider));
        final saved = await ref.read(backupFileServiceProvider).save(
              fileName: 'cetele-yedek.json',
              text: json,
            );
        if (!mounted) return;
        if (saved) {
          messenger.showSnackBar(SnackBar(content: Text(l10n.backupExported)));
        }
      } catch (_) {
        if (!mounted) return;
        messenger
            .showSnackBar(SnackBar(content: Text(l10n.backupExportFailed)));
      }
    });
  }

  Future<void> _importBackup() async {
    if (_guard.isBusy) return;
    await _guard.run(() async {
      final l10n = AppLocalizations.of(context)!;
      final messenger = ScaffoldMessenger.of(context);
      String? text;
      try {
        text = await ref.read(backupFileServiceProvider).pick();
      } catch (_) {
        text = null;
      }
      if (!mounted || text == null) return;
      if (utf8.encode(text).length > maxBackupBytes) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.backupTooLarge)));
        return;
      }
      final preview = BackupManager.previewJson(text);
      if (preview == null) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.backupInvalid)));
        return;
      }
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.backupPreviewTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.backupPreviewPlayers(preview.playerCount)),
              Text(l10n.backupPreviewGames(preview.gameCount)),
              Text(l10n.backupPreviewActive(preview.activeGameCount)),
              Text(l10n.backupPreviewRounds(preview.roundCount)),
              const SizedBox(height: 12),
              Text(
                l10n.backupOverwriteWarning,
                style:
                    TextStyle(color: Theme.of(dialogContext).colorScheme.error),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.backupImport),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      final ok =
          await BackupManager.importJson(ref.read(appDatabaseProvider), text);
      if (!mounted) return;
      if (ok) {
        ref.invalidate(finishedSessionsProvider);
        ref.invalidate(statisticsProvider);
        messenger.showSnackBar(SnackBar(content: Text(l10n.backupImported)));
      } else {
        messenger
            .showSnackBar(SnackBar(content: Text(l10n.backupImportFailed)));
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
      appBar: BrandAppBar(title: l10n.settings, backTooltip: l10n.back),
      body: BrandBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _AccountSettingsCard(),
                  const SizedBox(height: 18),
                  Text(l10n.settingsLanguage,
                      style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (value, label) in [
                        ('system', l10n.settingsLanguageSystem),
                        ('tr', l10n.settingsLanguageTr),
                        ('en', l10n.settingsLanguageEn),
                      ])
                        BrandChip(
                          label: label,
                          selected: settings.language == value,
                          onSelected: () => notifier.setLanguage(value),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(l10n.settingsTheme, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (value, label) in [
                        ('system', l10n.settingsThemeSystem),
                        ('light', l10n.settingsThemeLight),
                        ('dark', l10n.settingsThemeDark),
                      ])
                        BrandChip(
                          label: label,
                          selected: settings.theme == value,
                          onSelected: () => notifier.setTheme(value),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  BrandCard(
                    child: Column(
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.settingsSound),
                          value: settings.sound,
                          onChanged: notifier.setSound,
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.settingsVibration),
                          value: settings.vibration,
                          onChanged: notifier.setVibration,
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.settingsKeepScreenOn),
                          value: settings.keepScreenOn,
                          onChanged: notifier.setKeepScreenOn,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  BrandCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Icon(Icons.backup, color: theme.colorScheme.primary),
                          const SizedBox(width: 10),
                          Text(l10n.settingsBackup,
                              style: theme.textTheme.titleMedium),
                        ]),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            OutlinedButton.icon(
                              onPressed: _exportBackup,
                              icon: const Icon(Icons.file_upload),
                              label: Text(l10n.backupExport),
                            ),
                            OutlinedButton.icon(
                              onPressed: _importBackup,
                              icon: const Icon(Icons.file_download),
                              label: Text(l10n.backupImport),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  BrandCard(
                    onTap: () => AppNavigator.pushUnique<void>(
                      context,
                      'feedback',
                      (_) => const FeedbackScreen(),
                    ),
                    child: Row(children: [
                      Icon(Icons.chat_bubble, color: theme.colorScheme.primary),
                      const SizedBox(width: 10),
                      Expanded(child: Text(l10n.settingsFeedback)),
                      const Icon(Icons.chevron_right),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  BrandCard(
                    onTap: _openPrivacy,
                    child: Row(children: [
                      Icon(Icons.privacy_tip, color: theme.colorScheme.primary),
                      const SizedBox(width: 10),
                      Expanded(child: Text(l10n.settingsPrivacy)),
                      const Icon(Icons.open_in_new, size: 18),
                    ]),
                  ),
                  const SizedBox(height: 12),
                  BrandCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.settingsAbout,
                            style: theme.textTheme.titleMedium),
                        const SizedBox(height: 6),
                        Text('Çetele - Tally Night'),
                        if (version != null) Text(l10n.versionLabel(version)),
                      ],
                    ),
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
    return BrandCard(
      onTap: () => AppNavigator.pushUnique<void>(
          context, 'account', (_) => const AccountScreen()),
      child: Row(children: [
        CircleAvatar(
          radius: 24,
          backgroundImage:
              user?.photoUrl == null ? null : NetworkImage(user!.photoUrl!),
          child: user?.photoUrl == null
              ? const Icon(Icons.account_circle, size: 28)
              : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.settingsAccount,
                  style: theme.textTheme.titleMedium),
              Text(
                user == null
                    ? l10n.settingsAccountGuest
                    : (user.displayName ?? user.email ?? l10n.accountSignedInAs),
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right),
      ]),
    );
  }
}
