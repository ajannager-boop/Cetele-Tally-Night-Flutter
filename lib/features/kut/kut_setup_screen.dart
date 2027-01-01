import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/db/providers.dart';
import '../../core/model/game_type.dart';
import '../../core/model/player.dart';
import '../../core/settings/player_repository.dart';
import '../../core/theme/brand_background.dart';
import '../../core/widgets/common_widgets.dart';
import '../../l10n/generated/app_localizations.dart';
import '../account/account_service.dart';
import '../account/profile_service.dart';
import '../game/generic_game_screen.dart';
import '../sharing/sharing_widgets.dart';
import '../players/linked_player_search.dart';
import '../players/players_screen.dart';
import 'kut_task_names.dart';
import 'kut_engine.dart';

final kutCustomSeriesProvider = StreamProvider<List<CustomSery>>(
    (ref) => ref.watch(customDefinitionRepositoryProvider).watchSeries());

/// Küt kurulum ekranı (§4.1 + §5):
/// oyuncu seçimi → seçenekler (seri/mod/ceza/bonus) →
/// koltuk sırası + ilk konuşan + hazır özeti.
class KutSetupScreen extends ConsumerStatefulWidget {
  const KutSetupScreen({
    super.key,
    this.initialSeatOrder = const [],
    this.initialConfig = const {},
    this.initialStep = 0,
  });

  /// Rövanş Android'de doğrudan kurulum seçeneklerinden açılır;
  /// geri ana ekrana döner (oyuncu seçimine değil).
  final int initialStep;

  /// Rövanş: biten oyunun koltukları ve ayarlarıyla ön-dolu açılır;
  /// ilk konuşan koltuk sırasının başına döner.
  final List<int> initialSeatOrder;
  final Map<String, String> initialConfig;

  @override
  ConsumerState<KutSetupScreen> createState() => _KutSetupScreenState();
}

class _KutSetupScreenState extends ConsumerState<KutSetupScreen> {
  late var _step = widget.initialStep;
  var _starting = false;

  /// Paylaşım/etiket varsayılan açık (§5.1).
  var _sharing = true;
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
  String? _preservedTasks;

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
    _seatOrder.addAll(widget.initialSeatOrder);
    // Rövanşta ilk konuşan koltuk başına döner; yeni oyunda sessiz
    // varsayılan yok, konuşmacı adımında açıkça seçilir.
    _firstSpeakerId = widget.initialStep > 0 ? _seatOrder.firstOrNull : null;
    final init = widget.initialConfig;
    for (final key in const [
      'mode',
      'islerPenalty',
      'speakerBonus',
      'speakerBonusPoints',
    ]) {
      if (init[key] != null) _config[key] = init[key]!;
    }
    final customId = int.tryParse(init['customSeries'] ?? '');
    if (customId != null) {
      _selectedSeries = 'custom:$customId';
      _selectedCustomSeriesId = customId;
    } else if (init['tasks'] != null) {
      // Eski/özel görev listesi: rövanşta kaybolmasın.
      _selectedSeries = 'custom:preserved';
      _preservedTasks = init['tasks'];
      if (init['customName'] != null) {
        _config['customName'] = init['customName']!;
      }
    } else if (init['series'] != null) {
      _selectedSeries = init['series']!;
    }
  }

  void _toggle(PlayerRecord player, bool selected) => setState(() {
        if (selected) {
          if (!_seatOrder.contains(player.id)) _seatOrder.add(player.id);
        } else {
          _seatOrder.remove(player.id);
        }
        // Seçili konuşan çıkarılırsa seçim boşalır (sessizce başkasına
        // geçmez); adımda yeniden seçilir.
        if (!_seatOrder.contains(_firstSpeakerId)) {
          _firstSpeakerId = null;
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
        final players =
            _seatOrder.map((id) => byId[id]).whereType<PlayerRecord>().toList();
        if (players.length < 2 || _firstSpeakerId == null) return;

        final config = Map<String, String>.from(_config);
        config['firstSpeaker'] = _firstSpeakerId.toString();
        if (_selectedSeries == 'custom:preserved' && _preservedTasks != null) {
          config['tasks'] = _preservedTasks!;
          config.remove('series');
        } else if (_selectedSeries.startsWith('custom:')) {
          final series = await ref
              .read(customDefinitionRepositoryProvider)
              .getSeries(_selectedCustomSeriesId ??
                  int.tryParse(_selectedSeries.split(':').last) ??
                  -1);
          if (series != null) {
            config['customSeries'] = series.id.toString();
            config['customName'] = series.name.replaceAll(RegExp(r'[;=]'), ' ');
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
              sharingEnabled: _sharing &&
                  players.any((p) =>
                      p.isLinked &&
                      p.linkedUid != ref.read(accountUserProvider).value?.uid),
              sharedOwnerUid: ref.read(accountUserProvider).value?.uid,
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

    return PopScope(
      canPop: _step <= widget.initialStep,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _step > widget.initialStep) {
          setState(() => _step -= 1);
        }
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: BrandAppBar(
          title: switch (_step) {
            0 => l10n.kutSelectPlayersTitle,
            1 => l10n.kutSetupTitle,
            2 => l10n.kutSeatOrderTitle,
            3 => l10n.kutFirstSpeakerTitle,
            _ => l10n.kutReadyTitle,
          },
          backTooltip: l10n.commonBack,
          onBack: () {
            if (_step > widget.initialStep) {
              setState(() => _step -= 1);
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
                      child: switch (_step) {
                        0 => _playersStep(l10n, playersAsync),
                        1 => _optionsStep(l10n),
                        2 => _seatStep(l10n),
                        3 => _speakerStep(l10n),
                        _ => _readyStep(l10n),
                      },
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
                              // Bilgi/hata satırı altta sabit (Android bottomBar,
                              // diğer oyunlarla aynı): seçim listesi zıplamaz.
                              if (_step == 0) ...[
                                if (_seatOrder.length >= 2 &&
                                    !KutEngine.isUsualPlayerCount(
                                        _seatOrder.length))
                                  Text(
                                    l10n.kutPlayerCountWarning(
                                        _seatOrder.length),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                            color: const Color(0xFFE8A33D)),
                                  ),
                                Text(
                                  _seatOrder.length >= 2
                                      ? l10n.playersSelectedCount(
                                          _seatOrder.length)
                                      : l10n.kutMinPlayers(_seatOrder.length),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: _seatOrder.length >= 2
                                            ? Theme.of(context)
                                                .colorScheme
                                                .onSurfaceVariant
                                            : Theme.of(context)
                                                .colorScheme
                                                .error,
                                      ),
                                ),
                                const SizedBox(height: 8),
                              ],
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton(
                                  onPressed: _primaryButton(l10n),
                                  child: Text(switch (_step) {
                                    4 => l10n.kutStartGame,
                                    _ => l10n.kutContinue,
                                  }),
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

  VoidCallback? _primaryButton(AppLocalizations l10n) {
    if (_starting) return null;
    return switch (_step) {
      0 => _seatOrder.length >= 2 ? () => setState(() => _step = 1) : null,
      1 => () => setState(() => _step = 2),
      2 => _seatOrder.length >= 2 ? () => setState(() => _step = 3) : null,
      3 => _firstSpeakerId != null ? () => setState(() => _step = 4) : null,
      _ => (_firstSpeakerId != null && _seatOrder.length >= 2) ? _start : null,
    };
  }

  Widget _playersStep(
          AppLocalizations l10n, AsyncValue<List<PlayerRecord>> players) =>
      players.when(
        data: (items) {
          final active = items.where((p) => !p.archived).toList();
          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 16, 0, 12),
                child: Text(l10n.setupSeatOrderHint,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant)),
              ),
              for (final player in active) ...[
                _selectRow(player),
                const SizedBox(height: 12),
              ],
              OutlinedButton.icon(
                key: const ValueKey('kut-setup-add-player'),
                onPressed: () => _addPlayerInline(l10n),
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.playersAdd),
              ),
              const SizedBox(height: 16),
            ],
          );
        },
        error: (error, stack) => Center(child: Text(l10n.loadingError)),
        loading: () => const BrandLoading(),
      );

  /// Android KutAddPlayerDialog paritesi: kurulumdan ayrılmadan ekle,
  /// eklenen oyuncu otomatik seçilir. Bağlı oyuncu araması da burada.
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
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(
                key: const ValueKey('kut-add-first-name'),
                controller: first,
                onChanged: (_) => setDialogState(() => error = null),
                decoration: InputDecoration(
                    labelText: l10n.fieldFirstName, errorText: error),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const ValueKey('kut-add-last-name'),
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
            ]),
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        first.dispose();
        last.dispose();
      });
    });
    if (createdId == null || !mounted) return;
    setState(() {
      if (!_seatOrder.contains(createdId)) _seatOrder.add(createdId);
    });
  }

  Widget _selectRow(PlayerRecord player) {
    final checked = _seatOrder.contains(player.id);
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      selected: checked,
      label: player.fullName,
      onTap: () => _toggle(player, !checked),
      child: ExcludeSemantics(
        child: Material(
          color: checked
              ? theme.colorScheme.primaryContainer
              : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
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
                )),
                Checkbox(
                    value: checked,
                    onChanged: (value) => _toggle(player, value ?? false)),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  void _showSeriesDetails(
      AppLocalizations l10n, String label, List<String> taskKeys) {
    final total = taskKeys.length + 1;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title:
            Text(l10n.kutSeriesDetailsTitle(label, l10n.kutGamesCount(total))),
        content: SizedBox(
          width: 460,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (var i = 0; i < taskKeys.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text('${i + 1}. ${kutTaskName(l10n, taskKeys[i])}',
                          style: Theme.of(context).textTheme.bodyLarge),
                    ),
                  Text(
                      '${taskKeys.length + 1}. ${kutTaskName(l10n, KutEngine.finalKey)}',
                      style: Theme.of(context).textTheme.bodyLarge),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(l10n.kutSeriesDetailsNote,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ]),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.commonOk)),
        ],
      ),
    );
  }

  Widget _radioCard({
    required bool selected,
    required VoidCallback onTap,
    required Widget child,
    bool trailingRadio = false,
  }) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: BrandCard(
        selected: selected,
        padding: const EdgeInsets.all(12),
        backgroundColor: selected
            ? theme.colorScheme.primaryContainer
            : theme.colorScheme.surface,
        onTap: onTap,
        child: Row(children: [
          if (!trailingRadio) ...[
            Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: theme.colorScheme.primary),
            const SizedBox(width: 8),
          ],
          Expanded(child: child),
          if (trailingRadio)
            Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: theme.colorScheme.primary),
        ]),
      ),
    );
  }

  Widget _optionsStep(AppLocalizations l10n) {
    final customSeriesAsync = ref.watch(kutCustomSeriesProvider);
    final customs = customSeriesAsync.value ?? const <CustomSery>[];
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(l10n.kutSetupSeries,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        for (var id = 1; id <= 6; id++)
          _radioCard(
            selected: _selectedSeries == '$id',
            onTap: () => setState(() {
              _selectedSeries = '$id';
              _selectedCustomSeriesId = null;
            }),
            child: Row(children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.kutSeriesFormat(id),
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600)),
                      Text(
                          l10n.kutGamesCount(
                              KutEngine.totalRounds(KutEngine.seriesById(id))),
                          style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant)),
                    ]),
              ),
              IconButton(
                tooltip: l10n.kutDetails,
                icon:
                    Icon(Icons.info_rounded, color: theme.colorScheme.primary),
                onPressed: () => _showSeriesDetails(
                    l10n,
                    l10n.kutSeriesFormat(id),
                    KutEngine.seriesById(id).taskKeys),
              ),
            ]),
          ),
        const SizedBox(height: 8),
        Text(l10n.kutCustomSeriesTitle,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        if (customs.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(l10n.kutCustomEmpty,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
        for (final s in customs)
          _radioCard(
            selected: _selectedSeries == 'custom:${s.id}',
            onTap: () => setState(() {
              _selectedSeries = 'custom:${s.id}';
              _selectedCustomSeriesId = s.id;
            }),
            child: Row(children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Flexible(
                          child: Text(s.name,
                              style: theme.textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w600)),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.secondaryContainer,
                            borderRadius: BorderRadius.circular(50),
                          ),
                          child: Text(l10n.kutCustomBadge,
                              style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSecondaryContainer,
                                  fontWeight: FontWeight.bold)),
                        ),
                      ]),
                      Text(
                          l10n.kutGamesCount(s.taskKeysJson
                                  .split(',')
                                  .where((k) => k.isNotEmpty)
                                  .length +
                              1),
                          style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant)),
                    ]),
              ),
              IconButton(
                tooltip: l10n.kutDetails,
                icon:
                    Icon(Icons.info_rounded, color: theme.colorScheme.primary),
                onPressed: () => _showSeriesDetails(
                    l10n,
                    s.name,
                    s.taskKeysJson
                        .split(',')
                        .where((k) => k.isNotEmpty)
                        .toList()),
              ),
              IconButton(
                tooltip: l10n.commonDelete,
                icon:
                    Icon(Icons.delete_rounded, color: theme.colorScheme.error),
                onPressed: () => _confirmDeleteSeries(l10n, s),
              ),
            ]),
          ),
        OutlinedButton.icon(
          onPressed: () => _createCustomSeries(l10n),
          icon: const Icon(Icons.add_rounded),
          label: Text(l10n.kutCustomCreateButton),
        ),
        const SizedBox(height: 20),
        Text(l10n.kutSetupMode,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        _radioCard(
          selected: _config['mode'] == 'SELECTABLE',
          onTap: () => setState(() => _config['mode'] = 'SELECTABLE'),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l10n.kutModeSelectable,
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600)),
            Text(l10n.kutModeSelectableSub,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ]),
        ),
        _radioCard(
          selected: _config['mode'] == 'SEQUENTIAL',
          onTap: () => setState(() => _config['mode'] = 'SEQUENTIAL'),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l10n.kutModeSequential,
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600)),
            Text(l10n.kutModeSequentialSub,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ]),
        ),
        const SizedBox(height: 8),
        Text(l10n.kutIslerPenaltyTitle, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final points in const [25, 50, 75])
            BrandChip(
              label: '$points',
              selected: _config['islerPenalty'] == '$points',
              onSelected: () =>
                  setState(() => _config['islerPenalty'] = '$points'),
            ),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(child: Text(l10n.kutCustomPoints)),
          IntStepper(
            value: int.tryParse(_config['islerPenalty'] ?? '') ??
                KutEngine.defaultIslerPenaltyPoints,
            min: 0,
            max: 500,
            onChanged: (v) => setState(() => _config['islerPenalty'] = '$v'),
          ),
        ]),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l10n.kutSpeakerBonusTitle,
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w600)),
              Text(l10n.kutSpeakerBonusSub,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ]),
          ),
          Switch(
            value: _config['speakerBonus'] == 'true',
            onChanged: (v) => setState(() => _config['speakerBonus'] = '$v'),
          ),
        ]),
        if (_config['speakerBonus'] == 'true') ...[
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: Text(l10n.kutSpeakerBonusPoints)),
            IntStepper(
              value: int.tryParse(_config['speakerBonusPoints'] ?? '') ??
                  KutEngine.defaultSpeakerBonusPoints,
              min: 0,
              max: 500,
              onChanged: (v) =>
                  setState(() => _config['speakerBonusPoints'] = '$v'),
            ),
          ]),
        ],
      ],
    );
  }

  Future<void> _confirmDeleteSeries(
      AppLocalizations l10n, CustomSery series) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.kutCustomDeleteTitle(series.name)),
        content: Text(l10n.kutCustomDeleteConfirm),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.commonCancel)),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.commonDelete)),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await ref.read(customDefinitionRepositoryProvider).deleteSeries(series.id);
    if (mounted && _selectedCustomSeriesId == series.id) {
      setState(() {
        _selectedCustomSeriesId = null;
        _selectedSeries = '1';
      });
    }
  }

  Future<void> _createCustomSeries(AppLocalizations l10n) async {
    final created = await Navigator.of(context).push<CustomSery?>(
      MaterialPageRoute<CustomSery?>(
        builder: (_) => const KutCustomSeriesCreateScreen(),
      ),
    );
    if (created != null && mounted) {
      ref.invalidate(kutCustomSeriesProvider);
      setState(() {
        _selectedSeries = 'custom:${created.id}';
        _selectedCustomSeriesId = created.id;
      });
    }
  }

  Map<int, PlayerRecord> _byId() {
    final players = ref.watch(playersProvider).value ?? const <PlayerRecord>[];
    return {for (final p in players) p.id: p};
  }

  Widget _seatStep(AppLocalizations l10n) {
    final byId = _byId();
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(l10n.kutSeatOrderSub,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _shuffle,
          icon: const Icon(Icons.shuffle_rounded),
          label: Text(l10n.kutShuffle),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < _seatOrder.length; i++) ...[
          BrandCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.colorScheme.primaryContainer),
                child: Text('${i + 1}',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 10),
              PlayerAvatar(
                  label: byId[_seatOrder[i]]?.initials ?? '?',
                  colorIndex: byId[_seatOrder[i]]?.colorIndex ?? 0),
              const SizedBox(width: 10),
              Expanded(child: Text(byId[_seatOrder[i]]?.fullName ?? '')),
              IconButton(
                tooltip: l10n.kutMoveUp,
                onPressed: i == 0 ? null : () => _move(i, i - 1),
                icon: const Icon(Icons.arrow_upward_rounded),
              ),
              IconButton(
                tooltip: l10n.kutMoveDown,
                onPressed:
                    i == _seatOrder.length - 1 ? null : () => _move(i, i + 1),
                icon: const Icon(Icons.arrow_downward_rounded),
              ),
            ]),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  Widget _speakerStep(AppLocalizations l10n) {
    final byId = _byId();
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(l10n.kutFirstSpeakerSub,
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 12),
        if (_firstSpeakerId == null) PanelHint(l10n.kutSelectFirstSpeaker),
        for (final id in _seatOrder)
          _radioCard(
            selected: _firstSpeakerId == id,
            trailingRadio: true,
            onTap: () => setState(() => _firstSpeakerId = id),
            child: Row(children: [
              PlayerAvatar(
                  label: byId[id]?.initials ?? '?',
                  colorIndex: byId[id]?.colorIndex ?? 0),
              const SizedBox(width: 10),
              Expanded(child: Text(byId[id]?.fullName ?? '')),
            ]),
          ),
      ],
    );
  }

  Widget _readyStep(AppLocalizations l10n) {
    final byId = _byId();
    final theme = Theme.of(context);
    Widget row(String label, String value) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(children: [
            Expanded(
                child: Text(label,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.colorScheme.onSurfaceVariant))),
            Text(value, style: theme.textTheme.bodyLarge),
          ]),
        );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 12),
        BrandCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              row(l10n.kutReadySeries, _selectedSeriesName(l10n)),
              row(
                  l10n.kutReadyMode,
                  _config['mode'] == 'SEQUENTIAL'
                      ? l10n.kutModeSequential
                      : l10n.kutModeSelectable),
              row(l10n.kutIslerPenaltyTitle, '${_config['islerPenalty']}'),
              row(
                  l10n.kutSpeakerBonusTitle,
                  _config['speakerBonus'] == 'true'
                      ? '${l10n.kutOn} (${_config['speakerBonusPoints']})'
                      : l10n.kutOff),
              row(l10n.kutReadyFirstSpeaker,
                  byId[_firstSpeakerId]?.fullName ?? ''),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SharingSetupCard(
          selectedPlayers: [
            for (final id in _seatOrder)
              if (byId[id] case final player?) player,
          ],
          sharing: _sharing,
          onChanged: (value) => setState(() => _sharing = value),
        ),
        Text(l10n.kutReadyPlayers(_seatOrder.length),
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        for (var i = 0; i < _seatOrder.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.colorScheme.primaryContainer),
                child: Text('${i + 1}',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 10),
              PlayerAvatar(
                  label: byId[_seatOrder[i]]?.initials ?? '?',
                  colorIndex: byId[_seatOrder[i]]?.colorIndex ?? 0),
              const SizedBox(width: 10),
              Expanded(child: Text(byId[_seatOrder[i]]?.fullName ?? '')),
              if (_firstSpeakerId == _seatOrder[i])
                Icon(Icons.record_voice_over_rounded,
                    color: theme.colorScheme.primary),
            ]),
          ),
      ],
    );
  }

  String _selectedSeriesName(AppLocalizations l10n) {
    if (_selectedSeries.startsWith('custom:')) {
      final id = int.tryParse(_selectedSeries.split(':').last);
      final series =
          ref.watch(kutCustomSeriesProvider).value ?? const <CustomSery>[];
      return series.where((s) => s.id == id).map((s) => s.name).firstOrNull ??
          l10n.kutCustomSeries;
    }
    return l10n.kutSeriesFormat(int.tryParse(_selectedSeries) ?? 1);
  }
}

/// Özel seri oluşturma ayrı ekranı (Android KutCustomSeriesCreateScreen
/// paritesi): isim + seçilen görevler (sıralı, numaralı) + uygun görevler,
/// altta tam genişlik Kaydet. Kaydet isim+görev yokken pasif.
class KutCustomSeriesCreateScreen extends ConsumerStatefulWidget {
  const KutCustomSeriesCreateScreen({super.key});

  @override
  ConsumerState<KutCustomSeriesCreateScreen> createState() =>
      _KutCustomSeriesCreateScreenState();
}

class _KutCustomSeriesCreateScreenState
    extends ConsumerState<KutCustomSeriesCreateScreen> {
  final _nameController = TextEditingController();
  final List<String> _tasks = [];
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  bool get _canSave =>
      !_saving && _nameController.text.trim().isNotEmpty && _tasks.isNotEmpty;

  Future<void> _save(AppLocalizations l10n) async {
    if (!_canSave) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final repo = ref.read(customDefinitionRepositoryProvider);
      final id = await repo.addSeries(
          name: _nameController.text.trim(), taskKeys: _tasks.join(','));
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
    final theme = Theme.of(context);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: BrandAppBar(
          title: l10n.kutCustomCreateTitle, backTooltip: l10n.commonBack),
      body: BrandBackground(
        child: SafeArea(
          minimum: const EdgeInsets.only(top: 64),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
              child: Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        TextField(
                          key: const ValueKey('kut-custom-series-name'),
                          controller: _nameController,
                          restorationId: 'kut-custom-series-name',
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                              labelText: l10n.kutCustomNameHint),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          l10n.kutCustomTasksHint,
                          style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Expanded(
                              child: Text(l10n.kutCustomSelectedTasks,
                                  style: theme.textTheme.titleMedium
                                      ?.copyWith(fontWeight: FontWeight.bold)),
                            ),
                            const SizedBox(width: 12),
                            Flexible(
                              child: Text(
                                  l10n.kutCustomSelectedCount(_tasks.length),
                                  textAlign: TextAlign.end,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                      color:
                                          theme.colorScheme.onSurfaceVariant)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        if (_tasks.isEmpty)
                          Text(l10n.kutCustomNoTasks,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant))
                        else
                          for (var i = 0; i < _tasks.length; i++) ...[
                            Container(
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
                              child: Row(children: [
                                Container(
                                  width: 32,
                                  height: 32,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.surface,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text('${i + 1}',
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: theme.colorScheme
                                                  .onPrimaryContainer)),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(kutTaskName(l10n, _tasks[i]),
                                      style: theme.textTheme.bodyLarge
                                          ?.copyWith(
                                              fontWeight: FontWeight.w500)),
                                ),
                                IconButton(
                                  tooltip: l10n.commonDelete,
                                  icon: Icon(Icons.close_rounded,
                                      color:
                                          theme.colorScheme.onPrimaryContainer),
                                  onPressed: () =>
                                      setState(() => _tasks.removeAt(i)),
                                ),
                              ]),
                            ),
                            const SizedBox(height: 10),
                          ],
                        const SizedBox(height: 16),
                        Text(l10n.kutAvailableTasks,
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        for (final task in KutEngine.regularTasks) ...[
                          BrandCard(
                            padding: EdgeInsets.zero,
                            onTap: _tasks.contains(task)
                                ? null
                                : () => setState(() => _tasks.add(task)),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(children: [
                                Expanded(
                                  child: Text(kutTaskName(l10n, task),
                                      style:
                                          theme.textTheme.bodyLarge?.copyWith(
                                        fontWeight: FontWeight.w500,
                                        color: _tasks.contains(task)
                                            ? theme.colorScheme.onSurfaceVariant
                                            : theme.colorScheme.onSurface,
                                      )),
                                ),
                                Icon(
                                  _tasks.contains(task)
                                      ? Icons.check_rounded
                                      : Icons.add_rounded,
                                  color: _tasks.contains(task)
                                      ? theme.colorScheme.primary
                                      : theme.colorScheme.onSurfaceVariant,
                                ),
                              ]),
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                        if (_error != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(_error!,
                                style:
                                    TextStyle(color: theme.colorScheme.error)),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        key: const ValueKey('kut-custom-series-save'),
                        onPressed: _canSave ? () => _save(l10n) : null,
                        child: Text(l10n.commonSave),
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
}
