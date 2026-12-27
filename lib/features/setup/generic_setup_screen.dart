import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/db/providers.dart';
import '../../core/model/game_definitions.dart';
import '../../core/model/game_type.dart';
import '../../core/model/player.dart';
import '../../core/theme/brand_background.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/app_navigator.dart';
import '../../l10n/generated/app_localizations.dart';
import '../game/generic_game_screen.dart';
import '../players/players_screen.dart';

class GenericSetupScreen extends ConsumerStatefulWidget {
  const GenericSetupScreen({super.key, required this.type});
  final GameType type;
  @override
  ConsumerState<GenericSetupScreen> createState() => _GenericSetupScreenState();
}

class _GenericSetupScreenState extends ConsumerState<GenericSetupScreen> {
  var _step = 0;
  var _starting = false;
  late Map<String, String> _config = GameDefinitions.defaultsFor(widget.type);
  // Koltuk sırası = seçim sırası (eşli takımlar buna göre kurulur).
  final List<int> _selected = [];

  List<(String, String)> _modeOptions(AppLocalizations l10n) => switch (widget.type) {
        GameType.king => [('choice', l10n.modeChoice), ('fixed', l10n.modeFixed)],
        GameType.okey101 || GameType.okeyClassic || GameType.pisti => [('single', l10n.modeSingle), ('teams', l10n.modeTeams)],
        GameType.batak => [('ihale', l10n.modeAuction), ('esli', l10n.modeTeams), ('koz_maca', l10n.modeKozMaca), ('gommeli', l10n.modeGommeli)],
        GameType.kut => [('SELECTABLE', l10n.modeSelectable), ('SEQUENTIAL', l10n.modeSequential)],
        _ => const [],
      };

  void _toggle(PlayerRecord player, bool selected) => setState(() {
        if (selected) {
          if (!_selected.contains(player.id)) _selected.add(player.id);
        } else {
          _selected.remove(player.id);
        }
        _config = GameDefinitions.configForPlayerCount(widget.type, _config, _selected.length);
      });

  Future<void> _start() async {
    if (_starting) return;
    setState(() => _starting = true);
    try {
      final allPlayers =
          await ref.read(playerRepositoryProvider).loadActiveOnce();
      final byId = {for (final p in allPlayers) p.id: p};
      final players =
          _selected.map((id) => byId[id]).whereType<PlayerRecord>().toList();
      final created = await ref.read(sessionRepositoryProvider).createSession(gameType: widget.type.storageKey, playersSeatOrder: players, config: _config);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => GenericGameScreen(sessionId: created.$1)),
      (route) => route.isFirst,
    );
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final playersAsync = ref.watch(playersProvider);
    final options = _modeOptions(l10n);
    final modeKey = switch (widget.type) { GameType.king => 'kingMode', _ => 'mode' };
    final currentMode = _config[modeKey] ?? (options.isEmpty ? '' : options.first.$1);
    final selectedCount = _selected.length;
    final validCount = GameDefinitions.playerCountValid(widget.type, _config, selectedCount);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.setupTitle), leading: IconButton(onPressed: _step == 0 ? null : () => setState(() => _step = 0), icon: const Icon(Icons.arrow_back))),
      body: BrandBackground(child: SafeArea(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 850), child: Column(children: [
        Padding(padding: const EdgeInsets.all(20), child: Row(children: [for (var index = 0; index < 2; index++) Expanded(child: Container(height: 4, margin: const EdgeInsets.symmetric(horizontal: 4), decoration: BoxDecoration(color: index <= _step ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.outlineVariant, borderRadius: BorderRadius.circular(4))))])),
        Expanded(child: _step == 0 ? _playerStep(l10n, playersAsync, selectedCount, validCount) : _optionsStep(l10n, options, modeKey, currentMode)),
        Padding(
          padding: const EdgeInsets.all(20),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _step == 0
                  ? (validCount
                      ? () => setState(() {
                            _config = GameDefinitions.configForPlayerCount(
                                widget.type, _config, selectedCount);
                            _step = 1;
                          })
                      : null)
                  : (_starting ? null : _start),
              child: _starting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(_step == 0 ? l10n.next : l10n.startGame),
            ),
          ),
        ),
      ]))))),
    );
  }

  Widget _playerStep(AppLocalizations l10n, AsyncValue<List<PlayerRecord>> players, int count, bool validCount) => Column(children: [
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Row(children: [Expanded(child: Text(l10n.setupPlayers, style: Theme.of(context).textTheme.titleLarge)), Text('$count')])),
        if (!validCount && count > 0) Padding(padding: const EdgeInsets.all(12), child: Text(l10n.invalidPlayerCount, style: TextStyle(color: Theme.of(context).colorScheme.error))),
        Expanded(child: players.when(data: (items) => items.isEmpty ? EmptyState(icon: Icons.people_outline, message: l10n.noPlayers) : ListView.builder(padding: const EdgeInsets.symmetric(horizontal: 14), itemCount: items.length, itemBuilder: (context, index) { final player = items[index]; return BrandCard(child: CheckboxListTile(value: _selected.contains(player.id), onChanged: (value) => _toggle(player, value ?? false), title: Text(player.fullName), secondary: PlayerAvatar(label: player.initials, colorIndex: player.colorIndex))); }), error: (error, stack) => Center(child: Text(l10n.loadingError)), loading: () => const Center(child: CircularProgressIndicator()))),
        TextButton.icon(onPressed: () => AppNavigator.pushUnique<void>(context, 'players', (_) => const PlayersScreen()), icon: const Icon(Icons.person_add_alt_1), label: Text(l10n.addPlayer)),
      ]);

  Widget _optionsStep(AppLocalizations l10n, List<(String, String)> options, String key, String current) => ListView(padding: const EdgeInsets.all(20), children: [
        Text(l10n.setupOptions, style: Theme.of(context).textTheme.titleLarge),
        if (options.isNotEmpty) ...[
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(initialValue: options.any((item) => item.$1 == current) ? current : options.first.$1, decoration: InputDecoration(labelText: l10n.gameMode), items: [for (final (value, label) in options) DropdownMenuItem(value: value, child: Text(label))], onChanged: (value) { if (value != null) setState(() => _config = {..._config, key: value}); }),
        ],
        if (widget.type == GameType.king) ...[
          const SizedBox(height: 16),
          Text(l10n.kingMadeRule, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (value, label) in [('ignored', l10n.kingMadeIgnored), ('counted', l10n.kingMadeCounted), ('celebrate', l10n.kingMadeCelebrate)])
                ChoiceChip(
                  label: Text(label),
                  selected: (_config['kingMadeRule'] ?? 'ignored') == value,
                  onSelected: (_) => setState(() => _config = {..._config, 'kingMadeRule': value}),
                ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        BrandCard(child: Text('${l10n.setupPlayers}: ${_selected.length}')),
      ]);
}
