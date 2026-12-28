import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_links.dart';
import '../../core/theme/brand_background.dart';
import '../../core/widgets/common_widgets.dart';
import '../../l10n/generated/app_localizations.dart';

/// Formspree isteklerinde kullanılan istemci (testlerde MockClient geçilir).
final feedbackClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

/// `device` alanını üretir: uygulama+sürüm, platform sürümü, model, dil (§5).
/// Testlerde sabit bir üretici geçilir (platform kanalları testte yok).
typedef FeedbackDeviceBuilder = Future<String> Function(String localeCode);

final feedbackDeviceBuilderProvider =
    Provider<FeedbackDeviceBuilder>((ref) => buildFeedbackDeviceDescription);

Future<String> buildFeedbackDeviceDescription(String localeCode) async {
  var app = 'Çetele';
  try {
    final info = await PackageInfo.fromPlatform();
    app = '${info.appName} ${info.version}';
  } catch (_) {
    // Platform kanalı yoksa uygulama adıyla devam et.
  }
  var platform = defaultTargetPlatform.name;
  var model = '';
  try {
    final plugin = DeviceInfoPlugin();
    if (kIsWeb) {
      final web = await plugin.webBrowserInfo;
      platform = 'Web ${web.browserName.name}';
      model = web.platform ?? '';
    } else {
      switch (defaultTargetPlatform) {
        case TargetPlatform.android:
          final info = await plugin.androidInfo;
          platform = 'Android ${info.version.release}';
          model = info.model;
        case TargetPlatform.iOS:
          final info = await plugin.iosInfo;
          platform = 'iOS ${info.systemVersion}';
          model = info.utsname.machine;
        case TargetPlatform.windows:
          final info = await plugin.windowsInfo;
          platform = 'Windows ${info.productName}';
          model = info.computerName;
        case TargetPlatform.macOS:
          final info = await plugin.macOsInfo;
          platform = 'macOS ${info.osRelease}';
          model = info.model;
        case TargetPlatform.linux:
          final info = await plugin.linuxInfo;
          platform = 'Linux ${info.name}';
          model = info.machineId ?? '';
        case TargetPlatform.fuchsia:
          platform = 'Fuchsia';
      }
    }
  } catch (_) {
    // Cihaz bilgisi alınamazsa platform adıyla devam et.
  }
  return [
    app,
    platform,
    if (model.isNotEmpty) model,
    localeCode,
  ].join(' · ');
}

enum _FeedbackStatus { form, sending, success, failure }

class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  final _guard = DoubleTapGuard();
  final _nameController = TextEditingController();
  final _messageController = TextEditingController();
  String _category = 'suggestion';
  _FeedbackStatus _status = _FeedbackStatus.form;
  bool _showRequired = false;

  @override
  void dispose() {
    _nameController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  String _categoryLabel(AppLocalizations l10n) => switch (_category) {
        'complaint' => l10n.feedbackCategoryComplaint,
        'other' => l10n.feedbackCategoryOther,
        _ => l10n.feedbackCategorySuggestion,
      };

  Future<void> _send() async {
    if (_guard.isBusy) return;
    final l10n = AppLocalizations.of(context)!;
    final message = _messageController.text.trim();
    if (message.isEmpty) {
      setState(() => _showRequired = true);
      return;
    }
    final localeCode = Localizations.localeOf(context).languageCode;
    setState(() => _showRequired = false);
    await _guard.run(() async {
      setState(() => _status = _FeedbackStatus.sending);
      var ok = false;
      try {
        final device =
            await ref.read(feedbackDeviceBuilderProvider)(localeCode);
        final response = await ref.read(feedbackClientProvider).post(
          Uri.parse(formspreeFeedbackUrl),
          headers: const {'Accept': 'application/json'},
          body: {
            'category': _categoryLabel(l10n),
            'name': _nameController.text.trim(),
            'message': message,
            'device': device,
            '_subject': l10n.feedbackSubject(_categoryLabel(l10n)),
          },
        ).timeout(const Duration(seconds: 10));
        ok = response.statusCode >= 200 && response.statusCode < 300;
      } catch (_) {
        ok = false;
      }
      if (!mounted) return;
      setState(() =>
          _status = ok ? _FeedbackStatus.success : _FeedbackStatus.failure);
    });
  }

  Future<void> _sendByEmail() async {
    final l10n = AppLocalizations.of(context)!;
    final localeCode = Localizations.localeOf(context).languageCode;
    final message = _messageController.text.trim();
    final device = await ref.read(feedbackDeviceBuilderProvider)(localeCode);
    final uri = Uri(
      scheme: 'mailto',
      path: feedbackEmail,
      queryParameters: {
        'subject': l10n.feedbackSubject(_categoryLabel(l10n)),
        'body':
            '${_nameController.text.trim()}\n${_categoryLabel(l10n)}\n\n$message\n\n$device',
      },
    );
    var opened = false;
    try {
      opened = await launchUrl(uri);
    } catch (_) {
      opened = false;
    }
    if (!opened && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.feedbackNoMailApp)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar:
          BrandAppBar(title: l10n.feedbackTitle, backTooltip: l10n.commonBack),
      body: BrandBackground(
        child: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: _status == _FeedbackStatus.success
                  ? _successView(l10n)
                  : _formView(l10n),
            ),
          ),
        ),
      ),
    );
  }

  Widget _formView(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final sending = _status == _FeedbackStatus.sending;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(l10n.feedbackSubtitle,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 16),
        Text(l10n.feedbackPrivacyNote,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 16),
        Text(l10n.feedbackCategorySuggestion,
            style: theme.textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (value, label) in [
              ('suggestion', l10n.feedbackCategorySuggestion),
              ('complaint', l10n.feedbackCategoryComplaint),
              ('other', l10n.feedbackCategoryOther),
            ])
              BrandChip(
                label: label,
                selected: _category == value,
                onSelected:
                    sending ? null : () => setState(() => _category = value),
              ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          restorationId: 'feedback-name',
          controller: _nameController,
          enabled: !sending,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(labelText: l10n.feedbackNameHint),
        ),
        const SizedBox(height: 16),
        TextField(
          restorationId: 'feedback-message',
          controller: _messageController,
          enabled: !sending,
          minLines: 5,
          maxLines: 8,
          decoration: InputDecoration(
            labelText: l10n.feedbackMessageHint,
            errorText: _showRequired ? l10n.feedbackMessageRequired : null,
          ),
          onChanged: (_) {
            if (_showRequired) setState(() => _showRequired = false);
          },
        ),
        const SizedBox(height: 16),
        if (_status == _FeedbackStatus.failure) ...[
          BrandCard(
            backgroundColor: theme.colorScheme.errorContainer,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.feedbackError,
                    style:
                        TextStyle(color: theme.colorScheme.onErrorContainer)),
                const SizedBox(height: 12),
                Row(children: [
                  FilledButton(
                      onPressed: sending ? null : _send,
                      child: Text(l10n.feedbackRetry)),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: _sendByEmail,
                    child: Text(l10n.feedbackSendViaEmail),
                  ),
                ]),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        FilledButton(
          onPressed: sending ? null : _send,
          child: sending
              ? Row(mainAxisSize: MainAxisSize.min, children: [
                  const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2)),
                  const SizedBox(width: 8),
                  Text(l10n.feedbackSending),
                ])
              : Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.send_rounded),
                  const SizedBox(width: 8),
                  Text(l10n.feedbackSend),
                ]),
        ),
      ],
    );
  }

  Widget _successView(AppLocalizations l10n) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(Icons.check_circle_rounded,
              size: 64, color: theme.colorScheme.primary),
          Text(l10n.feedbackSentTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold)),
          Text(l10n.feedbackSentSub,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: FilledButton(
              onPressed: () => Navigator.of(context).maybePop(),
              child: Text(l10n.commonOk),
            ),
          ),
        ],
      ),
    );
  }
}
