import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/providers.dart';
import '../../l10n/generated/app_localizations.dart';
import 'history_providers.dart';

/// Geçmiş oyunu silme onayı + silme (tekli ve toplu aynı yol):
/// onay diyaloğu, kalıcı silme, sonuç bildirimi. Silme senkron
/// tombstone'u ve paylaşım aynası geri almayı da tetikler
/// (SessionRepository.deleteSessions). Silinen oyun sayısı döner;
/// vazgeçilirse/hata olursa 0.
Future<int> confirmDeleteHistoryGames(
  BuildContext context,
  WidgetRef ref,
  List<int> sessionIds,
) async {
  if (sessionIds.isEmpty) return 0;
  final l10n = AppLocalizations.of(context)!;
  final theme = Theme.of(context);
  final single = sessionIds.length == 1;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(single
          ? l10n.historyDeleteTitle
          : l10n.historyDeleteManyTitle(sessionIds.length)),
      content: Text(single
          ? l10n.historyDeleteConfirm
          : l10n.historyDeleteManyConfirm(sessionIds.length)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          key: const ValueKey('history-delete-confirm'),
          style: FilledButton.styleFrom(
            backgroundColor: theme.colorScheme.error,
            foregroundColor: theme.colorScheme.onError,
          ),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(l10n.commonDelete),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return 0;
  try {
    final deleted =
        await ref.read(sessionRepositoryProvider).deleteSessions(sessionIds);
    ref.invalidate(finishedSessionsProvider);
    if (context.mounted && deleted > 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.historyDeleted(deleted))));
    }
    return deleted;
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.historyDeleteFailed)));
    }
    return 0;
  }
}
