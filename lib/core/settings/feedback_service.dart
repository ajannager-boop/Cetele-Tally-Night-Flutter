import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'settings.dart';

/// Ses/titreşim/wakelock (D5): ayar kapalıyken hiçbiri çalışmaz.
/// Testte platform çağrıları [debugOverride] ile yakalanır.
class FeedbackService {
  FeedbackService(this.settings);

  final AppSettings settings;

  static void Function(String kind)? debugOverride;

  Future<void> _play(String kind) async {
    // Geri bildirim hatası kayıt akışını asla bozamaz.
    try {
      if (settings.vibration) {
        if (debugOverride != null) {
          debugOverride!('vibration-$kind');
        } else {
          await (kind == 'save'
              ? HapticFeedback.mediumImpact()
              : HapticFeedback.heavyImpact());
        }
      }
      if (settings.sound) {
        if (debugOverride != null) {
          debugOverride!('sound-$kind');
        } else {
          await SystemSound.play(
              kind == 'save' ? SystemSoundType.click : SystemSoundType.alert);
        }
      }
    } catch (_) {}
  }

  Future<void> scoreSaved() => _play('save');
  Future<void> penaltyAdded() => _play('penalty');

  /// Android GameFeedbackKind.FINISH paritesi.
  Future<void> gameFinished() => _play('finish');

  /// Zamanlayıcı dolunca uyarı (ayarlara saygılı).
  Future<void> timerFinished() => _play('timer');

  Future<void> applyKeepScreenOn() async {
    if (debugOverride != null) {
      debugOverride!(settings.keepScreenOn ? 'wakelockOn' : 'wakelockOff');
      return;
    }
    try {
      if (settings.keepScreenOn) {
        await WakelockPlus.enable();
      } else {
        await WakelockPlus.disable();
      }
    } catch (_) {}
  }

  Future<void> releaseKeepScreenOn() async {
    if (debugOverride != null) {
      debugOverride!('wakelockOff');
      return;
    }
    try {
      await WakelockPlus.disable();
    } catch (_) {}
  }
}
