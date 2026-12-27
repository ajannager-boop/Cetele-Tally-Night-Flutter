import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'settings.dart';

/// Ses/titreşim/wakelock (D5): ayar kapalıyken hiçbiri çalışmaz.
/// Testte platform çağrıları [debugOverride] ile yakalanır.
class FeedbackService {
  FeedbackService(this.settings);

  final AppSettings settings;

  static void Function(String kind)? debugOverride;

  Future<void> scoreSaved() async {
    if (settings.vibration) {
      if (debugOverride != null) {
        debugOverride!('vibration');
      } else {
        await HapticFeedback.mediumImpact();
      }
    }
    if (settings.sound) {
      if (debugOverride != null) {
        debugOverride!('sound');
      } else {
        await SystemSound.play(SystemSoundType.click);
      }
    }
  }

  Future<void> penaltyAdded() async {
    if (settings.vibration) {
      if (debugOverride != null) {
        debugOverride!('vibration');
      } else {
        await HapticFeedback.heavyImpact();
      }
    }
    if (settings.sound) {
      if (debugOverride != null) {
        debugOverride!('sound');
      } else {
        await SystemSound.play(SystemSoundType.alert);
      }
    }
  }

  Future<void> applyKeepScreenOn() async {
    if (debugOverride != null) {
      debugOverride!(settings.keepScreenOn ? 'wakelockOn' : 'wakelockOff');
      return;
    }
    if (settings.keepScreenOn) {
      await WakelockPlus.enable();
    } else {
      await WakelockPlus.disable();
    }
  }

  Future<void> releaseKeepScreenOn() async {
    if (debugOverride != null) {
      debugOverride!('wakelockOff');
      return;
    }
    await WakelockPlus.disable();
  }
}
