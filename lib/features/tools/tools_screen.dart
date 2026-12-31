import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/settings/feedback_service.dart';
import '../../core/settings/settings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/brand_background.dart';
import '../../core/widgets/adaptive.dart';
import '../../core/widgets/brand_widgets.dart';
import '../../core/widgets/common_widgets.dart';
import '../../l10n/generated/app_localizations.dart';

/// Android ToolsScreen paritesi: zar (pip yüzleri + sayı çipleri),
/// yazı-tura, sayaç (ceil, çip sıfırlar, restore) ve ayrı çok satırlı
/// isim listesinden İsim Kurası. Geniş ekranda iki sütun.
class ToolsScreen extends ConsumerStatefulWidget {
  const ToolsScreen({super.key});

  /// Testte duvar saatini ilerletmek için.
  static DateTime Function()? debugClock;

  @override
  ConsumerState<ToolsScreen> createState() => _ToolsScreenState();
}

class _ToolsScreenState extends ConsumerState<ToolsScreen>
    with RestorationMixin {
  final math.Random _random = math.Random();

  final RestorableInt _diceCount = RestorableInt(2);
  final RestorableString _diceValues = RestorableString('');
  final RestorableBoolN _coinHeads = RestorableBoolN(null);
  final RestorableInt _timerMinutes = RestorableInt(5);
  final RestorableInt _remainingSeconds = RestorableInt(5 * 60);
  final RestorableBool _timerRunning = RestorableBool(false);
  final RestorableInt _endAtMillis = RestorableInt(0);
  final RestorableTextEditingController _namesController =
      RestorableTextEditingController();
  final RestorableStringN _pickedName = RestorableStringN(null);
  final RestorableBool _nameError = RestorableBool(false);
  Timer? _timer;

  @override
  String? get restorationId => 'tools-screen';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    registerForRestoration(_diceCount, 'diceCount');
    registerForRestoration(_diceValues, 'diceValues');
    registerForRestoration(_coinHeads, 'coinHeads');
    registerForRestoration(_timerMinutes, 'timerMinutes');
    registerForRestoration(_remainingSeconds, 'remainingSeconds');
    registerForRestoration(_timerRunning, 'timerRunning');
    registerForRestoration(_endAtMillis, 'endAtMillis');
    registerForRestoration(_namesController, 'names');
    registerForRestoration(_pickedName, 'pickedName');
    registerForRestoration(_nameError, 'nameError');
    if (_timerRunning.value) _startTicker();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _diceCount.dispose();
    _diceValues.dispose();
    _coinHeads.dispose();
    _timerMinutes.dispose();
    _remainingSeconds.dispose();
    _timerRunning.dispose();
    _endAtMillis.dispose();
    _namesController.dispose();
    _pickedName.dispose();
    _nameError.dispose();
    super.dispose();
  }

  List<int> get _dice => _diceValues.value.isEmpty
      ? const []
      : _diceValues.value.split(',').map(int.parse).toList();

  void _rollDice() => setState(() {
        _diceValues.value = [
          for (var i = 0; i < _diceCount.value; i++) 1 + _random.nextInt(6)
        ].join(',');
      });

  void _flipCoin() => setState(() => _coinHeads.value = _random.nextBool());

  static int _ceilSeconds(int millis) =>
      millis <= 0 ? 0 : (millis + 999) ~/ 1000;

  void _selectMinutes(int minutes) => setState(() {
        _timer?.cancel();
        _timerRunning.value = false;
        _endAtMillis.value = 0;
        _timerMinutes.value = minutes;
        _remainingSeconds.value = minutes * 60;
      });

  void _startTicker() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 250), (_) => _tick());
  }

  void _toggleTimer() {
    if (_timerRunning.value) {
      _timer?.cancel();
      setState(() {
        _remainingSeconds.value = _ceilSeconds(_endAtMillis.value -
            (ToolsScreen.debugClock?.call() ?? DateTime.now())
                .millisecondsSinceEpoch);
        _timerRunning.value = false;
        _endAtMillis.value = 0;
      });
      return;
    }
    if (_remainingSeconds.value <= 0) return;
    setState(() {
      _timerRunning.value = true;
      _endAtMillis.value = (ToolsScreen.debugClock?.call() ?? DateTime.now())
              .millisecondsSinceEpoch +
          _remainingSeconds.value * 1000;
    });
    _startTicker();
  }

  void _tick() {
    if (!mounted) return;
    final millisLeft = _endAtMillis.value -
        (ToolsScreen.debugClock?.call() ?? DateTime.now())
            .millisecondsSinceEpoch;
    final next = _ceilSeconds(millisLeft);
    // Saniye değişmediyse yeniden çizim yok.
    if (next == _remainingSeconds.value && millisLeft > 0) return;
    setState(() {
      _remainingSeconds.value = next;
      if (millisLeft <= 0) {
        _timer?.cancel();
        _timerRunning.value = false;
        _endAtMillis.value = 0;
        try {
          FeedbackService(ref.read(appSettingsProvider)).timerFinished();
        } catch (_) {}
      }
    });
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _timerRunning.value = false;
      _endAtMillis.value = 0;
      _remainingSeconds.value = _timerMinutes.value * 60;
    });
  }

  void _pickName() => setState(() {
        final names = _namesController.value.text
            .split('\n')
            .map((line) => line.trim())
            .where((line) => line.isNotEmpty)
            .toList();
        if (names.isEmpty) {
          _pickedName.value = null;
          _nameError.value = true;
        } else {
          _nameError.value = false;
          _pickedName.value = names[_random.nextInt(names.length)];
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
    final wide = Adaptive.isWide(context);
    final dice = _diceCard(l10n);
    final coin = _coinCard(l10n);
    final timer = _timerCard(l10n);
    final names = _nameCard(l10n);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: BrandAppBar(title: l10n.toolsTitle, backTooltip: l10n.commonBack),
      body: BrandBackground(
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.only(top: 64),
          child: AdaptiveContent(
            maxWidth: Adaptive.gridMaxWidth,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: wide
                  ? [
                      // İki bağımsız sütun (masonry): kısa kartın altında
                      // büyük boşluk kalmaz, kartlar dengesiz durmaz.
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(children: [
                              dice,
                              const SizedBox(height: 16),
                              timer,
                            ]),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(children: [
                              coin,
                              const SizedBox(height: 16),
                              names,
                            ]),
                          ),
                        ],
                      ),
                    ]
                  : [
                      dice,
                      const SizedBox(height: 16),
                      coin,
                      const SizedBox(height: 16),
                      timer,
                      const SizedBox(height: 16),
                      names,
                    ],
            ),
          ),
        ),
      ),
    );
  }

  /// Çipleri 48dp dokunma hedefini koruyarak dengeli satırlara böler:
  /// sığarsa tek satır eşit genişlik, dar ekranda 3+3 / 3+2 gibi.
  Widget _chipGrid(List<Widget> chips) => LayoutBuilder(
        builder: (context, constraints) {
          final maxCols = ((constraints.maxWidth + 8) / 56).floor();
          final cols = maxCols.clamp(1, chips.length);
          final rows = (chips.length / cols).ceil();
          final perRow = (chips.length / rows).ceil();
          return Column(children: [
            for (var r = 0; r < rows; r++) ...[
              if (r > 0) const SizedBox(height: 8),
              Row(children: [
                for (var c = 0; c < perRow; c++) ...[
                  if (c > 0) const SizedBox(width: 8),
                  Expanded(
                    child: r * perRow + c < chips.length
                        ? chips[r * perRow + c]
                        : const SizedBox.shrink(),
                  ),
                ],
              ]),
            ],
          ]);
        },
      );

  Widget _card({
    required IconData icon,
    required (Color, Color) accent,
    required String title,
    required List<Widget> children,
  }) =>
      BrandCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              GradientBadge(
                colors: accent,
                size: 44,
                child: Icon(icon, color: BrandColors.cream, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleLarge),
              ),
            ]),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      );

  Widget _diceCard(AppLocalizations l10n) => _card(
        icon: Icons.casino_rounded,
        accent: (const Color(0xFF6E3B12), const Color(0xFFD98E4A)),
        title: l10n.toolsDiceTitle,
        children: [
          Text(l10n.toolsDiceCount,
              style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 6),
          _chipGrid([
            for (var count = 1; count <= 6; count++)
              BrandChip(
                label: '$count',
                selected: _diceCount.value == count,
                onSelected: () => setState(() {
                  _diceCount.value = count;
                  _diceValues.value = '';
                }),
              ),
          ]),
          if (_dice.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [for (final value in _dice) _DiceFace(value: value)],
            ),
          ],
          const SizedBox(height: 12),
          FilledButton(onPressed: _rollDice, child: Text(l10n.toolsRoll)),
        ],
      );

  Widget _coinCard(AppLocalizations l10n) => _card(
        icon: Icons.toll_rounded,
        accent: (const Color(0xFF8F6B14), BrandColors.gold),
        title: l10n.toolsCoinTitle,
        children: [
          if (_coinHeads.value != null) ...[
            Row(children: [
              Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                      colors: [Color(0xFF8F6B14), BrandColors.gold]),
                  border: Border.all(color: const Color(0xFF8F6B14), width: 2),
                ),
                child: Text('₺',
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(color: const Color(0xFF2E1F00))),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _coinHeads.value!
                        ? l10n.toolsCoinHeads
                        : l10n.toolsCoinTails,
                    maxLines: 1,
                    softWrap: false,
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary),
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 12),
          ],
          FilledButton(onPressed: _flipCoin, child: Text(l10n.toolsCoinFlip)),
        ],
      );

  Widget _timerCard(AppLocalizations l10n) {
    final theme = Theme.of(context);
    return _card(
      icon: Icons.timer_rounded,
      accent: (const Color(0xFF0E5A6E), const Color(0xFF1B9AAA)),
      title: l10n.toolsTimerTitle,
      children: [
        // Kart başlığı zaten "Sayaç": yinelenen iç etiket yok, süre çipleri dengeli ızgarada.
        _chipGrid([
          for (final minutes in const [1, 5, 10, 15, 30])
            BrandChip(
              label: l10n.toolsTimerMinutesFormat(minutes),
              selected: _timerMinutes.value == minutes,
              onSelected: () => _selectMinutes(minutes),
            ),
        ]),
        const SizedBox(height: 12),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            _formatTime(_remainingSeconds.value),
            maxLines: 1,
            softWrap: false,
            style: theme.textTheme.displayMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: _remainingSeconds.value == 0
                  ? theme.colorScheme.error
                  : theme.colorScheme.primary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: FilledButton(
              onPressed: _remainingSeconds.value > 0 ? _toggleTimer : null,
              child: Text(_timerRunning.value
                  ? l10n.toolsTimerPause
                  : l10n.toolsTimerStart),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton(
              onPressed: _resetTimer,
              child: Text(l10n.toolsTimerReset),
            ),
          ),
        ]),
      ],
    );
  }

  Widget _nameCard(AppLocalizations l10n) => _card(
        icon: Icons.shuffle_rounded,
        accent: (BrandColors.tea, BrandColors.teaLight),
        title: l10n.toolsNameTitle,
        children: [
          TextField(
            controller: _namesController.value,
            onChanged: (_) => setState(() {
              _pickedName.value = null;
              _nameError.value = false;
            }),
            minLines: 3,
            maxLines: null,
            decoration: InputDecoration(labelText: l10n.toolsNameHint),
          ),
          if (_nameError.value) ...[
            const SizedBox(height: 8),
            Text(l10n.toolsNameEmpty,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
          if (_pickedName.value != null) ...[
            const SizedBox(height: 8),
            Text(
              _pickedName.value!,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
          ],
          const SizedBox(height: 12),
          FilledButton(onPressed: _pickName, child: Text(l10n.toolsNamePick)),
        ],
      );
}

/// Android DiceFace: krem yüz, altın çerçeve, çay rengi pipler.
class _DiceFace extends StatelessWidget {
  const _DiceFace({required this.value});
  final int value;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pips = switch (value) {
      1 => const [4],
      2 => const [0, 8],
      3 => const [0, 4, 8],
      4 => const [0, 2, 6, 8],
      5 => const [0, 2, 4, 6, 8],
      _ => const [0, 2, 3, 5, 6, 8],
    };
    return Semantics(
      container: true,
      label: l10n.toolsDiceValueFormat(value),
      child: Container(
        width: 56,
        height: 56,
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: BrandColors.cream,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: BrandColors.gold),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var row = 0; row < 3; row++)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var col = 0; col < 3; col++)
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: pips.contains(row * 3 + col)
                            ? BrandColors.tea
                            : Colors.transparent,
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
