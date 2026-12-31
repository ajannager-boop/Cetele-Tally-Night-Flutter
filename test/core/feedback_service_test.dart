import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cetele/core/settings/feedback_service.dart';
import 'package:cetele/core/settings/settings.dart';

AppSettings _settings({bool sound = true, bool vibration = true, bool keep = false}) =>
    AppSettings(
      locale: null,
      themeMode: ThemeMode.dark,
      language: 'system',
      theme: 'dark',
      sound: sound,
      vibration: vibration,
      keepScreenOn: keep,
    );

void main() {
  tearDown(() => FeedbackService.debugOverride = null);

  test('açık ayarlarda ses+titreşim+wakelock çalışır', () async {
    final calls = <String>[];
    FeedbackService.debugOverride = calls.add;
    final service = FeedbackService(_settings(keep: true));
    await service.scoreSaved();
    await service.penaltyAdded();
    await service.applyKeepScreenOn();
    expect(calls, [
      'vibration-save', 'sound-save', 'vibration-penalty', 'sound-penalty',
      'wakelockOn'
    ]);
  });

  test('kapalı ayarlarda hiçbiri çalışmaz', () async {
    final calls = <String>[];
    FeedbackService.debugOverride = calls.add;
    final service =
        FeedbackService(_settings(sound: false, vibration: false));
    await service.scoreSaved();
    await service.penaltyAdded();
    await service.applyKeepScreenOn();
    expect(calls, ['wakelockOff']);
  });
}
