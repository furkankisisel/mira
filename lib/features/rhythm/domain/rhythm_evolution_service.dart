import '../../habit/domain/habit_repository.dart';
import 'live_rhythm_model.dart';
import 'live_rhythm_repository.dart';

/// Moves the rhythm windows towards when habits are really done.
///
/// The learning itself lives in [LiveRhythmRepository.learn].
class RhythmEvolutionService {
  RhythmEvolutionService._();
  static final RhythmEvolutionService instance = RhythmEvolutionService._();

  Future<bool> runWeeklyEvolution({bool force = false}) =>
      LiveRhythmRepository.instance.learn(
        force: force,
        habitWindows: <String, RhythmWindow>{
          for (final h in HabitRepository.instance.habits)
            if (h.rhythmWindow != null) h.id: h.rhythmWindow!,
        },
      );
}
