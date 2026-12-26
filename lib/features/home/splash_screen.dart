import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/generated/app_localizations.dart';
import 'home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 3), _finish);
  }

  void _finish() {
    if (!mounted || _finished) return;
    setState(() => _finished = true);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) return const HomeScreen();

    final l10n = AppLocalizations.of(context)!;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _finish,
      child: Scaffold(
        backgroundColor: BrandColors.green,
        body: SizedBox.expand(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final height = constraints.maxHeight;
              final splashWidth = kIsWeb
                  ? (width < height * (720 / 1560)
                      ? width
                      : height * (720 / 1560))
                  : width;
              final splashHeight = kIsWeb ? splashWidth * (1560 / 720) : height;

              return Center(
                child: Image.asset(
                  'assets/images/cetele_loading.gif',
                  width: splashWidth,
                  height: splashHeight,
                  fit: kIsWeb ? BoxFit.fill : BoxFit.cover,
                  gaplessPlayback: true,
                  semanticLabel: l10n.loadingMessage,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
