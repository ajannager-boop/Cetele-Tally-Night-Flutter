import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:cetele/core/model/player.dart';
import 'package:cetele/core/widgets/common_widgets.dart';
import 'package:cetele/l10n/generated/app_localizations.dart';
import 'package:cetele/features/kut/kut_engine.dart';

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
    this.restoreMeta,
  });

  final List<PlayerRecord> players;
  final Map<String, String> config;
  final AppLocalizations l;
  final void Function(Map<int, int> scores, Map<String, String> meta) onSave;
  final int roundIndex;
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
    if (task != null && _taskKeys().contains(task)) {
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

  List<String> _taskKeys() {
    final tasksRaw = widget.config['tasks'];
    if (tasksRaw != null && tasksRaw.isNotEmpty) {
      return tasksRaw.split(',')
          .where((k) => k.isNotEmpty && k != KutEngine.finalKey)
          .toSet()
          .toList();
    }
    final seriesId = int.tryParse(widget.config['series'] ?? '');
    if (seriesId == null || seriesId < 1 || seriesId > 6) return const [];
    final series = KutEngine.seriesById(seriesId);
    return series.taskKeys
        .where((k) => k != KutEngine.finalKey)
        .toList();
  }

  void _setTask(String? task) {
    setState(() => _taskKey = task);
  }

  int _computeSpeakerId() {
    if (_speakerId != null) return _speakerId!;
    final seats = widget.players.map((p) => p.id).toList();
    if (seats.isEmpty) return 0;
    final firstRaw = widget.config['firstSpeaker'];
    final first =
        int.tryParse(firstRaw ?? '') ?? seats.first;
    return KutEngine.speakerPlayerId(seats, first, widget.roundIndex + 1);
  }

  void _chooseOutcome(String outcome) {
    setState(() => _outcome = outcome);
  }

  bool get _taskSelected => _taskKey != null;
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
    final bonusEnabled = widget.config['speakerBonus'] == 'true';
    if (bonusEnabled) {
      final bonus = KutEngine.speakerBonusPoints(
        enabled: true,
        bonusPoints: int.tryParse(widget.config['speakerBonusPoints'] ?? '') ??
            KutEngine.defaultSpeakerBonusPoints,
        outcome: switch (_outcome) {
          'finished' => KutSpeakerOutcome.finished,
          'notOpened' => KutSpeakerOutcome.notOpened,
          _ => KutSpeakerOutcome.opened,
        },
      );
      final speakerId = _computeSpeakerId();
      scores[speakerId] = (scores[speakerId] ?? 0) + bonus;
    }
    return scores;
  }

  Map<String, String> _buildMeta() => {
        'task': _taskKey ?? '',
        'speaker': _computeSpeakerId().toString(),
        'mode': widget.config['mode'] ?? '',
        'speakerOutcome': _outcome,
      };

  @override
  Widget build(BuildContext context) {
    final l = widget.l;
    final taskKeys = _taskKeys();
    final taskLabel = _taskKey ?? l.kutTaskHint;
    final speakerId = _computeSpeakerId();
    final speakerName =
        widget.players.any((p) => p.id == speakerId)
            ? widget.players.firstWhere((p) => p.id == speakerId).fullName
            : '';
    final bonusEnabled = widget.config['speakerBonus'] == 'true';
    return BrandCard(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(taskLabel, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              key: ValueKey('kut-task-$_taskKey'),
              initialValue: _taskKey ?? (taskKeys.isEmpty ? null : taskKeys.first),
              decoration: InputDecoration(
                  labelText: l.kutTaskLabel(taskLabel), hintText: l.kutTaskHint),
              items: [
                const DropdownMenuItem<String>(value: null, child: Text('-')),
                for (final k in taskKeys)
                  DropdownMenuItem<String>(
                      value: k, child: Text(k)),
              ],
              onChanged: (v) => _setTask(v),
            ),
            const SizedBox(height: 8),
            Text(l.kutCurrentSpeaker(speakerName), style: Theme.of(context).textTheme.bodySmall),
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
                onPressed: _saveEnabled ? () => widget.onSave(_computeScores(), _buildMeta()) : null,
                child: Text(l.saveRound),
              ),
            ),
          ],
        ),
      ),
    );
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
              controller: c,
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
              label: const Text('Bitir'),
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
