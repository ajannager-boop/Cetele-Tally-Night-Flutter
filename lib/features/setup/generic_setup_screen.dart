import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/providers.dart';
import '../../core/model/game_definitions.dart';
import '../../core/model/game_type.dart';
import '../../core/model/player.dart';
import '../../core/settings/player_repository.dart';
import '../../core/theme/brand_background.dart';
import '../../core/widgets/common_widgets.dart';
import '../../core/widgets/game_name.dart';
import '../../l10n/generated/app_localizations.dart';
import '../account/account_service.dart';
import '../account/profile_service.dart';
import '../game/generic_game_screen.dart';
import '../sharing/sharing_widgets.dart';
import '../players/linked_player_search.dart';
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
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final uid = ref.read(accountUserProvider).value?.uid;
      if (uid == null) return;
      refreshIdentityPlayers(
        repo: ref.read(playerRepositoryProvider),
        profiles: ref.read(profileServiceProvider),
        uid: uid,
      );
    });
  }

  var _step = 0;
  var _starting = false;

  /// Paylaşım/etiket varsayılan açık (§5.1); bağlı oyuncu varsa
  /// kurulumda görünür anahtarla kapatılır.
  var _sharing = true;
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
    // Android: Tavla "Özel" hazır ayarı tıklanamaz (yalnız gösterge).
    if (key == 'tavlaPreset' && value == 'custom') return;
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
          if (_config['endMode'] == 'target') {
            final values = _batakTargetValues();
            if (!values.contains(_int('endValue', 0))) {
              _config = {..._config, 'endValue': '${_batakTargetDefault()}'};
            }
          }
        }
        if (changedKey == 'profile') {
          // Sabit yandan batma eski profil varsayılanındaysa ölçeklenir.
          final scale = _config['profile'] == 'x10' ? 10 : 1;
          final current = int.tryParse(_config['zeroFixedPoints'] ?? '');
          if (current == null || current == 10 * (scale == 10 ? 1 : 10)) {
            _config = {..._config, 'zeroFixedPoints': '${10 * scale}'};
          }
        }
        if (changedKey == 'zeroMode') {
          _config = {
            ..._config,
            'zeroPenalty': _config['zeroMode'] == 'off' ? 'off' : 'on',
          };
        }
        if (changedKey == 'endMode') {
          _applyEndModeTransition(
            targetValues: _batakTargetValues(),
            defaultTarget: _batakTargetDefault(),
            handsValues: const [5, 7, 10, 11, 15, 20],
            defaultHands: 11,
          );
        }
      case GameType.pisti:
        if (changedKey == 'endMode') {
          _applyEndModeTransition(
            targetValues: const [51, 101, 151],
            defaultTarget: 151,
            handsValues: const [5, 10, 15, 20],
            defaultHands: 1,
          );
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
        if (changedKey == 'endMode' && _config['endMode'] != 'free') {
          _applyEndModeTransition(
            targetValues: const [1, 3, 5, 7, 9, 11, 13, 15, 21, 25],
            defaultTarget: 5,
            handsValues: const [5, 10, 15, 20],
            defaultHands: 15,
          );
        }
      case GameType.okeyClassic:
        if (changedKey == 'endMode') {
          // Android: yarışa dönünce endValue=startPoints=20, sabit elde 13.
          _config = _config['endMode'] == 'fixed'
              ? {..._config, 'endValue': '13'}
              : {..._config, 'endValue': '20', 'startPoints': '20'};
        }
        if (changedKey == 'startPoints' && _config['endMode'] == 'race') {
          _config = {..._config, 'endValue': _config['startPoints'] ?? '20'};
        }
        if (changedKey == 'dropBase') {
          _config = {..._config, 'dropProfile': 'custom'};
        }
      default:
        break;
    }
  }

  /// Android EndOptions geçişi: geçerli değer korunur, değilse varsayılan.
  void _applyEndModeTransition({
    required List<int> targetValues,
    required int defaultTarget,
    required List<int> handsValues,
    required int defaultHands,
  }) {
    final mode = _config['endMode'];
    if (mode == 'free') return;
    final current = int.tryParse(_config['endValue'] ?? '');
    final valid = mode == 'target' ? targetValues : [...handsValues, 1];
    if (current == null || !valid.contains(current)) {
      _config = {
        ..._config,
        'endValue': '${mode == 'target' ? defaultTarget : defaultHands}',
      };
    }
  }

  List<int> _batakTargetValues() {
    if (_config['mode'] == 'koz_maca') return const [101, 201, 301];
    if (_config['profile'] == 'x10') {
      return const [201, 301, 501, 701, 1001];
    }
    return const [31, 41, 51, 61, 81, 101];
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
        // Normalizasyon adım geçişinde yapılır; toggle seçili modu bozmaz.
      });

  Future<void> _addPlayerInline(AppLocalizations l10n) async {
    final first = TextEditingController();
    final last = TextEditingController();
    String? error;
    var saving = false;
    final createdId = await showDialog<int>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(l10n.playersAdd),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  key: const ValueKey('setup-add-first-name'),
                  controller: first,
                  onChanged: (_) => setDialogState(() => error = null),
                  decoration: InputDecoration(
                      labelText: l10n.fieldFirstName, errorText: error),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const ValueKey('setup-add-last-name'),
                  controller: last,
                  decoration: InputDecoration(labelText: l10n.fieldLastName),
                ),
                const SizedBox(height: 16),
                const Divider(),
                LinkedPlayerSearch(
                  onLinked: (id) {
                    if (dialogContext.mounted) Navigator.pop(dialogContext, id);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(dialogContext),
              child: Text(l10n.commonCancel),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      if (first.text.trim().isEmpty) {
                        setDialogState(() => error = l10n.requiredName);
                        return;
                      }
                      setDialogState(() {
                        saving = true;
                        error = null;
                      });
                      try {
                        final repo = ref.read(playerRepositoryProvider);
                        if (await repo.isDuplicate(first.text, last.text)) {
                          if (dialogContext.mounted) {
                            setDialogState(() {
                              saving = false;
                              error = l10n.duplicatePlayer;
                            });
                          }
                          return;
                        }
                        final id = await repo.addPlayer(first.text, last.text);
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext, id);
                        }
                      } catch (_) {
                        if (dialogContext.mounted) {
                          setDialogState(() {
                            saving = false;
                            error = l10n.loadingError;
                          });
                        }
                      }
                    },
              child: Text(l10n.commonAdd),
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
            sharingEnabled: _sharing &&
                players.any((p) =>
                    p.isLinked &&
                    p.linkedUid != ref.read(accountUserProvider).value?.uid),
            sharedOwnerUid: ref.read(accountUserProvider).value?.uid,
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
        extendBodyBehindAppBar: true,
        appBar: BrandAppBar(
          title: (_config['name']?.isNotEmpty ?? false)
              ? _config['name']!
              : gameNameOf(l10n, widget.type),
          backTooltip: l10n.commonBack,
          onBack: () {
            if (_step == 1) {
              setState(() => _step = 0);
            } else {
              Navigator.of(context).maybePop();
            }
          },
        ),
        body: BrandBackground(
          child: SafeArea(
            minimum: const EdgeInsets.only(top: 64),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 840),
                child: Column(
                  children: [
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
                    // Kısa yükseklik + büyük yazıda alt bar taşmasın:
                    // en fazla ekranın yarısı, gerekirse kayar.
                    ConstrainedBox(
                      constraints: BoxConstraints(
                          maxHeight: MediaQuery.sizeOf(context).height * .5),
                      child: SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                _bottomInfo(l10n, selectedCount,
                                    startValid: startValid),
                                key: _step == 1 && !startValid
                                    ? const ValueKey('setup-incompatible-mode')
                                    : null,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(
                                        color: (_step == 0
                                                ? stepOneValid
                                                : startValid)
                                            ? Theme.of(context)
                                                .colorScheme
                                                .onSurfaceVariant
                                            : Theme.of(context)
                                                .colorScheme
                                                .error),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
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
                                      : (_starting || !startValid
                                          ? null
                                          : _start),
                                  child: _starting
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2),
                                        )
                                      : Text(
                                          _step == 0
                                              ? l10n.kutContinue
                                              : l10n.genericStartGame,
                                        ),
                                ),
                              ),
                            ],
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

  String _bottomInfo(AppLocalizations l10n, int count,
      {bool startValid = true}) {
    if (_step == 1 && !startValid) return l10n.setupIncompatibleMode;
    // Geçerliyken "en az 2 oyuncu seçin (4 seçildi)" uyarısı kalmaz.
    if (_step == 1) return l10n.playersSelectedCount(count);
    final counts = GameDefinitions.setupValidPlayerCounts(widget.type, _config);
    if (counts.contains(count)) return l10n.playersSelectedCount(count);
    if (counts.length == 1) {
      return l10n.genericExactPlayersNeeded(counts.first, count);
    }
    final contiguous = counts.last - counts.first == counts.length - 1;
    return contiguous
        ? l10n.genericPlayersNeeded(counts.first, counts.last, count)
        : l10n.genericPlayersNeededOptions(counts.join(' / '), count);
  }

  Widget _playerStep(
    AppLocalizations l10n,
    AsyncValue<List<PlayerRecord>> players,
    int count,
    bool validCount,
  ) =>
      // Başlık+ipucu listeyle kayar: yatay + büyük yazıda taşma yok.
      players.when(
        data: (items) => ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 16, 0, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.kutSelectPlayersTitle,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.setupSeatOrderHint,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            for (final player in items) ...[
              _playerSelectRow(player),
              const SizedBox(height: 12),
            ],
            OutlinedButton.icon(
              key: const ValueKey('setup-add-player'),
              onPressed: () => _addPlayerInline(l10n),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.playersAdd),
            ),
            const SizedBox(height: 16),
          ],
        ),
        error: (error, stack) => Center(child: Text(l10n.loadingError)),
        loading: () => const BrandLoading(),
      );

  /// Android PlayerSelectRow: düz satır, seçimde primaryContainer zemin,
  /// sıra rozeti + checkbox.
  Widget _playerSelectRow(PlayerRecord player) {
    final order = _selected.indexOf(player.id);
    final checked = order >= 0;
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      selected: checked,
      label: checked
          ? '${player.fullName}, ${AppLocalizations.of(context)!.selectionOrder(order + 1)}'
          : player.fullName,
      onTap: () => _toggle(player, !checked),
      child: ExcludeSemantics(
        child: Material(
          color: checked
              ? theme.colorScheme.primaryContainer
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: ValueKey('setup-player-${player.id}'),
            onTap: () => _toggle(player, !checked),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                PlayerAvatar(
                    label: player.initials, colorIndex: player.colorIndex),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          resolveDisplayName(
                            snapshotName: player.fullName,
                            snapshotUsername: player.linkedUsername,
                            liveUsername: liveUsernameOf(ref, player.linkedUid),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyLarge
                              ?.copyWith(fontWeight: FontWeight.w500)),
                      LinkedPlayerBadge(player: player),
                    ],
                  ),
                ),
                if (checked)
                  Semantics(
                    container: true,
                    label:
                        AppLocalizations.of(context)!.selectionOrder(order + 1),
                    child: Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: theme.colorScheme.primary,
                      ),
                      child: Text('${order + 1}',
                          style: theme.textTheme.labelLarge?.copyWith(
                              color: theme.colorScheme.onPrimary,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                Checkbox(
                  value: checked,
                  onChanged: (value) => _toggle(player, value ?? false),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _optionsStep(AppLocalizations l10n, bool startValid) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      children: [
        Text(
          l10n.genericSetupTitle,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        const SizedBox(height: 16),
        ..._gameOptions(l10n),
        if (!_isCustomDefinition &&
            widget.type != GameType.batak &&
            _pointSettings(l10n).isNotEmpty) ...[
          const SizedBox(height: 16),
          _PointsSettingsSection(
            title: l10n.pointsSettingsTitle,
            children: _pointSettings(l10n),
          ),
        ],
        const SizedBox(height: 16),
        SharingSetupCard(
          selectedPlayers: [
            for (final id in _selected)
              if (ref
                      .watch(playersProvider)
                      .value
                      ?.where((p) => p.id == id)
                      .firstOrNull
                  case final player?)
                player,
          ],
          sharing: _sharing,
          onChanged: (value) => setState(() => _sharing = value),
        ),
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
        _chips(l10n.kingModeTitle, 'kingMode', [
          ('choice', l10n.kingModeChoice),
          ('fixed', l10n.kingModeFixed),
        ]),
        if ((_config['kingMode'] ?? 'choice') == 'choice')
          _chips(l10n.kingFirstFourTitle, 'kingFirstFourPenalty', [
            ('on', l10n.kutOn),
            ('off', l10n.kutOff),
          ]),
        _chips(l10n.kingBatanTitle, 'kingBatanRule', [
          ('minus10', l10n.kingBatanMinus10),
          ('belowZero', l10n.kingBatanBelowZero),
        ]),
        _intChips(l10n.kingThresholdTitle, 'threshold', const [10, 11, 12, 13]),
        _chips(l10n.kingMadeRuleTitle, 'kingMadeRule', [
          ('celebrate', l10n.kingMadeCelebrate),
          ('counted', l10n.kingMadeCounted),
          ('ignored', l10n.kingMadeIgnored),
        ]),
      ];

  List<Widget> _okey101Options(AppLocalizations l10n) => [
        _modeChips(l10n),
        _intChips(l10n.okey101HandsTitle, 'hands', const [3, 5, 7, 9, 11]),
        if (_config['mode'] == 'teams') ...[
          _chips(l10n.okey101KafaTitle, 'kafa', [
            ('off', l10n.kutOff),
            ('on', l10n.kutOn),
          ]),
          _chips(l10n.okey101EldenPartnerTitle, 'eldenPartner', [
            ('penalty', l10n.okey101EldenPartnerPenalty),
            ('zero', l10n.okey101EldenPartnerZero),
          ]),
        ],
        _chips(l10n.okey101PairsNotopenRuleTitle, 'pairsNotOpenRule', [
          ('flat', l10n.okey101PairsNotopenFlat),
          ('multiplied', l10n.okey101PairsNotopenMultiplied),
        ]),
        _chips(l10n.okey101DeckOutTitle, 'deckOutRule', [
          ('full', l10n.okey101DeckOutFull),
          ('half', l10n.okey101DeckOutHalf),
          ('cancel', l10n.okey101DeckOutCancel),
        ]),
        _intChips(l10n.okey101PenaltyPointsTitle, 'penaltyPoints',
            const [50, 101, 202]),
        if (_config['mode'] != 'teams')
          // 2 oyuncuda last2 kilitli (herkes kaybederdi).
          _chips(
              l10n.okey101LossTitle,
              'lossRule',
              [
                ('last1', l10n.okey101LossLast1),
                ('last2', l10n.okey101LossLast2),
              ],
              disabledValues: _selected.length <= 2 ? {'last2'} : const {}),
      ];

  List<Widget> _classicOptions(AppLocalizations l10n) => [
        _modeChips(l10n),
        _chips(l10n.genericEndTitle, 'endMode', [
          ('fixed', l10n.okeyEndFixed),
          ('race', l10n.okeyEndRace),
        ]),
        if (_config['endMode'] == 'fixed')
          _intChips(
            l10n.okeyFixedHandsTitle,
            'endValue',
            const [7, 9, 11, 13, 15, 17, 19, 21],
          )
        else
          _intChips(
              l10n.okeyStartPointsTitle, 'startPoints', const [12, 20, 30]),
        _chips(l10n.okeyDropProfileTitle, 'dropProfile', [
          ('1/2', l10n.okeyDrop12),
          ('2/4', l10n.okeyDrop24),
          ('custom', l10n.okeyDropCustom),
        ]),
        if (_config['dropProfile'] == 'custom')
          _chips(l10n.okeyDropBaseTitle, 'dropBase', [
            for (var v = 1; v <= 5; v++) ('$v', '×$v'),
          ]),
        _chips(l10n.okeyIndicatorTitle, 'indicator', [
          ('on', l10n.kutOn),
          ('off', l10n.kutOff),
        ]),
        // teamScoring Android'de seçenek değildir (varsayılan team).
      ];

  List<Widget> _batakOptions(AppLocalizations l10n) {
    final scale = _config['profile'] == 'x10' ? 10 : 1;
    final zeroMode = _config['zeroMode'] ??
        ((_config['zeroPenalty'] ?? 'on') == 'on' ? 'bid' : 'off');
    return [
      _chips(l10n.genericModeTitle, 'mode', [
        ('ihale', l10n.batakModeAuction),
        ('esli', l10n.batakModeTeams),
        ('koz_maca', l10n.batakModeKozMaca),
        ('gommeli', l10n.batakModeGommeli),
      ], disabledValues: {
        if (_selected.length != 4) 'esli',
        if (_selected.length != 3) 'gommeli',
      }),
      if (_config['mode'] != 'gommeli')
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(l10n.batakThreePlayerHint,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ),
      if (_config['mode'] != 'koz_maca') ...[
        _chips(l10n.batakProfileTitle, 'profile', [
          ('el_kadar', l10n.batakProfileEl),
          ('x10', l10n.batakProfileX10),
        ]),
        if (_config['profile'] == 'x10')
          _intChips(
              l10n.batakOthersPerTrickTitle, 'othersPerTrick', const [10, 1]),
        _chips(
            l10n.batakZeroPenaltyTitle,
            'zeroMode',
            [
              (
                'fixed',
                l10n.batakZeroFixed(
                    int.tryParse(_config['zeroFixedPoints'] ?? '') ??
                        10 * scale)
              ),
              ('bid', l10n.batakZeroBidFormat(8 * scale)),
              ('off', l10n.kutOff),
            ],
            currentOverride: zeroMode),
      ] else ...[
        _chips(l10n.batakKozSozTitle, 'kozSoz', [
          ('on', l10n.batakKozSozOn),
          ('off', l10n.batakKozSozOff),
        ]),
        if ((_config['kozSoz'] ?? 'on') == 'on')
          _chips(l10n.batakOverPenaltyTitle, 'kozOver', [
            ('off', l10n.kutOff),
            ('on', l10n.kutOn),
          ]),
      ],
      if (_pointSettings(l10n).isNotEmpty) ...[
        _PointsSettingsSection(
          title: l10n.pointsSettingsTitle,
          children: _pointSettings(l10n),
        ),
        const SizedBox(height: 16),
      ],
      ..._endOptions(l10n,
          targetValues: _batakTargetValues(),
          handsValues: const [5, 7, 10, 11, 15, 20]),
    ];
  }

  List<Widget> _pistiOptions(AppLocalizations l10n) => [
        _modeChips(l10n),
        ..._endOptions(l10n,
            targetValues: const [51, 101, 151],
            handsValues: const [5, 10, 15, 20],
            pistiSingleHand: true),
      ];

  List<Widget> _tavlaOptions(AppLocalizations l10n) => [
        _chips(l10n.tavlaPresetTitle, 'tavlaPreset', [
          ('traditional', l10n.tavlaPresetTraditional),
          ('modern', l10n.tavlaPresetModern),
          ('custom', l10n.tavlaPresetCustom),
        ]),
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Text(l10n.tavlaPresetHint,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ),
        ..._endOptions(l10n,
            targetValues: const [1, 3, 5, 7, 9, 11, 13, 15, 21, 25],
            handsValues: const [5, 10, 15, 20],
            allowFree: true),
        _chips(l10n.tavlaCubeTitle, 'cube', [
          ('on', l10n.kutOn),
          ('off', l10n.kutOff),
        ]),
        _chips(l10n.tavlaKatmerliTitle, 'katmerli', [
          ('on', l10n.kutOn),
          ('off', l10n.kutOff),
        ]),
        _chips(l10n.tavlaCrawfordTitle, 'crawford', [
          ('on', l10n.kutOn),
          ('off', l10n.kutOff),
        ]),
      ];

  /// Android EndOptions: hedef / sabit el (+ serbest), değer çipleri.
  List<Widget> _endOptions(
    AppLocalizations l10n, {
    required List<int> targetValues,
    required List<int> handsValues,
    bool allowFree = false,
    bool pistiSingleHand = false,
  }) {
    final mode = _config['endMode'] ?? 'target';
    return [
      _chips(l10n.genericEndTitle, 'endMode', [
        ('target', l10n.genericEndTarget),
        ('hands', l10n.genericEndHands),
        if (allowFree) ('free', l10n.customGameEndNone),
      ]),
      if (mode == 'target')
        _intChips(l10n.pistiTargetTitle, 'endValue', targetValues)
      else if (mode == 'hands' && pistiSingleHand)
        _chips(l10n.genericEndHands, 'endValue', [
          ('1', l10n.pistiSingleHand),
        ])
      else if (mode == 'hands')
        _intChips(l10n.genericEndHands, 'endValue', handsValues),
    ];
  }

  /// Özel oyun kurulumu: tanım özeti kartı (oyuncu aralığı, kazanan
  /// kuralı, bitiş) — ekran tek satırla boş kalmaz.
  List<Widget> _customSummary(AppLocalizations l10n) => [
        BrandCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _config['name'] ?? l10n.gameNameCustom,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(l10n.customGamePlayersRangeFormat(
                  _int('minP', 2), _int('maxP', 8))),
              const SizedBox(height: 4),
              Text(_config['winnerHigh'] == 'false'
                  ? l10n.customGameWinnerLow
                  : l10n.customGameWinnerHigh),
              const SizedBox(height: 4),
              Text(switch (_config['endMode']) {
                'hands' =>
                  '${l10n.genericEndHands}: ${_config['endValue'] ?? ''}',
                'free' => l10n.customGameEndNone,
                _ => '${l10n.genericEndTarget}: ${_config['endValue'] ?? ''}',
              }),
            ],
          ),
        ),
      ];

  List<Widget> _pointSettings(AppLocalizations l10n) => switch (widget.type) {
        GameType.king => [
            _stepper(l10n.kingElPointsTitle, 'kingElPoints', -500, 0, -50),
            _stepper(l10n.kingKupaPointsTitle, 'kingKupaPoints', -500, 0, -30),
            _stepper(
                l10n.kingErkekPointsTitle, 'kingErkekPoints', -500, 0, -60),
            _stepper(l10n.kingKizPointsTitle, 'kingKizPoints', -1000, 0, -100),
            _stepper(
                l10n.kingRifkiPointsTitle, 'kingRifkiPoints', -2000, 0, -320),
            _stepper(
                l10n.kingSonikiPointsTitle, 'kingSonIkiPoints', -1000, 0, -180),
            _stepper(l10n.kingKozPointsTitle, 'kingKozPoints', 0, 500, 50),
          ],
        GameType.okey101 => [
            _stepper(
                l10n.okey101FinisherPointsTitle, 'finisherPoints', 1, 500, 101),
            _stepper(
                l10n.okey101NotopenPointsTitle, 'notOpenPoints', 1, 1000, 202),
            _stepper(
                l10n.okey101JokerPointsTitle, 'jokerLeftPoints', 0, 500, 101),
          ],
        GameType.okeyClassic => [
            _stepper(l10n.okeyStartPointsTitle, 'startPoints', 1, 200, 20),
            _stepper(
              l10n.okeyDropPointsTitle,
              'dropBase',
              1,
              20,
              switch (_config['dropProfile'] ?? '2/4') {
                '1/2' => 1,
                'custom' => _int('dropBase', 2),
                _ => 2,
              },
            ),
            _stepper(
                l10n.okeyIndicatorPointsTitle, 'indicatorPoints', 0, 20, 1),
          ],
        GameType.batak => _config['mode'] == 'koz_maca'
            ? const []
            : [
                _stepper(
                  l10n.batakOthersPerTrickTitle,
                  'othersPerTrick',
                  0,
                  50,
                  _config['profile'] == 'x10' ? 10 : 1,
                ),
                if ((_config['zeroMode'] ?? 'bid') == 'fixed')
                  _stepper(
                    l10n.batakZeroFixedPointsTitle,
                    'zeroFixedPoints',
                    0,
                    500,
                    _config['profile'] == 'x10' ? 100 : 10,
                  ),
              ],
        GameType.pisti => [
            _stepper(l10n.pistiPointsTitle, 'pistiPoints', 0, 100, 10),
            _stepper(l10n.pistiValePointsTitle, 'pistiValePoints', 0, 200, 20),
            _stepper(l10n.pistiAcePointsTitle, 'pistiAcePoints', 0, 20, 1),
            _stepper(l10n.pistiJackPointsTitle, 'pistiJackPoints', 0, 20, 1),
            _stepper(
                l10n.pistiSinek2PointsTitle, 'pistiSinek2Points', 0, 50, 2),
            _stepper(
                l10n.pistiKaro10PointsTitle, 'pistiKaro10Points', 0, 50, 3),
            _stepper(
              l10n.pistiMostCardsPoints,
              'pistiMostCardsPoints',
              0,
              50,
              3,
            ),
          ],
        GameType.tavla => [
            _stepper(
                l10n.tavlaNormalPointsTitle, 'tavlaNormalPoints', 0, 20, 1),
            _stepper(l10n.tavlaMarsPointsTitle, 'tavlaMarsPoints', 0, 20, 2),
            if ((_config['katmerli'] ?? 'off') == 'on')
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

  Widget _modeChips(AppLocalizations l10n) =>
      _chips(l10n.genericModeTitle, 'mode', [
        ('single', l10n.genericModeSingle),
        ('teams', l10n.genericModeTeams),
      ]);

  Widget _chips(
    String label,
    String key,
    List<(String, String)> options, {
    String? currentOverride,
    Set<String> disabledValues = const {},
  }) {
    final current = currentOverride ?? _config[key] ?? options.first.$1;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (value, text) in options)
                BrandChip(
                  key: ValueKey('setup-option-$key-$value'),
                  label: text,
                  selected: current == value && !disabledValues.contains(value),
                  onSelected: disabledValues.contains(value)
                      ? null
                      : () => _set(key, value),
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

/// Android PointsSettingsSection: başlık + ▸/▾, min 48 yükseklik.
class _PointsSettingsSection extends StatefulWidget {
  const _PointsSettingsSection({required this.title, required this.children});
  final String title;
  final List<Widget> children;
  @override
  State<_PointsSettingsSection> createState() => _PointsSettingsSectionState();
}

class _PointsSettingsSectionState extends State<_PointsSettingsSection> {
  var _expanded = false;
  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            key: const ValueKey('score-settings'),
            onTap: () => setState(() => _expanded = !_expanded),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(widget.title,
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  Text(_expanded ? '▾' : '▸',
                      style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
            ),
          ),
          if (_expanded) ...widget.children,
        ],
      );
}
