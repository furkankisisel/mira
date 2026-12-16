import 'package:flutter_test/flutter_test.dart';
import 'package:mira/features/rhythm/domain/live_rhythm_model.dart';
import 'package:mira/features/rhythm/domain/live_rhythm_repository.dart';
import 'package:mira/features/vision/presentation/vision_share.dart';

void main() {
  test('a board made in December is for the next year', () {
    expect(boardYear(DateTime(2026, 12, 16)), 2027);
    expect(boardYear(DateTime(2027, 3, 1)), 2027);
  });

  test('a shared board carries the year and the #mira tag', () {
    expect(shareText(isTr: true, year: 2027),
        '2027 vizyon panom ✨ #visionboard #2027 #mira2027');
    expect(shareText(isTr: false, year: 2027),
        'My 2027 vision board ✨ #visionboard #2027 #mira2027');
  });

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
