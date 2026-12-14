import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../profile/profile_repository.dart';
import '../../domain/room_member_model.dart';
import 'room_today.dart';
import 'room_world.dart';

/// A member's picture, or their initial on a colour of their own.
class RoomAvatar extends StatelessWidget {
  const RoomAvatar({
    super.key,
    required this.uid,
    required this.name,
    required this.size,
    this.url,
    this.isMe = false,
  });

  final String uid;
  final String name;
  final String? url;
  final double size;
  final bool isMe;

  static const _colors = [
    Color(0xFFE3A58D),
    Color(0xFFE5C57A),
    Color(0xFFA6C296),
    Color(0xFF95BCC6),
    Color(0xFFB7A6CB),
    Color(0xFFD79FAE),
  ];

  @override
  Widget build(BuildContext context) {
    ImageProvider? image;
    if (isMe) {
      final path = ProfileRepository.instance.avatarPath;
      if (path != null && path.isNotEmpty) image = FileImage(File(path));
    }
    if (image == null && url != null && url!.isNotEmpty) {
      image = NetworkImage(url!);
    }
    final color =
        _colors[uid.codeUnits.fold(0, (a, b) => a + b) % _colors.length];
    final initial = Center(
      child: Text(
        name.isEmpty ? '?' : name.characters.first.toUpperCase(),
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          fontSize: size * .44,
          height: 1,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF3A332C),
        ),
      ),
    );
    return SizedBox.square(
      dimension: size,
      child: ClipOval(
        child: ColoredBox(
          color: color,
          child: image == null
              ? initial
              : Image(
                  image: image,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => initial,
                ),
        ),
      ),
    );
  }
}

/// The room as an expedition: each member climbs as their habits of the day
/// get done, and the flag rises with the whole team.
class RoomScene extends StatefulWidget {
  const RoomScene({
    super.key,
    required this.world,
    required this.today,
    required this.myUid,
    this.avatarSize = 36,
    this.alive = true,
    this.onMember,
  });

  final RoomWorld world;
  final RoomToday today;
  final String? myUid;
  final double avatarSize;

  /// Clouds and flag move. Off in lists, where many scenes share the screen.
  final bool alive;
  final ValueChanged<RoomMember>? onMember;

  static const maxClimbers = 6;

  /// Distances along a trail of [length] for progress values sorted from high
  /// to low. Members at the same height queue up behind each other.
  static List<double> place(List<double> progress, double length, double gap) {
    const camp = .3; // the flat stretch before the climb starts
    final out = <double>[];
    for (final p in progress) {
      final own = length * (camp + (1 - camp) * p);
      out.add(out.isEmpty ? own : math.min(own, out.last - gap));
    }
    return out;
  }

  @override
  State<RoomScene> createState() => _RoomSceneState();
}

class _RoomSceneState extends State<RoomScene>
    with SingleTickerProviderStateMixin {
  late final _wind = AnimationController(
      vsync: this, duration: const Duration(seconds: 40));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final move = widget.alive && !MediaQuery.disableAnimationsOf(context);
    if (move && !_wind.isAnimating) _wind.repeat();
    if (!move) _wind.stop();
  }

  @override
  void dispose() {
    _wind.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final today = widget.today;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final still = MediaQuery.disableAnimationsOf(context);

    // Show yourself even in a big room; the others by how far they got.
    final sorted = [...today.members]..sort((a, b) {
        final p = today.progressOf(b.uid).compareTo(today.progressOf(a.uid));
        return p != 0 ? p : a.joinedAt.compareTo(b.joinedAt);
      });
    final me = sorted.where((m) => m.uid == widget.myUid).firstOrNull;
    final shown = sorted.take(RoomScene.maxClimbers).toList();
    if (me != null && !shown.contains(me)) shown.last = me;
    final hidden = sorted.length - shown.length;
    final size = widget.avatarSize;

    return LayoutBuilder(
      builder: (context, box) {
        final trail = RoomTrail(box.biggest);
        final spots = RoomScene.place(
          [for (final m in shown) today.progressOf(m.uid)],
          trail.length,
          size * .86,
        );
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: today.teamProgress),
                  duration: Duration(milliseconds: still ? 0 : 900),
                  curve: Curves.easeInOutCubic,
                  builder: (_, flag, __) => CustomPaint(
                    painter: RoomWorldPainter(
                      world: widget.world,
                      flag: flag,
                      isDark: isDark,
                      wind: widget.alive ? _wind : null,
                    ),
                  ),
                ),
              ),
            ),
            // Last in line first, so the leader stands in front.
            for (var i = shown.length - 1; i >= 0; i--)
              TweenAnimationBuilder<double>(
                key: ValueKey(shown[i].uid),
                tween: Tween(end: spots[i]),
                duration: Duration(milliseconds: still ? 0 : 1100),
                curve: Curves.easeInOutCubic,
                builder: (context, d, child) {
                  final p = trail.at(d);
                  // Small steps while walking, none when standing.
                  final walking = (d - spots[i]).abs() > .5;
                  final hop = walking ? (math.sin(d * .35)).abs() * 4 : 0.0;
                  return Positioned(
                    left: p.dx - size / 2 - 4,
                    top: p.dy - size * 1.02 - 4 - hop,
                    child: child!,
                  );
                },
                child: _Climber(
                  member: shown[i],
                  size: size,
                  isMe: shown[i].uid == widget.myUid,
                  finished: today.progressOf(shown[i].uid) >= 1,
                  accent: widget.world.accent,
                  onTap: widget.onMember == null
                      ? null
                      : () => widget.onMember!(shown[i]),
                ),
              ),
            if (hidden > 0)
              Positioned(
                right: 12,
                top: 12,
                child: _Tag('+$hidden'),
              ),
          ],
        );
      },
    );
  }
}

class _Climber extends StatelessWidget {
  const _Climber({
    required this.member,
    required this.size,
    required this.isMe,
    required this.finished,
    required this.accent,
    required this.onTap,
  });

  final RoomMember member;
  final double size;
  final bool isMe;
  final bool finished;
  final Color accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ring = math.max(2.0, size * .075);
    return Semantics(
      button: onTap != null,
      label: member.displayName,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Container(
            width: size,
            height: size,
            padding: EdgeInsets.all(ring),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isMe ? accent : Colors.white,
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33201C18),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: RoomAvatar(
              uid: member.uid,
              name: member.displayName,
              url: member.avatarUrl,
              size: size - ring * 2,
              isMe: isMe,
            ),
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .85),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFF3A332C),
          ),
        ),
      );
}
