import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/model/player.dart';
import '../../core/theme/brand_background.dart';
import '../../core/widgets/common_widgets.dart';
import '../../l10n/generated/app_localizations.dart';
import '../players/players_screen.dart';

class ToolsScreen extends ConsumerStatefulWidget {
  const ToolsScreen({super.key});

  @override
  ConsumerState<ToolsScreen> createState() => _ToolsScreenState();
}

class _ToolsScreenState extends ConsumerState<ToolsScreen> {
  final math.Random _random = math.Random();

  // Zar
  int _diceCount = 2;
  List<int> _diceValues = const [];

  // Yazı tura
  bool? _coinHeads;

  // Sayaç
  static const List<int> _timerPresets = [1, 5, 10, 15, 30];
  int _timerMinutes = 5;
  int _remainingSeconds = 5 * 60;
  bool _timerRunning = false;
  bool _timerDone = false;
  Timer? _timer;
  DateTime? _endAt;

  // İsim seçici
  String? _pickedName;
  bool _nameError = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _rollDice() => setState(() {
        _diceValues = [
          for (var i = 0; i < _diceCount; i++) 1 + _random.nextInt(6)
        ];
      });

  void _setDiceCount(int count) => setState(() {
        _diceCount = count;
        _diceValues = const [];
      });

  void _flipCoin() => setState(() => _coinHeads = _random.nextBool());

  void _selectMinutes(int minutes) => setState(() {
        if (_timerRunning) return;
        _timerMinutes = minutes;
        _remainingSeconds = minutes * 60;
        _timerDone = false;
      });

  void _toggleTimer() {
    if (_timerRunning) {
      _timer?.cancel();
      final endAt = _endAt;
      final remaining =
          endAt == null ? 0 : endAt.difference(DateTime.now()).inSeconds;
      setState(() {
        _timerRunning = false;
        _endAt = null;
        _remainingSeconds = remaining < 0 ? 0 : remaining;
      });
      return;
    }
    if (_timerDone || _remainingSeconds <= 0) return;
    setState(() {
      _timerRunning = true;
      _endAt = DateTime.now().add(Duration(seconds: _remainingSeconds));
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final endAt = _endAt;
    if (endAt == null) return;
    final remaining = endAt.difference(DateTime.now()).inSeconds;
    if (remaining <= 0) {
      _timer?.cancel();
      if (!mounted) return;
      setState(() {
        _remainingSeconds = 0;
        _timerRunning = false;
        _timerDone = true;
        _endAt = null;
      });
    } else if (mounted) {
      setState(() => _remainingSeconds = remaining);
    }
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _timerRunning = false;
      _timerDone = false;
      _endAt = null;
      _remainingSeconds = _timerMinutes * 60;
    });
  }

  void _pickName(List<PlayerRecord> players) => setState(() {
        if (players.isEmpty) {
          _pickedName = null;
          _nameError = true;
        } else {
          _nameError = false;
          _pickedName = players[_random.nextInt(players.length)].fullName;
        }
      });

  String _formatTime(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final rest = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$rest';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final playersAsync = ref.watch(playersProvider);
    final players = playersAsync.value ?? const <PlayerRecord>[];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tools)),
      body: BrandBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 840),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _card(
                    theme,
                    icon: Icons.casino_outlined,
                    title: l10n.toolsDice,
                    children: [
                      Row(children: [
                        Expanded(child: Text(l10n.toolsDiceCount(_diceCount))),
                        IntStepper(
                          value: _diceCount,
                          min: 1,
                          max: 6,
                          onChanged: _setDiceCount,
                        ),
                      ]),
                      const SizedBox(height: 8),
                      Semantics(
                        label: _diceValues.isEmpty
                            ? l10n.toolsDice
                            : l10n.toolsDiceResult(_diceValues.join(', ')),
                        excludeSemantics: true,
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final value in _diceValues)
                              Container(
                                width: 44,
                                height: 44,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text('$value',
                                    style: theme.textTheme.titleMedium),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: FilledButton.icon(
                          onPressed: _rollDice,
                          icon: const Icon(Icons.casino),
                          label: Text(l10n.toolsRoll),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _card(
                    theme,
                    icon: Icons.monetization_on_outlined,
                    title: l10n.toolsCoin,
                    children: [
                      Row(children: [
                        CircleAvatar(
                          radius: 32,
                          backgroundColor:
                              theme.colorScheme.primary.withValues(alpha: .85),
                          child: Text(
                            '₺',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: theme.colorScheme.onPrimary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            _coinHeads == null
                                ? l10n.toolsFlip
                                : (_coinHeads!
                                    ? l10n.toolsHeads
                                    : l10n.toolsTails),
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                      ]),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: FilledButton.icon(
                          onPressed: _flipCoin,
                          icon: const Icon(Icons.refresh),
                          label: Text(l10n.toolsFlip),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _card(
                    theme,
                    icon: Icons.timer_outlined,
                    title: l10n.toolsTimer,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final minutes in _timerPresets)
                            ChoiceChip(
                              label: Text(l10n.toolsMinutes(minutes)),
                              selected: _timerMinutes == minutes,
                              onSelected: _timerRunning
                                  ? null
                                  : (_) => _selectMinutes(minutes),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _timerDone
                            ? l10n.toolsTimerDone
                            : _formatTime(_remainingSeconds),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(children: [
                        FilledButton.icon(
                          onPressed: _timerDone ? null : _toggleTimer,
                          icon: Icon(_timerRunning
                              ? Icons.pause
                              : Icons.play_arrow),
                          label: Text(_timerRunning
                              ? l10n.toolsPause
                              : l10n.toolsStart),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: _resetTimer,
                          child: Text(l10n.toolsReset),
                        ),
                      ]),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _card(
                    theme,
                    icon: Icons.shuffle_outlined,
                    title: l10n.toolsNamePicker,
                    children: [
                      if (_nameError && _pickedName == null)
                        Text(l10n.toolsNamePickerEmpty,
                            style: TextStyle(
                                color: theme.colorScheme.error)),
                      if (_pickedName != null)
                        Text(l10n.toolsPickedName(_pickedName!),
                            style: theme.textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: FilledButton.icon(
                          onPressed: () => _pickName(players),
                          icon: const Icon(Icons.shuffle),
                          label: Text(l10n.toolsPick),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(
    ThemeData theme, {
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) =>
      BrandCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Icon(icon, color: theme.colorScheme.primary),
              const SizedBox(width: 10),
              Text(title, style: theme.textTheme.titleMedium),
            ]),
            const SizedBox(height: 10),
            ...children,
          ],
        ),
      );
}
