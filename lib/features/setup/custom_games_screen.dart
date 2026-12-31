import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/db/app_database.dart';
import '../../core/db/providers.dart';
import '../../core/meta_codec.dart';
import '../../core/model/game_definitions.dart';
import '../../core/model/game_type.dart';
import '../../core/theme/brand_background.dart';
import '../../core/widgets/app_navigator.dart';
import '../../core/widgets/common_widgets.dart';
import '../../l10n/generated/app_localizations.dart';
import 'generic_setup_screen.dart';

/// Android'deki özel oyun akışı (§4.8/§5): tanım listesi → kurulum;
/// oluşturma ekranı config'i eksiksiz yazar (boş config ile oyun başlamaz).
class CustomGamesScreen extends ConsumerWidget {
  const CustomGamesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final repo = ref.watch(customDefinitionRepositoryProvider);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: BrandAppBar(
          title: l10n.customGamesTitle, backTooltip: l10n.commonBack),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton.icon(
          key: const ValueKey('custom-create-button'),
          onPressed: () => AppNavigator.pushUnique<void>(
            context,
            'custom-create',
            (_) => const CreateCustomGameScreen(),
          ),
          icon: const Icon(Icons.add_rounded),
          label: Text(l10n.customGameCreateButton),
        ),
      ),
      body: BrandBackground(
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.only(top: 64),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
              child: StreamBuilder<List<CustomGame>>(
                stream: repo.watchGames(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting &&
                      !snapshot.hasData) {
                    return const BrandLoading();
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text(l10n.loadingError));
                  }
                  final games = snapshot.data ?? const <CustomGame>[];
                  if (games.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(32),
                      child: Center(
                        child: Text(
                          l10n.customGameEmpty,
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant),
                        ),
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: games.length,
                    itemBuilder: (context, index) {
                      final game = games[index];
                      final config = MetaCodec.decode(game.configJson);
                      final min = int.tryParse(config['minP'] ?? '') ?? 2;
                      final max = int.tryParse(config['maxP'] ?? '') ?? 8;
                      final winner = config['winnerHigh'] == 'false'
                          ? l10n.customGameWinnerLow
                          : l10n.customGameWinnerHigh;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: BrandCard(
                          onTap: () => AppNavigator.pushUnique<void>(
                            context,
                            'setup-custom-${game.id}',
                            (_) => GenericSetupScreen(
                              type: GameType.custom,
                              initialConfig: {
                                ...config,
                                'name': GameDefinitions.sanitizeLabel(
                                  config['name'] ?? game.name,
                                ),
                                'customGameId': '${game.id}',
                              },
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      game.name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                              fontWeight: FontWeight.w600),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      l10n.customGamePlayersRangeFormat(
                                          min, max),
                                      style: TextStyle(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurfaceVariant),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      winner,
                                      style: TextStyle(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurfaceVariant),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                key: ValueKey('custom-delete-${game.id}'),
                                tooltip: l10n.commonDelete,
                                icon: const Icon(Icons.delete_rounded),
                                onPressed: () async {
                                  final confirmed = await showDialog<bool>(
                                    context: context,
                                    builder: (dialogContext) => AlertDialog(
                                      title: Text(game.name),
                                      content:
                                          Text(l10n.customGameDeleteConfirm),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(
                                            dialogContext,
                                            false,
                                          ),
                                          child: Text(l10n.commonCancel),
                                        ),
                                        TextButton(
                                          onPressed: () => Navigator.pop(
                                            dialogContext,
                                            true,
                                          ),
                                          child: Text(l10n.commonDelete,
                                              style: TextStyle(
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .error)),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (confirmed == true) {
                                    await repo.deleteGame(game.id);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PresetRow {
  _PresetRow({String label = '', String points = ''})
      : label = TextEditingController(text: label),
        points = TextEditingController(text: points);

  final TextEditingController label;
  final TextEditingController points;

  void dispose() {
    label.dispose();
    points.dispose();
  }
}

class CreateCustomGameScreen extends ConsumerStatefulWidget {
  const CreateCustomGameScreen({super.key});

  @override
  ConsumerState<CreateCustomGameScreen> createState() =>
      _CreateCustomGameScreenState();
}

class _CreateCustomGameScreenState
    extends ConsumerState<CreateCustomGameScreen> {
  final _name = TextEditingController();
  final _endValue = TextEditingController(text: '101');
  final _start = TextEditingController(text: '0');
  final List<_PresetRow> _quick = [_PresetRow()];
  final List<_PresetRow> _penalties = [_PresetRow()];
  var _minPlayers = 2;
  var _maxPlayers = 4;
  var _winnerHigh = true;
  var _endMode = 'target';
  var _saving = false;
  String? _error;

  @override
  void dispose() {
    final controllers = [_name, _endValue, _start];
    final rows = [..._quick, ..._penalties];
    // Rota çıkış animasyonu sürerken alanlar hâlâ yeniden çizilebilir.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (final controller in controllers) {
          controller.dispose();
        }
        for (final row in rows) {
          row.dispose();
        }
      });
    });
    super.dispose();
  }

  String _encodePresets(List<_PresetRow> rows) {
    final presets = <PenaltyPreset>[];
    for (final row in rows) {
      final label = GameDefinitions.sanitizeLabel(row.label.text);
      final points = int.tryParse(row.points.text.trim());
      if (label.isEmpty || points == null) continue;
      presets.add(
        PenaltyPreset(
          typeKey: 'custom_preset',
          label: label,
          points: points.clamp(-1000000, 1000000),
        ),
      );
    }
    return GameDefinitions.encodePresetList(presets);
  }

  Future<void> _save(AppLocalizations l10n) async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = l10n.customGameNameRequired);
      return;
    }
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final sanitizedName = GameDefinitions.sanitizeLabel(name);
      final endValue =
          (int.tryParse(_endValue.text.trim()) ?? 0).clamp(0, 1000000);
      final start =
          (int.tryParse(_start.text.trim()) ?? 0).clamp(-1000000, 1000000);
      final config = <String, String>{
        'name': sanitizedName,
        'minP': '$_minPlayers',
        'maxP': '$_maxPlayers',
        'winnerHigh': '$_winnerHigh',
        'endMode': _endMode,
        'endValue': '$endValue',
        'start': '$start',
        'quick': _encodePresets(_quick),
        'penalties': _encodePresets(_penalties),
      };
      await ref.read(customDefinitionRepositoryProvider).addGame(
            name: sanitizedName,
            configJson: MetaCodec.encode(config),
          );
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: BrandAppBar(
          title: l10n.customGameCreateTitle, backTooltip: l10n.commonBack),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton(
          key: const ValueKey('custom-save'),
          onPressed: _saving ? null : () => _save(l10n),
          child: _saving
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.commonSave),
        ),
      ),
      body: BrandBackground(
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.only(top: 64),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextField(
                    key: const ValueKey('custom-name'),
                    restorationId: 'custom-name',
                    controller: _name,
                    // Yedek doğrulaması + paylaşım kuralı gameName <= 80;
                    // sınırsız ad kendi yedeğini bile import ettirmezdi.
                    inputFormatters: [LengthLimitingTextInputFormatter(80)],
                    onChanged: (_) => setState(() => _error = null),
                    decoration: InputDecoration(
                      labelText: l10n.customGameNameHint,
                      errorText: _error,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _stepperRow(
                    l10n.customGameMinPlayers,
                    'custom-min-players',
                    _minPlayers,
                    2,
                    8,
                    (value) => setState(() {
                      _minPlayers = value;
                      if (_maxPlayers < value) _maxPlayers = value;
                    }),
                  ),
                  _stepperRow(
                    l10n.customGameMaxPlayers,
                    'custom-max-players',
                    _maxPlayers,
                    _minPlayers,
                    8,
                    (value) => setState(() => _maxPlayers = value),
                  ),
                  const SizedBox(height: 8),
                  _chips(
                    l10n.customGameWinnerHigh,
                    [
                      ('true', l10n.customGameWinnerHigh),
                      ('false', l10n.customGameWinnerLow),
                    ],
                    '$_winnerHigh',
                    (value) => setState(() => _winnerHigh = value == 'true'),
                    'custom-winner',
                  ),
                  _chips(
                    l10n.genericEndTitle,
                    [
                      ('target', l10n.genericEndTarget),
                      ('hands', l10n.genericEndHands),
                      ('free', l10n.customGameEndNone),
                    ],
                    _endMode,
                    (value) => setState(() => _endMode = value),
                    'custom-end-mode',
                  ),
                  if (_endMode != 'free') ...[
                    TextField(
                      key: const ValueKey('custom-end-value'),
                      restorationId: 'custom-end-value',
                      controller: _endValue,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(7),
                      ],
                      decoration: InputDecoration(
                        labelText: _endMode == 'hands'
                            ? l10n.genericEndHands
                            : l10n.genericEndTarget,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  TextField(
                    key: const ValueKey('custom-start'),
                    restorationId: 'custom-start',
                    controller: _start,
                    keyboardType: const TextInputType.numberWithOptions(
                      signed: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^-?\d{0,7}')),
                    ],
                    decoration: InputDecoration(
                      labelText: l10n.customGameStartPoints,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _presetSection(l10n.customGameQuickTitle, _quick, 'quick'),
                  const SizedBox(height: 24),
                  _presetSection(
                      l10n.customGamePenaltiesTitle, _penalties, 'penalty'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _stepperRow(
    String label,
    String key,
    int value,
    int min,
    int max,
    ValueChanged<int> onChanged,
  ) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            Expanded(child: Text(label)),
            IntStepper(
              key: ValueKey(key),
              value: value,
              min: min,
              max: max,
              onChanged: onChanged,
            ),
          ],
        ),
      );

  Widget _chips(
    String label,
    List<(String, String)> options,
    String current,
    ValueChanged<String> onChanged,
    String keyPrefix,
  ) =>
      Padding(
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
                  BrandChip(
                    key: ValueKey('$keyPrefix-$value'),
                    label: text,
                    selected: current == value,
                    onSelected: () => onChanged(value),
                  ),
              ],
            ),
          ],
        ),
      );

  Widget _presetSection(
    String title,
    List<_PresetRow> rows,
    String keyPrefix,
  ) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title,
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Text(l10n.customGameQuickHint,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant)),
        const SizedBox(height: 8),
        for (var index = 0; index < rows.length; index++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    key: ValueKey('$keyPrefix-label-$index'),
                    controller: rows[index].label,
                    // Ceza etiketi yedek sınırıyla aynı: <= 120.
                    inputFormatters: [LengthLimitingTextInputFormatter(120)],
                    decoration:
                        InputDecoration(labelText: l10n.customGameNameHint),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    key: ValueKey('$keyPrefix-points-$index'),
                    controller: rows[index].points,
                    keyboardType: const TextInputType.numberWithOptions(
                      signed: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^-?\d{0,7}')),
                    ],
                    decoration: InputDecoration(
                        labelText: l10n.customGameQuickValueHint),
                  ),
                ),
                IconButton(
                  key: ValueKey('$keyPrefix-remove-$index'),
                  tooltip: l10n.commonDelete,
                  icon: const Icon(Icons.delete_rounded),
                  onPressed: () => setState(() {
                    final removed = rows.removeAt(index);
                    if (rows.isEmpty) rows.add(_PresetRow());
                    WidgetsBinding.instance
                        .addPostFrameCallback((_) => removed.dispose());
                  }),
                ),
              ],
            ),
          ),
        OutlinedButton.icon(
          key: ValueKey('$keyPrefix-add'),
          onPressed: () => setState(() => rows.add(_PresetRow())),
          icon: const Icon(Icons.add_rounded),
          label: Text(l10n.customGameAddRow),
        ),
      ],
    );
  }
}
