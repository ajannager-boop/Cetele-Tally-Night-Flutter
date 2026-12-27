import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/providers.dart';
import '../../core/model/game_definitions.dart';
import '../../core/model/game_type.dart';
import '../../core/model/player.dart';
import '../../core/theme/brand_background.dart';
import '../../core/widgets/common_widgets.dart';
import '../../l10n/generated/app_localizations.dart';
import '../game/generic_game_screen.dart';
import '../players/players_screen.dart';

/// Android'deki iki adımlı jenerik kurulum (§4.0/§5):
/// 1) seçim sırası koltuk sırası olacak şekilde oyuncu seçimi,
/// 2) oyuna özel seçenekler + katlanabilir "Puan ayarları".
class GenericSetupScreen extends ConsumerStatefulWidget {
  const GenericSetupScreen({
    super.key,
    required this.type,
    this.initialConfig,
  });

  final GameType type;

  /// Özel oyun tanımından gelen config. Verilirse varsayılanların yerine
  /// kullanılır ve kurulumda değiştirilemez (Android davranışı).
  final Map<String, String>? initialConfig;

  @override
  ConsumerState<GenericSetupScreen> createState() => _GenericSetupScreenState();
}

class _GenericSetupScreenState extends ConsumerState<GenericSetupScreen> {
  var _step = 0;
  var _starting = false;
  late Map<String, String> _config = {
    ...GameDefinitions.defaultsFor(widget.type),
    ...?widget.initialConfig,
  };

  // Koltuk sırası = seçim sırası (eşli takımlar buna göre kurulur).
  final List<int> _selected = [];

  bool get _isCustomDefinition =>
      widget.type == GameType.custom && widget.initialConfig != null;

  int _int(String key, int fallback) =>
      int.tryParse(_config[key] ?? '') ?? fallback;

  void _set(String key, String value) {
    setState(() {
      _config = {..._config, key: value};
      _normalizeAfterChange(key);
    });
  }

  void _setInt(String key, int value) => _set(key, '$value');

  /// Birbirine bağlı seçeneklerin Android'deki uyumlamaları.
  void _normalizeAfterChange(String changedKey) {
    switch (widget.type) {
      case GameType.batak:
        if (changedKey == 'mode' || changedKey == 'profile') {
          // Hedef varsayılanı moda/profiline bağlıdır; eski varsayılan
          // yeni modda geçersizse yenisiyle değiştirilir (§4.5).
          if (_config['endMode'] == 'target') {
            final target = _int('endValue', 0);
            const defaults = {51, 201, 501};
            if (target <= 0 || defaults.contains(target)) {
              _config = {..._config, 'endValue': '${_batakTargetDefault()}'};
            }
          }
        }
        if (changedKey == 'endMode' && _config['endMode'] == 'target') {
          final target = _int('endValue', 0);
          if (target <= 20) {
            _config = {..._config, 'endValue': '${_batakTargetDefault()}'};
          }
        }
        if (changedKey == 'endMode' && _config['endMode'] == 'hands') {
          if (!const [5, 7, 10, 11, 15, 20].contains(_int('endValue', 11))) {
            _config = {..._config, 'endValue': '11'};
          }
        }
      case GameType.pisti:
        if (changedKey == 'endMode') {
          _config = {
            ..._config,
            'endValue': _config['endMode'] == 'hands' ? '1' : '101',
          };
        }
      case GameType.tavla:
        if (changedKey == 'tavlaPreset') {
          final on = _config['tavlaPreset'] == 'modern';
          if (_config['tavlaPreset'] != 'custom') {
            _config = {
              ..._config,
              'cube': on ? 'on' : 'off',
              'katmerli': on ? 'on' : 'off',
              'crawford': on ? 'on' : 'off',
            };
          }
        } else if (const {'cube', 'katmerli', 'crawford'}
            .contains(changedKey)) {
          final values = [
            _config['cube'],
            _config['katmerli'],
            _config['crawford'],
          ];
          _config = {
            ..._config,
            'tavlaPreset': values.every((v) => v == 'off')
                ? 'traditional'
                : values.every((v) => v == 'on')
                    ? 'modern'
                    : 'custom',
          };
        }
        if (changedKey == 'endMode') {
          _config = {
            ..._config,
            'endValue': switch (_config['endMode']) {
              'hands' => '10',
              'free' => _config['endValue'] ?? '5',
              _ => '5',
            },
          };
        }
      case GameType.okeyClassic:
        if (changedKey == 'endMode') {
          _config = {
            ..._config,
            'endValue': _config['endMode'] == 'fixed' ? '13' : '20',
          };
        }
        if (changedKey == 'dropBase') {
          _config = {..._config, 'dropProfile': 'custom'};
        }
      default:
        break;
    }
  }

  int _batakTargetDefault() {
    if (_config['mode'] == 'koz_maca') return 201;
    return _config['profile'] == 'x10' ? 501 : 51;
  }

  void _toggle(PlayerRecord player, bool selected) => setState(() {
        if (selected) {
          if (!_selected.contains(player.id)) _selected.add(player.id);
        } else {
          _selected.remove(player.id);
        }
        _config = GameDefinitions.configForPlayerCount(
          widget.type,
          _config,
          _selected.length,
        );
      });

  Future<void> _addPlayerInline(AppLocalizations l10n) async {
    final first = TextEditingController();
    final last = TextEditingController();
    String? error;
    final createdId = await showDialog<int>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.addPlayer),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const ValueKey('setup-add-first-name'),
                controller: first,
                autofocus: true,
                decoration: InputDecoration(labelText: l10n.firstName),
              ),
              TextField(
                key: const ValueKey('setup-add-last-name'),
                controller: last,
                decoration: InputDecoration(labelText: l10n.lastName),
              ),
              if (error != null) ...[
                const SizedBox(height: 12),
                Text(
                  error!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () async {
                if (first.text.trim().isEmpty) {
                  setDialogState(() => error = l10n.requiredName);
                  return;
                }
                final repo = ref.read(playerRepositoryProvider);
                if (await repo.isDuplicate(first.text, last.text)) {
                  setDialogState(() => error = l10n.duplicatePlayer);
                  return;
                }
                final id = await repo.addPlayer(first.text, last.text);
                if (dialogContext.mounted) Navigator.pop(dialogContext, id);
              },
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
    // Dialog çıkış animasyonu sürerken controller'lar hâlâ ağaçta olabilir.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        first.dispose();
        last.dispose();
      });
    });
    if (createdId == null || !mounted) return;
    setState(() {
      if (!_selected.contains(createdId)) _selected.add(createdId);
      _config = GameDefinitions.configForPlayerCount(
        widget.type,
        _config,
        _selected.length,
      );
    });
  }

  Future<void> _start() async {
    if (_starting ||
        !GameDefinitions.playerCountValid(
          widget.type,
          _config,
          _selected.length,
        )) {
      return;
    }
    setState(() => _starting = true);
    try {
      final allPlayers =
          await ref.read(playerRepositoryProvider).loadActiveOnce();
      final byId = {for (final p in allPlayers) p.id: p};
      final players =
          _selected.map((id) => byId[id]).whereType<PlayerRecord>().toList();
      if (players.length != _selected.length) return;
      final created = await ref.read(sessionRepositoryProvider).createSession(
            gameType: widget.type.storageKey,
            playersSeatOrder: players,
            config: Map.unmodifiable(_config),
          );
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil<void>(
        MaterialPageRoute<void>(
          builder: (_) => GenericGameScreen(sessionId: created.$1),
        ),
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
    final selectedCount = _selected.length;
    final stepOneValid = GameDefinitions.setupValidPlayerCounts(
      widget.type,
      _config,
    ).contains(selectedCount);
    final startValid = GameDefinitions.playerCountValid(
      widget.type,
      _config,
      selectedCount,
    );

    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _step == 1) setState(() => _step = 0);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_config['name'] ?? l10n.setupTitle),
          leading: IconButton(
            tooltip: l10n.back,
            onPressed: () {
              if (_step == 1) {
                setState(() => _step = 0);
              } else {
                Navigator.of(context).maybePop();
              }
            },
            icon: const Icon(Icons.arrow_back),
          ),
        ),
        body: BrandBackground(
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 850),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        children: [
                          for (var index = 0; index < 2; index++)
                            Expanded(
                              child: Container(
                                height: 4,
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 4),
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
                        ],
                      ),
                    ),
                    Expanded(
                      child: _step == 0
                          ? _playerStep(
                              l10n,
                              playersAsync,
                              selectedCount,
                              stepOneValid,
                            )
                          : _optionsStep(l10n, startValid),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          key: ValueKey(
                            _step == 0 ? 'setup-next' : 'setup-start',
                          ),
                          onPressed: _step == 0
                              ? (stepOneValid
                                  ? () => setState(() {
                                        _config = GameDefinitions
                                            .configForPlayerCount(
                                          widget.type,
                                          _config,
                                          selectedCount,
                                        );
                                        _step = 1;
                                      })
                                  : null)
                              : (_starting || !startValid ? null : _start),
                          child: _starting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : Text(
                                  _step == 0 ? l10n.next : l10n.startGame,
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _playerStep(
    AppLocalizations l10n,
    AsyncValue<List<PlayerRecord>> players,
    int count,
    bool validCount,
  ) =>
      Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.setupPlayers,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Text('$count'),
              ],
            ),
          ),
          if (!validCount && count > 0)
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                l10n.invalidPlayerCount,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          Expanded(
            child: players.when(
              data: (items) => items.isEmpty
                  ? EmptyState(
                      icon: Icons.people_outline,
                      message: l10n.noPlayers,
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final player = items[index];
                        final order = _selected.indexOf(player.id);
                        return BrandCard(
                          child: CheckboxListTile(
                            key: ValueKey('setup-player-${player.id}'),
                            value: order >= 0,
                            onChanged: (value) =>
                                _toggle(player, value ?? false),
                            title: Text(player.fullName),
                            secondary: PlayerAvatar(
                              label: player.initials,
                              colorIndex: player.colorIndex,
                            ),
                            subtitle: order >= 0
                                ? Text(l10n.selectionOrder(order + 1))
                                : null,
                            controlAffinity: ListTileControlAffinity.trailing,
                          ),
                        );
                      },
                    ),
              error: (error, stack) => Center(child: Text(l10n.loadingError)),
              loading: () => const Center(child: CircularProgressIndicator()),
            ),
          ),
          TextButton.icon(
            key: const ValueKey('setup-add-player'),
            onPressed: () => _addPlayerInline(l10n),
            icon: const Icon(Icons.person_add_alt_1),
            label: Text(l10n.addPlayer),
          ),
        ],
      );

  Widget _optionsStep(AppLocalizations l10n, bool startValid) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      children: [
        Text(
          l10n.setupOptions,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        BrandCard(
          child: Text('${l10n.setupPlayers}: ${_selected.length}'),
        ),
        if (!startValid) ...[
          const SizedBox(height: 12),
          Text(
            l10n.setupIncompatibleMode,
            key: const ValueKey('setup-incompatible-mode'),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: 16),
        ..._gameOptions(l10n),
        if (!_isCustomDefinition) ...[
          const SizedBox(height: 16),
          BrandCard(
            padding: EdgeInsets.zero,
            child: ExpansionTile(
              key: const ValueKey('score-settings'),
              title: Text(l10n.scoreSettings),
              childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
              children: _pointSettings(l10n),
            ),
          ),
        ],
      ],
    );
  }

  List<Widget> _gameOptions(AppLocalizations l10n) => switch (widget.type) {
        GameType.king => _kingOptions(l10n),
        GameType.okey101 => _okey101Options(l10n),
        GameType.okeyClassic => _classicOptions(l10n),
        GameType.batak => _batakOptions(l10n),
        GameType.pisti => _pistiOptions(l10n),
        GameType.tavla => _tavlaOptions(l10n),
        GameType.custom => _customSummary(l10n),
        GameType.kut => const [],
      };

  List<Widget> _kingOptions(AppLocalizations l10n) => [
        _chips(l10n.gameMode, 'kingMode', [
          ('choice', l10n.modeChoice),
          ('fixed', l10n.modeFixed),
        ]),
        if (_config['kingMode'] == 'choice')
          _chips(l10n.kingFirstFourPenalty, 'kingFirstFourPenalty', [
            ('on', l10n.optionOn),
            ('off', l10n.optionOff),
          ]),
        _chips(l10n.kingBatanRule, 'kingBatanRule', [
          ('minus10', l10n.batanMinus10),
          ('belowZero', l10n.batanBelowZero),
        ]),
        _intChips(l10n.kingThreshold, 'threshold', const [10, 11, 12, 13]),
        _chips(l10n.kingMadeRule, 'kingMadeRule', [
          ('ignored', l10n.kingMadeIgnored),
          ('counted', l10n.kingMadeCounted),
          ('celebrate', l10n.kingMadeCelebrate),
        ]),
      ];

  List<Widget> _okey101Options(AppLocalizations l10n) => [
        _modeChips(l10n),
        _intChips(l10n.handsCount, 'hands', const [3, 5, 7, 9, 11]),
        if (_config['mode'] != 'teams')
          _chips(l10n.lossRule, 'lossRule', [
            ('last1', l10n.lossLast1),
            ('last2', l10n.lossLast2),
          ]),
        _intChips(l10n.penaltyPoints, 'penaltyPoints', const [50, 101, 202]),
        _chips(l10n.pairsNotOpenRule, 'pairsNotOpenRule', [
          ('flat', l10n.ruleFlat),
          ('multiplied', l10n.ruleMultiplied),
        ]),
        _chips(l10n.deckOutRule, 'deckOutRule', [
          ('full', l10n.deckFull),
          ('half', l10n.deckHalf),
          ('cancel', l10n.deckCancel),
        ]),
        if (_config['mode'] == 'teams') ...[
          _onOff(l10n.kafaRule, 'kafa'),
          _chips(l10n.eldenPartner, 'eldenPartner', [
            ('penalty', l10n.partnerPenalty),
            ('zero', l10n.partnerZero),
          ]),
        ],
      ];

  List<Widget> _classicOptions(AppLocalizations l10n) => [
        _modeChips(l10n),
        _chips(l10n.endMode, 'endMode', [
          ('race', l10n.endRace),
          ('fixed', l10n.endFixedHands),
        ]),
        if (_config['endMode'] == 'fixed')
          _intChips(
            l10n.handsCount,
            'endValue',
            const [7, 9, 11, 13, 15, 17, 19, 21],
          )
        else ...[
          _intChips(l10n.startPoints, 'startPoints', const [12, 20, 30]),
          _stepper(l10n.startPoints, 'startPoints', 1, 200, 20),
        ],
        _chips(l10n.dropProfile, 'dropProfile', [
          ('1/2', '1/2'),
          ('2/4', '2/4'),
          ('custom', l10n.optionCustom),
        ]),
        if (_config['dropProfile'] == 'custom')
          _stepper(l10n.dropBase, 'dropBase', 1, 5, 2),
        _onOff(l10n.indicator, 'indicator'),
        if (_config['mode'] == 'teams')
          _chips(l10n.teamScoring, 'teamScoring', [
            ('team', l10n.teamTotalScoring),
            ('individual', l10n.individualScoring),
          ]),
      ];

  List<Widget> _batakOptions(AppLocalizations l10n) => [
        _chips(l10n.gameMode, 'mode', [
          ('ihale', l10n.modeAuction),
          ('esli', l10n.modeTeams),
          ('koz_maca', l10n.modeKozMaca),
          ('gommeli', l10n.modeGommeli),
        ]),
        if (_config['mode'] != 'koz_maca')
          _chips(l10n.scoringProfile, 'profile', [
            ('el_kadar', l10n.profileElKadar),
            ('x10', l10n.profileX10),
          ]),
        _onOff(l10n.zeroPenalty, 'zeroPenalty'),
        if (_config['zeroPenalty'] != 'off')
          _chips(l10n.zeroMode, 'zeroMode', [
            ('bid', l10n.zeroBid),
            ('fixed', l10n.zeroFixed),
            ('off', l10n.zeroOff),
          ]),
        if (_config['mode'] == 'koz_maca') ...[
          _onOff(l10n.kozSoz, 'kozSoz'),
          if (_config['kozSoz'] != 'off') _onOff(l10n.kozOver, 'kozOver'),
        ],
        if (_config['mode'] == 'esli')
          _chips(l10n.teamDefenderScoring, 'teamDefenderScoring', [
            ('team', l10n.teamTotalScoring),
            ('individual', l10n.individualScoring),
          ]),
        _chips(l10n.endMode, 'endMode', [
          ('hands', l10n.endFixedHands),
          ('target', l10n.endTarget),
        ]),
        if (_config['endMode'] == 'target')
          _stepper(
            l10n.endTarget,
            'endValue',
            1,
            1000,
            _batakTargetDefault(),
          )
        else
          _intChips(
            l10n.handsCount,
            'endValue',
            const [5, 7, 10, 11, 15, 20],
          ),
      ];

  List<Widget> _pistiOptions(AppLocalizations l10n) => [
        _modeChips(l10n),
        _chips(l10n.endMode, 'endMode', [
          ('target', l10n.endTarget),
          ('hands', l10n.endFixedHands),
        ]),
        if (_config['endMode'] == 'target')
          _intChips(l10n.endTarget, 'endValue', const [51, 101, 151])
        else
          _intChips(l10n.handsCount, 'endValue', const [1]),
      ];

  List<Widget> _tavlaOptions(AppLocalizations l10n) => [
        _chips(l10n.tavlaPreset, 'tavlaPreset', [
          ('traditional', l10n.presetTraditional),
          ('modern', l10n.presetModern),
          ('custom', l10n.optionCustom),
        ]),
        _onOff(l10n.cube, 'cube'),
        _onOff(l10n.katmerli, 'katmerli'),
        _onOff(l10n.crawford, 'crawford'),
        _chips(l10n.endMode, 'endMode', [
          ('target', l10n.endTarget),
          ('hands', l10n.endFixedHands),
          ('free', l10n.endFree),
        ]),
        if (_config['endMode'] == 'target')
          _intChips(
            l10n.endTarget,
            'endValue',
            const [1, 3, 5, 7, 9, 11, 13, 15, 21, 25],
          )
        else if (_config['endMode'] == 'hands')
          _intChips(l10n.handsCount, 'endValue', const [5, 10, 15, 20]),
      ];

  List<Widget> _customSummary(AppLocalizations l10n) {
    final min = _int('minP', 2);
    final max = _int('maxP', 4);
    final winner =
        _config['winnerHigh'] == 'false' ? l10n.winnerLow : l10n.winnerHigh;
    final ending = switch (_config['endMode']) {
      'hands' => '${l10n.endFixedHands}: ${_config['endValue'] ?? ''}',
      'free' => l10n.endFree,
      _ => '${l10n.endTarget}: ${_config['endValue'] ?? ''}',
    };
    return [
      BrandCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if ((_config['name'] ?? '').isNotEmpty)
              Text(
                _config['name']!,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            const SizedBox(height: 8),
            Text(l10n.playerRange(min, max)),
            Text('${l10n.winnerDirection}: $winner'),
            Text('${l10n.endMode}: $ending'),
            Text('${l10n.startingScore}: ${_config['start'] ?? '0'}'),
            const SizedBox(height: 8),
            Text(l10n.customSetupSummary),
          ],
        ),
      ),
    ];
  }

  List<Widget> _pointSettings(AppLocalizations l10n) => switch (widget.type) {
        GameType.king => [
            _stepper('${l10n.sectionEl} ${l10n.pointsSuffix}', 'kingElPoints',
                -500, 0, -50),
            _stepper('${l10n.sectionKupa} ${l10n.pointsSuffix}',
                'kingKupaPoints', -500, 0, -30),
            _stepper('${l10n.sectionErkek} ${l10n.pointsSuffix}',
                'kingErkekPoints', -500, 0, -60),
            _stepper('${l10n.sectionKiz} ${l10n.pointsSuffix}', 'kingKizPoints',
                -1000, 0, -100),
            _stepper('${l10n.sectionRifki} ${l10n.pointsSuffix}',
                'kingRifkiPoints', -2000, 0, -320),
            _stepper('${l10n.sectionSonIki} ${l10n.pointsSuffix}',
                'kingSonIkiPoints', -1000, 0, -180),
            _stepper('${l10n.sectionKoz} ${l10n.pointsSuffix}', 'kingKozPoints',
                0, 500, 50),
          ],
        GameType.okey101 => [
            _stepper(l10n.finisherPoints, 'finisherPoints', 1, 500, 101),
            _stepper(l10n.notOpenPoints, 'notOpenPoints', 1, 1000, 202),
            _stepper(l10n.jokerLeftPoints, 'jokerLeftPoints', 0, 500, 101),
          ],
        GameType.okeyClassic => [
            _stepper(l10n.indicatorPoints, 'indicatorPoints', 0, 20, 1),
            if (_config['dropProfile'] != 'custom')
              _stepper(l10n.dropBase, 'dropBase', 1, 5, 2),
          ],
        GameType.batak => [
            _stepper(
              l10n.othersPerTrick,
              'othersPerTrick',
              0,
              50,
              _config['profile'] == 'x10' ? 10 : 1,
            ),
            _stepper(
              l10n.zeroFixedPoints,
              'zeroFixedPoints',
              0,
              500,
              _config['profile'] == 'x10' ? 100 : 10,
            ),
          ],
        GameType.pisti => [
            _stepper(l10n.pistiPoints, 'pistiPoints', 0, 100, 10),
            _stepper(l10n.pistiValePoints, 'pistiValePoints', 0, 200, 20),
            _stepper(l10n.pistiAcePoints, 'pistiAcePoints', 0, 20, 1),
            _stepper(l10n.pistiJackPoints, 'pistiJackPoints', 0, 20, 1),
            _stepper(l10n.pistiSinek2Points, 'pistiSinek2Points', 0, 50, 2),
            _stepper(l10n.pistiKaro10Points, 'pistiKaro10Points', 0, 50, 3),
            _stepper(
              l10n.pistiMostCardsPoints,
              'pistiMostCardsPoints',
              0,
              50,
              3,
            ),
          ],
        GameType.tavla => [
            _stepper(l10n.tavlaNormalPoints, 'tavlaNormalPoints', 0, 20, 1),
            _stepper(l10n.tavlaMarsPoints, 'tavlaMarsPoints', 0, 20, 2),
            _stepper(
              l10n.tavlaKatmerliPoints,
              'tavlaKatmerliPoints',
              0,
              20,
              3,
            ),
          ],
        _ => const [],
      };

  Widget _modeChips(AppLocalizations l10n) => _chips(l10n.gameMode, 'mode', [
        ('single', l10n.modeSingle),
        ('teams', l10n.modeTeams),
      ]);

  Widget _onOff(String label, String key) {
    final l10n = AppLocalizations.of(context)!;
    return _chips(label, key, [
      ('on', l10n.optionOn),
      ('off', l10n.optionOff),
    ]);
  }

  Widget _chips(
    String label,
    String key,
    List<(String, String)> options,
  ) {
    final current = _config[key] ?? options.first.$1;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (value, text) in options)
                ChoiceChip(
                  key: ValueKey('setup-option-$key-$value'),
                  label: Text(text),
                  selected: current == value,
                  onSelected: (_) => _set(key, value),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _intChips(String label, String key, List<int> values) => _chips(
        label,
        key,
        [for (final value in values) ('$value', '$value')],
      );

  Widget _stepper(
    String label,
    String key,
    int min,
    int max,
    int fallback,
  ) {
    final value = _int(key, fallback).clamp(min, max);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          IntStepper(
            key: ValueKey('setup-stepper-$key'),
            value: value,
            min: min,
            max: max,
            onChanged: (next) => _setInt(key, next),
          ),
        ],
      ),
    );
  }
}
