import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/db/providers.dart';
import '../../core/model/game_type.dart';
import '../../core/model/player.dart';
import '../../core/theme/brand_background.dart';
import '../../core/widgets/app_navigator.dart';
import '../../core/widgets/common_widgets.dart';
import '../../l10n/generated/app_localizations.dart';
import '../game/generic_game_screen.dart';
import '../players/players_screen.dart';
import 'kut_engine.dart';

final kutCustomSeriesProvider = StreamProvider<List<CustomSery>>(
    (ref) => ref.watch(customDefinitionRepositoryProvider).watchSeries());

/// Küt kurulum ekranı (§4.1 + §5):
/// oyuncu seçimi → seçenekler (seri/mod/ceza/bonus) →
/// koltuk sırası + ilk konuşan + hazır özeti.
class KutSetupScreen extends ConsumerStatefulWidget {
  const KutSetupScreen({super.key});

  @override
  ConsumerState<KutSetupScreen> createState() => _KutSetupScreenState();
}

class _KutSetupScreenState extends ConsumerState<KutSetupScreen> {
  var _step = 0;
  var _starting = false;
  final _guard = DoubleTapGuard();
  final List<int> _seatOrder = [];
  // Küt varsayılanları GameDefinitions.defaultsFor'da yoktur (altın test:
  // "Küt and Custom have no invented defaults"); kurulum ekranı kendi
  // varsayılanlarını taşır (§4.1).
  final Map<String, String> _config = {
    'mode': 'SELECTABLE',
    'series': '1',
    'islerPenalty': '25',
    'speakerBonus': 'false',
    'speakerBonusPoints': '50',
  };
  int? _firstSpeakerId;
  String _selectedSeries = '1';
  int? _selectedCustomSeriesId;

  @override
  void initState() {
    super.initState();
    _firstSpeakerId = null;
  }

  void _toggle(PlayerRecord player, bool selected) => setState(() {
        if (selected) {
          if (!_seatOrder.contains(player.id)) _seatOrder.add(player.id);
        } else {
          _seatOrder.remove(player.id);
        }
      });

  void _shuffle() => setState(() {
        final random = math.Random();
        _seatOrder.shuffle(random);
      });

  void _move(int from, int to) => setState(() {
        if (to < 0 || to >= _seatOrder.length) return;
        final id = _seatOrder.removeAt(from);
        _seatOrder.insert(to, id);
      });

  Future<void> _start() async {
    if (_guard.isBusy) return;
    await _guard.run(() async {
      setState(() => _starting = true);
      try {
        final allPlayers =
            await ref.read(playerRepositoryProvider).loadActiveOnce();
        final byId = {for (final p in allPlayers) p.id: p};
        final players = _seatOrder
            .map((id) => byId[id])
            .whereType<PlayerRecord>()
            .toList();
        if (players.length < 2 || _firstSpeakerId == null) return;

        final config = Map<String, String>.from(_config);
        config['firstSpeaker'] = _firstSpeakerId.toString();
        if (_selectedSeries.startsWith('custom:')) {
          final series = await ref
              .read(customDefinitionRepositoryProvider)
              .getSeries(_selectedCustomSeriesId ??
                  int.tryParse(_selectedSeries.split(':').last) ??
                  -1);
          if (series != null) {
            config['customSeries'] = series.id.toString();
            config['customName'] =
                series.name.replaceAll(RegExp(r'[;=]'), ' ');
            config['tasks'] = series.taskKeysJson;
            config.remove('series');
          }
        } else {
          config['series'] = _selectedSeries;
          config.remove('tasks');
          config.remove('customSeries');
          config.remove('customName');
        }

        final created = await ref.read(sessionRepositoryProvider).createSession(
              gameType: GameType.kut.storageKey,
              playersSeatOrder: players,
              config: config,
            );
        if (!mounted) return;
        Navigator.of(context).pushAndRemoveUntil<void>(
          MaterialPageRoute<void>(
              builder: (_) => GenericGameScreen(sessionId: created.$1)),
          (route) => route.isFirst,
        );
      } finally {
        if (mounted) setState(() => _starting = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final playersAsync = ref.watch(playersProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.setupTitle),
        leading: IconButton(
          onPressed: _step == 0 ? null : () => setState(() => _step -= 1),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: BrandBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Row(children: [
                      for (var index = 0; index < 3; index++)
                        Expanded(
                          child: Container(
                            height: 4,
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              color: index <= _step
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context)
                                      .colorScheme
                                      .outlineVariant,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                    ]),
                  ),
                  Expanded(
                    child: switch (_step) {
                      0 => _playersStep(l10n, playersAsync),
                      1 => _optionsStep(l10n),
                      _ => _seatStep(l10n),
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _primaryButton(l10n),
                        child: Text(switch (_step) {
                          0 => l10n.next,
                          1 => l10n.next,
                          _ => l10n.startGame,
                        }),
                      ),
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

  VoidCallback? _primaryButton(AppLocalizations l10n) {
    if (_starting) return null;
    return switch (_step) {
      0 => _seatOrder.length >= 2 ? () => setState(() => _step = 1) : null,
      1 => () => setState(() => _step = 2),
      _ => (_firstSpeakerId != null && _seatOrder.length >= 2) ? _start : null,
    };
  }

  Widget _playersStep(
          AppLocalizations l10n, AsyncValue<List<PlayerRecord>> players) =>
      Column(children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(children: [
            Expanded(
                child: Text(l10n.setupPlayers,
                    style: Theme.of(context).textTheme.titleLarge)),
            Text('${_seatOrder.length}'),
          ]),
        ),
        if (_seatOrder.isNotEmpty &&
            !KutEngine.isUsualPlayerCount(_seatOrder.length))
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(l10n.kutWarningOutOfRange,
                style: const TextStyle(color: Color(0xFFE8A33D))),
          ),
        if (_seatOrder.isNotEmpty && _seatOrder.length < 2)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(l10n.invalidPlayerCount,
                style:
                    TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        Expanded(
          child: players.when(
            data: (items) {
              final active = items.where((p) => !p.archived).toList();
              if (active.isEmpty) {
                return EmptyState(
                    icon: Icons.people_outline, message: l10n.noPlayers);
              }
              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                itemCount: active.length,
                itemBuilder: (context, index) {
                  final player = active[index];
                  return BrandCard(
                    child: CheckboxListTile(
                      value: _seatOrder.contains(player.id),
                      onChanged: (value) =>
                          _toggle(player, value ?? false),
                      title: Text(player.fullName),
                      secondary: PlayerAvatar(
                          label: player.initials,
                          colorIndex: player.colorIndex),
                    ),
                  );
                },
              );
            },
            error: (error, stack) => Center(child: Text(l10n.loadingError)),
            loading: () =>
                const Center(child: CircularProgressIndicator()),
          ),
        ),
        TextButton.icon(
          onPressed: () => AppNavigator.pushUnique<void>(
              context, 'players', (_) => const PlayersScreen()),
          icon: const Icon(Icons.person_add_alt_1),
          label: Text(l10n.addPlayer),
        ),
      ]);

  Widget _optionsStep(AppLocalizations l10n) {
    final customSeriesAsync = ref.watch(kutCustomSeriesProvider);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(l10n.setupOptions,
            style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 16),
        Text(l10n.kutSeries, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        RadioGroup<String>(
          groupValue: _selectedSeries,
          onChanged: (value) {
            if (value == null) return;
            setState(() {
              _selectedSeries = value;
              if (value.startsWith('custom:')) {
                _selectedCustomSeriesId = int.tryParse(value.split(':').last);
              }
            });
          },
          child: Column(children: [
            for (var id = 1; id <= 6; id++)
              RadioListTile<String>(
                value: id.toString(),
                contentPadding: EdgeInsets.zero,
                title: Text(switch (id) {
                  1 => l10n.kutSeriesName1,
                  2 => l10n.kutSeriesName2,
                  3 => l10n.kutSeriesName3,
                  4 => l10n.kutSeriesName4,
                  5 => l10n.kutSeriesName5,
                  _ => l10n.kutSeriesName6,
                }),
                subtitle: Text(
                    l10n.gameRoundCount(
                        KutEngine.totalRounds(KutEngine.seriesById(id)))),
              ),
            for (final s in customSeriesAsync.value ?? const <CustomSery>[])
              RadioListTile<String>(
                value: 'custom:${s.id}',
                contentPadding: EdgeInsets.zero,
                title: Text(s.name),
                subtitle: Text(
                    l10n.kutTaskCount(s.taskKeysJson
                        .split(',')
                        .where((k) => k.isNotEmpty)
                        .length)),
                secondary: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _confirmDeleteSeries(l10n, s),
                ),
              ),
          ]),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => _createCustomSeries(l10n),
            icon: const Icon(Icons.add),
            label: Text(l10n.kutCustomSeriesCreate),
          ),
        ),
        const SizedBox(height: 16),
        Text(l10n.gameMode, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          ChoiceChip(
            label: Text(l10n.modeSelectable),
            selected: _config['mode'] == 'SELECTABLE',
            onSelected: (_) =>
                setState(() => _config['mode'] = 'SELECTABLE'),
          ),
          ChoiceChip(
            label: Text(l10n.modeSequential),
            selected: _config['mode'] == 'SEQUENTIAL',
            onSelected: (_) =>
                setState(() => _config['mode'] = 'SEQUENTIAL'),
          ),
        ]),
        const SizedBox(height: 16),
        Text(l10n.kutIslerPenaltyPoints,
            style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final points in const [25, 50, 75])
            ChoiceChip(
              label: Text('$points'),
              selected: _config['islerPenalty'] == '$points',
              onSelected: (_) =>
                  setState(() => _config['islerPenalty'] = '$points'),
            ),
        ]),
        const SizedBox(height: 8),
        IntStepper(
          value: int.tryParse(_config['islerPenalty'] ?? '') ??
              KutEngine.defaultIslerPenaltyPoints,
          min: 0,
          max: 500,
          onChanged: (v) => setState(() => _config['islerPenalty'] = '$v'),
        ),
        const SizedBox(height: 16),
        Text(l10n.kutSpeakerBonus,
            style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          ChoiceChip(
            label: Text(l10n.kutBonusDisabled),
            selected: _config['speakerBonus'] != 'true',
            onSelected: (_) =>
                setState(() => _config['speakerBonus'] = 'false'),
          ),
          ChoiceChip(
            label: Text(l10n.kutBonusEnabled),
            selected: _config['speakerBonus'] == 'true',
            onSelected: (_) =>
                setState(() => _config['speakerBonus'] = 'true'),
          ),
        ]),
        if (_config['speakerBonus'] == 'true') ...[
          const SizedBox(height: 8),
          IntStepper(
            value: int.tryParse(_config['speakerBonusPoints'] ?? '') ??
                KutEngine.defaultSpeakerBonusPoints,
            min: 0,
            max: 500,
            onChanged: (v) =>
                setState(() => _config['speakerBonusPoints'] = '$v'),
          ),
        ],
      ],
    );
  }

  Future<void> _confirmDeleteSeries(
      AppLocalizations l10n, CustomSery series) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(series.name),
        content: Text(l10n.deleteGameConfirm),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel)),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.deleteGame)),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(customDefinitionRepositoryProvider).deleteSeries(series.id);
    if (_selectedCustomSeriesId == series.id) {
      setState(() {
        _selectedCustomSeriesId = null;
        _selectedSeries = '1';
      });
    }
  }

  Future<void> _createCustomSeries(AppLocalizations l10n) async {
    final created = await showDialog<CustomSery?>(
      context: context,
      builder: (_) => const _CustomSeriesDialog(),
    );
    if (created != null && mounted) {
      ref.invalidate(kutCustomSeriesProvider);
      setState(() {
        _selectedSeries = 'custom:${created.id}';
        _selectedCustomSeriesId = created.id;
      });
    }
  }

  Widget _seatStep(AppLocalizations l10n) {
    final playersAsync = ref.watch(playersProvider);
    final players = playersAsync.value ?? const <PlayerRecord>[];
    final byId = {for (final p in players) p.id: p};
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(children: [
          Expanded(
              child: Text(l10n.kutSeatOrder,
                  style: Theme.of(context).textTheme.titleLarge)),
          TextButton.icon(
            onPressed: _shuffle,
            icon: const Icon(Icons.shuffle),
            label: Text(l10n.kutShuffle),
          ),
        ]),
        for (var i = 0; i < _seatOrder.length; i++)
          BrandCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(children: [
              PlayerAvatar(
                  label: byId[_seatOrder[i]]?.initials ?? '?',
                  colorIndex: byId[_seatOrder[i]]?.colorIndex ?? 0),
              const SizedBox(width: 10),
              Expanded(
                  child: Text(byId[_seatOrder[i]]?.fullName ?? '')),
              IconButton(
                tooltip: l10n.kutMoveUp,
                onPressed: i == 0 ? null : () => _move(i, i - 1),
                icon: const Icon(Icons.arrow_upward),
              ),
              IconButton(
                tooltip: l10n.kutMoveDown,
                onPressed: i == _seatOrder.length - 1
                    ? null
                    : () => _move(i, i + 1),
                icon: const Icon(Icons.arrow_downward),
              ),
              IconButton(
                tooltip: l10n.kutFirstSpeaker,
                onPressed: () =>
                    setState(() => _firstSpeakerId = _seatOrder[i]),
                icon: Icon(
                  Icons.record_voice_over,
                  color: _firstSpeakerId == _seatOrder[i]
                      ? Theme.of(context).colorScheme.primary
                      : null,
                ),
              ),
            ]),
          ),
        if (_firstSpeakerId == null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(l10n.kutFirstSpeaker,
                style: Theme.of(context).textTheme.bodySmall),
          ),
        const SizedBox(height: 16),
        BrandCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.kutSummary,
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              Text('${l10n.kutSeries}: ${_selectedSeriesName(l10n)}'),
              Text('${l10n.gameMode}: '
                  '${_config['mode'] == 'SEQUENTIAL' ? l10n.modeSequential : l10n.modeSelectable}'),
              Text('${l10n.kutIslerPenalty}: ${_config['islerPenalty']}'),
              Text('${l10n.kutSpeakerBonus}: '
                  '${_config['speakerBonus'] == 'true' ? l10n.kutBonusEnabled : l10n.kutBonusDisabled}'),
            ],
          ),
        ),
      ],
    );
  }

  String _selectedSeriesName(AppLocalizations l10n) {
    if (_selectedSeries.startsWith('custom:')) {
      final id = int.tryParse(_selectedSeries.split(':').last);
      final series = ref.watch(kutCustomSeriesProvider).value ??
          const <CustomSery>[];
      return series
              .where((s) => s.id == id)
              .map((s) => s.name)
              .firstOrNull ??
          l10n.kutCustomSeries;
    }
    return switch (_selectedSeries) {
      '1' => l10n.kutSeriesName1,
      '2' => l10n.kutSeriesName2,
      '3' => l10n.kutSeriesName3,
      '4' => l10n.kutSeriesName4,
      '5' => l10n.kutSeriesName5,
      _ => l10n.kutSeriesName6,
    };
  }
}

/// Özel seri oluşturma diyaloğu: isim + sıralı görev seçimi.
class _CustomSeriesDialog extends ConsumerStatefulWidget {
  const _CustomSeriesDialog();

  @override
  ConsumerState<_CustomSeriesDialog> createState() =>
      _CustomSeriesDialogState();
}

class _CustomSeriesDialogState extends ConsumerState<_CustomSeriesDialog> {
  final _nameController = TextEditingController();
  final List<String> _tasks = [];
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save(AppLocalizations l10n) async {
    if (_saving) return;
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = l10n.kutCustomSeriesNameRequired);
      return;
    }
    if (_tasks.isEmpty) {
      setState(() => _error = l10n.kutCustomSeriesAtLeastOneTask);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final repo = ref.read(customDefinitionRepositoryProvider);
      final id = await repo.addSeries(
          name: name, taskKeys: _tasks.join(','));
      final created = await repo.getSeries(id);
      if (mounted) Navigator.of(context).pop(created);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = l10n.loadingError;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final remaining = KutEngine.regularTasks
        .where((t) => !_tasks.contains(t))
        .toList();
    return AlertDialog(
      title: Text(l10n.kutCustomSeriesCreate),
      content: SizedBox(
        width: 460,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
            controller: _nameController,
            autofocus: true,
            decoration: InputDecoration(labelText: l10n.kutCustomSeriesName),
          ),
          const SizedBox(height: 12),
          if (_tasks.isNotEmpty) ...[
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final task in _tasks)
                  InputChip(
                    label: Text(task),
                    onDeleted: () => setState(() => _tasks.remove(task)),
                  ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          SizedBox(
            height: 200,
            child: ListView.builder(
              itemCount: remaining.length,
              itemBuilder: (context, index) {
                final task = remaining[index];
                return ListTile(
                  dense: true,
                  title: Text(task),
                  trailing: const Icon(Icons.add),
                  onTap: () => setState(() => _tasks.add(task)),
                );
              },
            ),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_error!,
                  style: TextStyle(
                      color: Theme.of(context).colorScheme.error)),
            ),
        ]),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _saving ? null : () => _save(l10n),
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
