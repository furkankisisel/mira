import 'package:flutter_test/flutter_test.dart';
import 'package:mira/features/rhythm/domain/live_rhythm_model.dart';
import 'package:mira/features/rhythm/domain/live_rhythm_repository.dart';

void main() {
  test('time windows have hours even before the rhythm test', () {
    final repo = LiveRhythmRepository.instance;
    expect(repo.hasProfile, isFalse);
    final defaults = RhythmProfile.defaultProfile();
    expect(repo.rangeOf(RhythmWindow.focus).startHour,
        defaults.focusWindow.startHour);
    expect(repo.rangeOf(RhythmWindow.reflection).startHour,
        defaults.reflectionWindow.startHour);
  });
}
