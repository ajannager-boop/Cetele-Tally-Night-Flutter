import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/widgets/common_widgets.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:cetele/features/kut/kut_engine.dart';
import 'package:cetele/features/kut/kut_task_names.dart';

/// Serinin görevleri + otomatik son el (final_round): config'de özel
/// görev listesi varsa o, yoksa seçili serinin görevleri.
List<String> kutAllTaskKeys(Map<String, String> config) {
  final tasksRaw = config['tasks'];
  if (tasksRaw != null && tasksRaw.isNotEmpty) {
    final tasks = tasksRaw
        .split(',')
        .where((k) => k.isNotEmpty && k != KutEngine.finalKey)
        .toSet()
        .toList();
    return [...tasks, KutEngine.finalKey];
  }
  final seriesId = int.tryParse(config['series'] ?? '');
  final series = KutEngine.seriesById(
      (seriesId == null || seriesId < 1 || seriesId > 6) ? 1 : seriesId);
  return [...series.taskKeys, KutEngine.finalKey];
}

/// Tüm görevler + final eli oynandı mı (Android bitiş kuralı: final
/// elden sonra oyun biter).
bool kutAllTasksPlayed(
    Map<String, String> config, Iterable<Map<String, String>> playedMetas) {
  final played = <String>{
    for (final meta in playedMetas)
      if ((meta['task'] ?? '').isNotEmpty) meta['task']!,
  };
  final all = kutAllTaskKeys(config);
  return all.isNotEmpty && all.every(played.contains);
}

/// Tur sonucu görünümünden seçilen eylem (Android KutResultScreen:
/// sonraki el / şimdi bitir / skorları düzenle).
enum KutRoundResultAction { nextRound, editScores, finishNow }

/// El kaydedilince tur sonucu: görev, oyuncu tur puanları (kalan +
/// ceza + konuşan bonusu kırılımıyla), toplamlar ve sıralama
/// (en düşük toplam önde). Kapatılırsa sonraki ele geçilmiş sayılır.
Future<KutRoundResultAction?> showKutRoundResultDialog(
  BuildContext context, {
  required List<PlayerRecord> players,
  required String taskKey,
  required int roundIndex,
  required int totalRounds,
  required Map<int, int> roundScores,
  required Map<int, int> penaltyByPlayerId,
  required Map<int, int> speakerBonusByPlayerId,
  required Map<int, int> totalsByPlayerId,
}) {
  final l = AppLocalizations.of(context)!;
  final lang = Localizations.localeOf(context).languageCode;
  final ranked = [...players]..sort((a, b) {
      final byTotal =
          (totalsByPlayerId[a.id] ?? 0).compareTo(totalsByPlayerId[b.id] ?? 0);
      return byTotal != 0
          ? byTotal
          : players.indexOf(a).compareTo(players.indexOf(b));
    });
  return showDialog<KutRoundResultAction>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l.kutRoundResultTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.kutRoundOfTotal(roundIndex, totalRounds),
                  style: Theme.of(dialogContext).textTheme.labelLarge),
              Text(l.kutTaskLabel(kutTaskName(taskKey, lang)),
                  style: Theme.of(dialogContext).textTheme.titleMedium),
              const SizedBox(height: 12),
              Row(children: [
                const Expanded(child: SizedBox.shrink()),
                Text(l.kutRoundPoints,
                    style: Theme.of(dialogContext).textTheme.labelMedium),
                SizedBox(
                  width: 72,
                  child: Text(l.kutTotalLabel,
                      textAlign: TextAlign.end,
                      style: Theme.of(dialogContext).textTheme.labelMedium),
                ),
              ]),
              const Divider(),
              for (var i = 0; i < ranked.length; i++) ...[
                Builder(builder: (context) {
                  final p = ranked[i];
                  final remaining = roundScores[p.id] ?? 0;
                  final penalty = penaltyByPlayerId[p.id] ?? 0;
                  final bonus = speakerBonusByPlayerId[p.id] ?? 0;
                  final breakdown = l.kutBreakdownFormat(remaining, penalty) +
                      (bonus != 0
                          ? ' · ${l.kutBreakdownBonusFormat(bonus > 0 ? '+$bonus' : '$bonus')}'
                          : '');
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(children: [
                      Text('${i + 1}',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(width: 8),
                      PlayerAvatar(label: p.initials, colorIndex: p.colorIndex),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.fullName,
                                style: Theme.of(context).textTheme.bodyLarge),
                            Text(breakdown,
                                style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                      Text('${remaining + penalty + bonus}',
                          style: Theme.of(context).textTheme.titleMedium),
                      SizedBox(
                        width: 72,
                        child: Text('${totalsByPlayerId[p.id] ?? 0}',
                            textAlign: TextAlign.end,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                    color:
                                        Theme.of(context).colorScheme.primary)),
                      ),
                    ]),
                  );
                }),
              ],
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => Navigator.pop(
                    dialogContext, KutRoundResultAction.nextRound),
                child: Text(l.kutNextRound),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => Navigator.pop(
                    dialogContext, KutRoundResultAction.finishNow),
                child: Text(l.kutFinishNow),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => Navigator.pop(
                    dialogContext, KutRoundResultAction.editScores),
                child: Text(l.kutEditScores),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Küt / Amerikano giriş paneli (§4.1 + §5 Küt oyun).
///
/// Task ve konuşan meta'su doldurulur; skor girişi yalnız sayı (0..1.000.000,
/// boş geçersiz). "Bitir" çipi 0 yazar; konuşan bonusu açıksa üçlü sonuç
/// seçimi yapılır ve bonus puanı konuşana eklenir.
class KutPanel extends StatefulWidget {
  const KutPanel({
    super.key,
    required this.players,
    required this.config,
    required this.l,
    required this.onSave,
    this.roundIndex = 0,
    this.playedMetas = const [],
    this.restoreMeta,
  });

  final List<PlayerRecord> players;
  final Map<String, String> config;
  final AppLocalizations l;
  final void Function(Map<int, int> scores, Map<String, String> meta) onSave;
  final int roundIndex;

  /// Oynanmış ellerin meta'ları: görev takibi bunlardan türetilir.
  final List<Map<String, String>> playedMetas;
  final Map<String, String>? restoreMeta;

  @override
  State<KutPanel> createState() => _KutPanelState();
}

class _KutPanelState extends State<KutPanel> {
  String? _taskKey;
  int? _speakerId;
  String _outcome = 'opened';
  final Map<int, TextEditingController> _controllers = {};
  final Set<int> _bitirdiIds = {};
  static const List<String> _outcomeOptions = [
    'finished',
    'opened',
    'notOpened'
  ];

  @override
  void initState() {
    super.initState();
    for (final p in widget.players) {
      _controllers[p.id] = TextEditingController();
    }
    _applyRestore();
  }

  void _applyRestore() {
    final meta = widget.restoreMeta;
    if (meta == null) return;
    final task = meta['task'];
    if (task != null && _allTaskKeys().contains(task)) {
      _taskKey = task;
    }
    final speaker = int.tryParse(meta['speaker'] ?? '');
    if (speaker != null && widget.players.any((p) => p.id == speaker)) {
      _speakerId = speaker;
    }
    final outcome = meta['speakerOutcome'];
    if (outcome != null && _outcomeOptions.contains(outcome)) {
      _outcome = outcome;
    }
    final scores = meta['scores'];
    if (scores != null && scores.isNotEmpty) {
      for (final part in scores.split(',')) {
        final seg = part.split(':');
        if (seg.length != 2) continue;
        final id = int.tryParse(seg[0]);
        if (id != null && _controllers.containsKey(id)) {
          _controllers[id]!.text = seg[1];
        }
      }
    }
  }

  List<String> _allTaskKeys() => kutAllTaskKeys(widget.config);

  Set<String> get _playedTasks => {
        for (final meta in widget.playedMetas)
          if ((meta['task'] ?? '').isNotEmpty) meta['task']!,
      };

  bool get _sequential =>
      (widget.config['mode'] ?? 'SELECTABLE') == 'SEQUENTIAL';

  /// Seçilebilir görevler: oynanmışlar çıkılır; final tüm görevler
  /// bitmeden kilitli; sıralı modda sıradaki tek görev.
  List<String> _availableTaskKeys() {
    final all = _allTaskKeys();
    final played = _playedTasks;
    final remaining = all.where((k) => !played.contains(k)).toList();
    if (_sequential) {
      return remaining.isEmpty ? const [] : [remaining.first];
    }
    final regularRemaining =
        remaining.where((k) => k != KutEngine.finalKey).toList();
    return [
      ...regularRemaining,
      if (regularRemaining.isEmpty && remaining.contains(KutEngine.finalKey))
        KutEngine.finalKey,
    ];
  }

  void _setTask(String? task) {
    setState(() => _taskKey = task);
  }

  int _computeSpeakerId() {
    if (_speakerId != null) return _speakerId!;
    final seats = widget.players.map((p) => p.id).toList();
    if (seats.isEmpty) return 0;
    final firstRaw = widget.config['firstSpeaker'];
    final first = int.tryParse(firstRaw ?? '') ?? seats.first;
    return KutEngine.speakerPlayerId(seats, first, widget.roundIndex + 1);
  }

  void _chooseOutcome(String outcome) {
    setState(() => _outcome = outcome);
  }

  bool get _taskSelected =>
      _sequential ? _availableTaskKeys().isNotEmpty : _taskKey != null;

  String? get _effectiveTaskKey => _sequential
      ? (_availableTaskKeys().isEmpty ? null : _availableTaskKeys().first)
      : _taskKey;
  bool get _saveEnabled =>
      _taskSelected &&
      widget.players.every((p) {
        final c = _controllers[p.id];
        if (c == null || c.text.trim().isEmpty) return false;
        final v = int.tryParse(c.text.trim());
        if (v == null || v < 0 || v > KutEngine.maxScore) return false;
        return true;
      });

  Map<int, int> _computeScores() {
    final scores = <int, int>{};
    for (final p in widget.players) {
      final c = _controllers[p.id];
      var v = 0;
      if (c != null && c.text.trim().isNotEmpty) {
        v = int.tryParse(c.text.trim()) ?? 0;
      }
      if (_bitirdiIds.contains(p.id)) v = 0;
      scores[p.id] = v;
    }
    // Konuşan bonusu skora gömülmez; ayrı kalem (speaker_bonus) olarak
    // oyun ekranı yazar, undo'da silinir.
    return scores;
  }

  Map<String, String> _buildMeta() => {
        'task': _effectiveTaskKey ?? '',
        'speaker': _computeSpeakerId().toString(),
        'mode': widget.config['mode'] ?? 'SELECTABLE',
        'speakerOutcome': _outcome,
      };

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    final taskKeys = _availableTaskKeys();
    final effectiveTask =
        _sequential && taskKeys.isNotEmpty ? taskKeys.first : _taskKey;
    final lang = Localizations.localeOf(context).languageCode;
    final taskLabel = effectiveTask == null
        ? l.kutTaskHint
        : kutTaskName(effectiveTask, lang);
    final speakerId = _computeSpeakerId();
    final speakerName = widget.players.any((p) => p.id == speakerId)
        ? widget.players.firstWhere((p) => p.id == speakerId).fullName
        : '';
    final bonusEnabled = widget.config['speakerBonus'] == 'true';
    // Aktif Küt oyunundan geri çıkış onay ister (Android KutGameScreen
    // BackHandler + çıkış dialogu); oyun kaydedilidir, ana sayfadan
    // devam edilir.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit();
      },
      child: BrandCard(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(taskLabel, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (_sequential)
                Text(taskLabel, style: Theme.of(context).textTheme.bodyLarge)
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final k in taskKeys)
                      ChoiceChip(
                        label: Text(kutTaskName(k, lang)),
                        selected: _taskKey == k,
                        onSelected: (_) => _setTask(k),
                      ),
                  ],
                ),
              const SizedBox(height: 8),
              Text(l.kutCurrentSpeaker(speakerName),
                  style: Theme.of(context).textTheme.bodySmall),
              if (bonusEnabled) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _outcomeOptions.map((o) {
                    return ChoiceChip(
                      label: Text(switch (o) {
                        'finished' => l.kutOutcomeFinished,
                        'notOpened' => l.kutOutcomeNotOpened,
                        _ => l.kutOutcomeOpened,
                      }),
                      selected: _outcome == o,
                      onSelected: (v) => _chooseOutcome(o),
                    );
                  }).toList(),
                ),
              ],
              const Divider(),
              for (final p in widget.players) ...[
                _playerRow(p),
              ],
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saveEnabled
                      ? () => widget.onSave(_computeScores(), _buildMeta())
                      : null,
                  child: Text(l.saveRound),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmExit() async {
    final l = widget.l;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.kutExitTitle),
        content: Text(l.kutExitConfirm),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l.cancel)),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l.kutExit)),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  Widget _playerRow(PlayerRecord p) {
    final c = _controllers[p.id]!;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          PlayerAvatar(label: p.initials, colorIndex: p.colorIndex),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              restorationId: 'kut-score-${p.id}',
              controller: c,
              onChanged: (_) => setState(() {}),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                  labelText: widget.l.scoreValue(p.fullName),
                  hintText: widget.l.kutScoreEntry),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: ChoiceChip(
              label: Text(widget.l.kutFinishChip),
              selected: _bitirdiIds.contains(p.id),
              onSelected: (v) => setState(() {
                if (v) {
                  _bitirdiIds.add(p.id);
                  c.text = '0';
                } else {
                  _bitirdiIds.remove(p.id);
                }
              }),
            ),
          ),
        ],
      ),
    );
  }
}
