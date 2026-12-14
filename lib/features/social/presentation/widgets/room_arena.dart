import 'package:flutter/material.dart';

import '../../domain/room_score_model.dart';
import 'fun_nudge_sheet.dart';
import 'room_game_ui.dart';
import 'room_scene.dart';
import 'room_world.dart';

/// Today's ranking: the first three on a podium, then everyone in order.
class RoomArena extends StatelessWidget {
  const RoomArena({
    super.key,
    required this.roomId,
    required this.scores,
    required this.world,
    required this.myUid,
    required this.onMember,
  });

  final String roomId;
  final List<RoomMemberScore> scores;
  final RoomWorld world;
  final String? myUid;
  final ValueChanged<String> onMember;

  @override
  Widget build(BuildContext context) {
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    if (scores.isEmpty) return const SizedBox(height: 120);
    final me = scores.where((s) => s.uid == myUid).firstOrNull;
    final started = scores.first.totalPoints > 0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (started) ...[
            _Podium(
              scores: scores.take(3).toList(),
              world: world,
              myUid: myUid,
              onMember: onMember,
            ),
            const SizedBox(height: 16),
          ],
          Text(
            !started
                ? (isTr
                    ? 'Bugün henüz kimse puan toplamadı. İlk görev kürsüyü açar.'
                    : 'Nobody has scored yet today. The first task opens the podium.')
                : me == null || me.isLeader
                    ? (isTr ? 'Bugün zirvede sen varsın.' : 'You lead today.')
                    : me.pointsBehindPrevious == 0
                        ? (isTr
                            ? 'Bir üst sırayla berabersin. Bir görev seni öne geçirir.'
                            : 'You are level with the next place. One task puts you ahead.')
                        : (isTr
                            ? '${me.rank - 1}. sıraya ${me.pointsBehindPrevious} XP kaldı.'
                            : '${me.pointsBehindPrevious} XP to reach place ${me.rank - 1}.'),
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            isTr
                ? 'Görev 50 XP, her seri günü 12 XP, eksiksiz gün 35 XP.'
                : 'Task 50 XP, each streak day 12 XP, perfect day 35 XP.',
            style: theme.textTheme.bodySmall
                ?.copyWith(color: cs.onSurfaceVariant, fontSize: 12.5),
          ),
          const SizedBox(height: 14),
          GamePanel(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                for (final (i, s) in scores.indexed) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      indent: 64,
                      color: cs.onSurface.withValues(alpha: .07),
                    ),
                  _Row(
                    score: s,
                    isMe: s.uid == myUid,
                    isTr: isTr,
                    onTap: () => onMember(s.uid),
                    onNudge: () => showFunNudgeSheet(
                      context: context,
                      roomId: roomId,
                      targetUid: s.uid,
                      targetName: s.displayName,
                      targetAvatarUrl: s.avatarUrl,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Podium extends StatelessWidget {
  const _Podium({
    required this.scores,
    required this.world,
    required this.myUid,
    required this.onMember,
  });
  final List<RoomMemberScore> scores;
  final RoomWorld world;
  final String? myUid;
  final ValueChanged<String> onMember;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    Color tone(Color c) =>
        isDark ? Color.lerp(c, const Color(0xFF1A2230), .5)! : c;
    Widget place(int i, double height, Color face) {
      if (i >= scores.length) return const Expanded(child: SizedBox());
      final s = scores[i];
      final first = i == 0;
      return Expanded(
        child: GestureDetector(
          onTap: () => onMember(s.uid),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (first)
                CustomPaint(
                    size: const Size(26, 16),
                    painter: _CrownPainter(world.accent)),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: s.uid == myUid ? world.accent : Colors.white,
                ),
                child: RoomAvatar(
                  uid: s.uid,
                  name: s.displayName,
                  url: s.avatarUrl,
                  size: first ? 54 : 44,
                  isMe: s.uid == myUid,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                height: height,
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(6, 10, 6, 0),
                decoration: BoxDecoration(
                  color: tone(face),
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(14)),
                ),
                child: Column(
                  children: [
                    Text(
                      s.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '${s.totalPoints} XP',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    Color deep(double t) => Color.lerp(world.mountainShade, Colors.black, t)!;
    return Container(
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [tone(world.skyTop), tone(world.skyBottom)],
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          place(1, 74, deep(.26)),
          const SizedBox(width: 6),
          place(0, 104, deep(.36)),
          const SizedBox(width: 6),
          place(2, 58, deep(.18)),
        ],
      ),
    );
  }
}

class _CrownPainter extends CustomPainter {
  const _CrownPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawPath(
      Path()
        ..moveTo(0, h * .2)
        ..lineTo(w * .26, h * .55)
        ..lineTo(w * .5, 0)
        ..lineTo(w * .74, h * .55)
        ..lineTo(w, h * .2)
        ..lineTo(w * .9, h)
        ..lineTo(w * .1, h)
        ..close(),
      Paint()
        ..color = color
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_CrownPainter old) => old.color != color;
}

class _Row extends StatelessWidget {
  const _Row({
    required this.score,
    required this.isMe,
    required this.isTr,
    required this.onTap,
    required this.onNudge,
  });
  final RoomMemberScore score;
  final bool isMe;
  final bool isTr;
  final VoidCallback onTap;
  final VoidCallback onNudge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final facts = [
      '${score.completedHabitsCount}/${score.totalHabitsCount} ${isTr ? 'görev' : 'tasks'}',
      if (score.maxStreak > 0)
        isTr ? '${score.maxStreak} gün seri' : '${score.maxStreak} day streak',
    ].join(', ');
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
        child: Row(
          children: [
            SizedBox(
              width: 24,
              child: Text(
                '${score.rank}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: 4),
            RoomAvatar(
              uid: score.uid,
              name: score.displayName,
              url: score.avatarUrl,
              size: 38,
              isMe: isMe,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isMe
                        ? '${score.displayName} (${isTr ? 'sen' : 'you'})'
                        : score.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontSize: 15,
                      fontWeight: isMe ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                  Text(
                    facts,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: cs.onSurfaceVariant, fontSize: 12.5),
                  ),
                ],
              ),
            ),
            Text(
              '${score.totalPoints} XP',
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            if (isMe)
              const SizedBox(width: 12)
            else
              TextButton(
                onPressed: onNudge,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  textStyle: theme.textTheme.labelLarge
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                child: Text(isTr ? 'Dürt' : 'Nudge'),
              ),
          ],
        ),
      ),
    );
  }
}
