import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_navigator.dart';
import '../../l10n/generated/app_localizations.dart';
import '../account/account_screen.dart';
import '../account/account_service.dart';
import 'home_screen.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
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
    // Google redirect dönüşünde kullanıcı hesap ekranına döner; ana ekran
    // altta kalır, geri tuşu oraya götürür.
    if (ref.read(pendingAccountReturnProvider)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        AppNavigator.pushUnique<void>(
            context, 'account', (_) => const AccountScreen());
      });
    }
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
    if (MediaQuery.disableAnimationsOf(context)) {
      // Animasyon kapalıysa bekletmeden ana ekrana geç.
      WidgetsBinding.instance.addPostFrameCallback((_) => _finish());
    }
    return Semantics(
      button: true,
      label: l10n.loadingMessage,
      child: ExcludeSemantics(
        child: GestureDetector(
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
                  final splashHeight =
                      kIsWeb ? splashWidth * (1560 / 720) : height;

                  return Center(
                    child: Image.asset(
                      'assets/images/cetele_loading.gif',
                      width: splashWidth,
                      height: splashHeight,
                      fit: kIsWeb ? BoxFit.fill : BoxFit.cover,
                      gaplessPlayback: true,
                      cacheWidth:
                          (splashWidth * MediaQuery.devicePixelRatioOf(context))
                              .round()
                              .clamp(1, 1440),
                    ),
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
