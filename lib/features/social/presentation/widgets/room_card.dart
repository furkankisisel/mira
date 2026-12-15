import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/room_model.dart';
import 'room_game_ui.dart';
import 'room_scene.dart';
import 'room_today.dart';
import 'room_world.dart';

/// What the team and you still have to do today, in one sentence.
String roomStatus(RoomToday today, String? myUid, bool isTr) {
  if (today.loading) return '';
  if (today.allHabits.isEmpty) {
    return isTr ? 'İlk görev eklenince yol açılır' : 'Add a task to open the trail';
  }
  if (today.habits.isEmpty) {
    return isTr ? 'Bugün dinlenme günü' : 'Rest day today';
  }
  if (today.teamFinished) {
    return isTr ? 'Ekip zirvede, bayrak dikildi' : 'The team made the summit';
  }
  final left = today.leftFor(myUid);
  if (left <= 0) {
    return isTr ? 'Sen bitirdin, ekip yolda' : 'You are done, the team is on its way';
  }
  return isTr
      ? 'Zirveye $left görevin kaldı'
      : '$left ${left == 1 ? 'task' : 'tasks'} to your summit';
}

/// One room in the list: its live scene and today's team progress.
class RoomCard extends StatelessWidget {
  const RoomCard({
    super.key,
    required this.room,
    required this.today,
    required this.myUid,
    required this.onTap,
  });

  final Room room;
  final RoomToday today;
  final String? myUid;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final world = RoomWorld.at(context);
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: GamePanel(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 148,
                child: RoomScene(
                  world: world,
                  today: today,
                  myUid: myUid,
                  avatarSize: 30,
                  alive: false,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (room.emoji != null) ...[
                          Text(room.emoji!,
                              style: const TextStyle(fontSize: 20)),
                          const SizedBox(width: 8),
                        ],
                        Expanded(
                          child: Text(
                            room.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -.3,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          AppLocalizations.of(context)
                              .memberCountText(room.memberCount),
                          style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 13, color: cs.onSurfaceVariant),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TeamProgress(
                      today: today,
                      color: world.accent,
                      label: roomStatus(today, myUid, isTr),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A sentence, the team count and the bar below both.
class TeamProgress extends StatelessWidget {
  const TeamProgress({
    super.key,
    required this.today,
    required this.color,
    required this.label,
  });
  final RoomToday today;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            if (today.teamGoal > 0)
              Text(
                '${today.teamDone}/${today.teamGoal}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: cs.onSurfaceVariant,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        GameBar(value: today.teamProgress, color: color),
      ],
    );
  }
}

/// A still scene above a message, for the states without a room.
class RoomMessage extends StatelessWidget {
  const RoomMessage({
    super.key,
    required this.title,
    required this.message,
    required this.actions,
    this.world = RoomWorld.forest,
  });
  final String title;
  final String message;
  final List<Widget> actions;
  final RoomWorld world;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: SizedBox(
                  height: 210,
                  child: RoomScene(
                    world: world,
                    today: RoomToday.empty,
                    myUid: null,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                title,
                style: theme.textTheme.headlineSmall?.copyWith(
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -.4),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant, height: 1.4),
              ),
              const SizedBox(height: 24),
              for (final (i, a) in actions.indexed) ...[
                if (i > 0) const SizedBox(height: 10),
                a,
              ],
            ],
          ),
        ),
      ),
    );
  }
}
