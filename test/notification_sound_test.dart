import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mira/features/notifications/data/notification_settings_repository.dart';
import 'package:mira/features/notifications/data/notification_sound.dart';
import 'package:mira/features/notifications/presentation/notification_settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final repo = NotificationSettingsRepository.instance;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await repo.initialize();
  });

  test('every kind starts with a Mira sound and keeps a choice', () async {
    for (final kind in NotificationKind.values) {
      expect(repo.soundOf(kind).file, isNotNull);
    }
    await repo.setSoundOf(NotificationKind.habit, NotificationSound.phone);
    await repo.initialize();
    expect(repo.soundOf(NotificationKind.habit), NotificationSound.phone);
    expect(repo.soundOf(NotificationKind.timer), NotificationSound.bowl);
  });

  test('sound and vibration switches change the channel', () async {
    final loud = repo.channelIdOf(NotificationKind.habit);
    await repo.setSound(false);
    final silent = repo.channelIdOf(NotificationKind.habit);
    await repo.setVibration(false);
    expect({loud, silent, repo.channelIdOf(NotificationKind.habit)},
        hasLength(3));
  });

  test('sound files and the fallback push channel exist', () {
    final ios = File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync();
    for (final file in NotificationSound.values.map((s) => s.file).nonNulls) {
      expect(File('android/app/src/main/res/raw/$file.ogg').existsSync(), true);
      expect(File('ios/Runner/Sounds/$file.wav').existsSync(), true);
      expect(ios, contains('$file.wav in Resources'));
    }
    expect(
      File('android/app/src/main/AndroidManifest.xml').readAsStringSync(),
      contains('"${repo.channelIdOf(NotificationKind.social)}"'),
    );
  });

  testWidgets('tapping a sound plays and selects it', (tester) async {
    final played = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('com.koralabs.mira/sound_preview'),
      (call) async {
        if (call.method == 'play') played.add(call.arguments);
        return null;
      },
    );
    NotificationSound? chosen;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: NotificationSoundSheet(
          title: 'Habit sound',
          selected: NotificationSound.kalimba,
          onSelected: (sound) => chosen = sound,
        ),
      ),
    ));
    await tester.tap(find.text('Water drops'));
    await tester.pump();
    expect(chosen, NotificationSound.drops);
    expect(played, ['mira_drops']);
  });
}
