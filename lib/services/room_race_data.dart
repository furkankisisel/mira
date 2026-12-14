import '../features/social/domain/room_model.dart';
import '../features/social/presentation/widgets/room_today.dart';
import 'habit_widget_data.dart';

/// One room as the friends race widget reads it (RaceRoom in
/// FriendsRaceWidget.kt and .swift): who stands where on the mountain today.
///
/// [avatars] holds the files of the profile pictures by member.
Map<String, dynamic> roomRaceItem(
  Room room,
  RoomToday today,
  String? myUid,
  DateTime now, {
  Map<String, String> avatars = const {},
}) {
  return {
    'name': room.name,
    'emoji': room.emoji ?? '',
    'tasks': today.allHabits.length,
    // Number of tasks for today and the days after, for when the app stays
    // closed over midnight
    'due': [
      for (var i = 0; i < habitWidgetDaysAhead; i++)
        today.allHabits
            .where((h) => h.isScheduledForDate(
                DateTime(now.year, now.month, now.day + i)))
            .length,
    ],
    'members': [
      for (final s in today.scores)
        {
          'uid': s.uid,
          'name': s.displayName,
          'avatar': avatars[s.uid] ?? '',
          'me': s.uid == myUid,
          'done': s.completedHabitsCount,
          'points': s.totalPoints,
          'streak': s.maxStreak,
        },
    ],
  };
}
