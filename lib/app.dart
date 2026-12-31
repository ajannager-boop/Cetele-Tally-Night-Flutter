import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/settings/feedback_service.dart';
import 'core/settings/settings.dart';
import 'core/sync/sync_service.dart';
import 'features/account/account_service.dart';
import 'features/sharing/sharing_service.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_navigator.dart';
import 'features/home/home_screen.dart';
import 'features/home/splash_screen.dart';
import 'l10n/generated/app_localizations.dart';

class CeteleApp extends ConsumerStatefulWidget {
  const CeteleApp({super.key, this.skipSplash = false});

  final bool skipSplash;

  @override
  ConsumerState<CeteleApp> createState() => _CeteleAppState();
}

class _CeteleAppState extends ConsumerState<CeteleApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FeedbackService(ref.read(appSettingsProvider)).applyKeepScreenOn();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Bağlantı dönüşü/öne gelme: bekleyen senkron kendiliğinden sürer.
    if (state == AppLifecycleState.resumed) {
      final uid = ref.read(accountUserProvider).value?.uid;
      if (uid != null) {
        runSync(ref, uid).then((_) {
          // Gönderimi doğrulanmamış aynalar (bitiş finali dahil)
          // yeniden denenir; senkron hatasında bile daha önce
          // paylaşılmış oyunun aynası iyileşir, needsChoice'da
          // yerel veri yabancı hesaba yazılmaz.
          if (ref.read(syncStateProvider).status != SyncStatus.needsChoice) {
            ref.read(sharingServiceProvider).refreshAllSharing(onlyDirty: true);
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);
    // Android MainActivity paritesi: ekranı açık tut tüm uygulamada,
    // ayar değişince anında uygulanır.
    ref.listen(appSettingsProvider, (previous, next) {
      if (previous?.keepScreenOn != next.keepScreenOn) {
        FeedbackService(next).applyKeepScreenOn();
      }
    });

    // Girişli kullanıcıda senkron arka planda bir kez çalışır (§3.1);
    // hesapsızda senkron katmanı hiç çalışmaz.
    ref.listen(accountUserProvider, (previous, next) {
      final uid = next.value?.uid;
      if (uid != null && previous?.value?.uid != uid) {
        runSync(ref, uid).then((_) {
          // Yalnız çözülmüş/başarılı senkron sonrası paylaşım tazelenir;
          // needsChoice durumunda yerel oyunlar paylaşılmaz. Senkron
          // hatasında bile daha önce paylaşılmış, gönderimi
          // doğrulanmamış aynalar (final dahil) yeniden denenir.
          final status = ref.read(syncStateProvider).status;
          if (status == SyncStatus.synced) {
            ref.read(sharingServiceProvider).refreshAllSharing();
          } else if (status != SyncStatus.needsChoice) {
            ref.read(sharingServiceProvider).refreshAllSharing(onlyDirty: true);
          }
        });
      }
    });

    return MaterialApp(
      title: 'Çetele - Tally Night',
      restorationScopeId: 'cetele-app',
      debugShowCheckedModeBanner: false,
      navigatorObservers: [appNavigationObserver],
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: settings.themeMode,
      locale: settings.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: const [Locale('tr'), Locale('en')],
      localeResolutionCallback: (locale, supported) {
        for (final candidate in supported) {
          if (candidate.languageCode == locale?.languageCode) {
            return candidate;
          }
        }
        // Sistem dili desteklenmiyorsa (örn. Hollandaca) varsayılan Türkçe;
        // şablon sırası yüzünden İngilizceye düşülmez.
        return const Locale('tr');
      },
      home: widget.skipSplash ? const HomeScreen() : const SplashScreen(),
    );
  }
}
