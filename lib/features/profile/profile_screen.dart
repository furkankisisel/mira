import 'dart:io' as io;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../design_system/theme/theme_tint.dart';
import '../../design_system/nature/landscape.dart';
import '../../design_system/nature/nature.dart';
import '../../design_system/nature/nature_form.dart';
import '../../design_system/nature/nature_page.dart';
import '../../design_system/nature/nature_sheet.dart';
import '../../l10n/app_localizations.dart';
import '../gamification/gamification_repository.dart';
import '../knitting/knitting_repository.dart';
import '../knitting/presentation/knitting_screen.dart';
import '../habit/domain/habit_model.dart';
import '../habit/domain/habit_repository.dart';
import '../habit/presentation/habit_analysis_screen.dart';
import '../rhythm/presentation/widgets/sky_painter.dart';
import 'profile_repository.dart';
import 'widgets/badge_branch.dart';

/// Who you are in the app: a wood that gets one more tree with every level,
/// what you did this week and what has flowered so far.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.onOpenSettings});

  /// Null when the profile was opened from the settings.
  final VoidCallback? onOpenSettings;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _profile = ProfileRepository.instance;
  final _game = GamificationRepository.instance;
  final _habits = HabitRepository.instance;
  late final _sources = Listenable.merge([_profile, _game, _habits]);
  bool _allHabits = false;

  bool get _isTr => Localizations.localeOf(context).languageCode == 'tr';

  @override
  void initState() {
    super.initState();
    _profile.initialize();
    _game.initialize();
    _habits.initialize();
    KnittingRepository.instance.initialize();
  }

  ImageProvider? get _avatar {
    final path = _profile.avatarPath ?? '', url = _profile.avatarUrl ?? '';
    if (path.isNotEmpty) return FileImage(io.File(path));
    return url.isNotEmpty ? NetworkImage(url) : null;
  }

  Widget _face(double radius) {
    final p = NaturePalette(context);
    final avatar = _avatar;
    return CircleAvatar(
      radius: radius,
      backgroundColor: p.card,
      backgroundImage: avatar,
      child: avatar == null
          ? Icon(Icons.person_rounded, size: radius, color: p.text(p.accent))
          : null,
    );
  }

  Future<void> _pickAvatar() async {
    try {
      final picked = await ImagePicker().pickImage(
          source: ImageSource.gallery, maxWidth: 1024, imageQuality: 85);
      if (picked != null) await _profile.setAvatarPath(picked.path);
    } on PlatformException {
      // Without access to the photos the old picture stays.
    }
  }

  Future<void> _edit() async {
    final l10n = AppLocalizations.of(context);
    final p = NaturePalette(context);
    final name = TextEditingController(text: _profile.name);
    final saved = await showNatureSheet<String>(
      context,
      title: _isTr ? 'Profilin' : 'Your profile',
      builder: (context, setState) => Column(
        children: [
          Semantics(
            button: true,
            child: GestureDetector(
              onTap: () async {
                await _pickAvatar();
                if (context.mounted) setState(() {});
              },
              child: Column(
                children: [
                  _face(48),
                  const SizedBox(height: 10),
                  Text(
                    _isTr ? 'Fotoğrafı değiştir' : 'Change photo',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: p.text(p.accent)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          LineField(
            controller: name,
            hint: l10n.enterYourName,
            color: p.accent,
            large: true,
            maxLength: 40,
          ),
        ],
      ),
      action: l10n.save,
      onAction: () => name.text.trim(),
    );
    if (saved != null) await _profile.setName(saved);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: _sources,
        builder: (context, _) => _build(context),
      );

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = NaturePalette(context);
    final now = DateTime.now();
    final hour = p.dark ? 22.5 : (now.hour + now.minute / 60).clamp(7.5, 18.0);
    final tone = SkyTone.of(context, hour);
    final habits = _habits.habits;
    final badges = _game.allBadges(l10n);
    final branches = <String, List<BadgeDef>>{};
    for (final badge in badges) {
      (branches[badge.category] ??= []).add(badge);
    }
    final colors = [p.accent, p.sun, p.clay, p.water];

    return Scaffold(
      body: ScenePage(
        sky: tone.top,
        darkSky: tone.isDark,
        children: [
          _wood(l10n, tone, hour),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _figure(p, _game.activeDays,
                        _isTr ? 'aktif gün' : 'active days'),
                    _figure(p, _game.totalHabitCompletions,
                        _isTr ? 'tamamlanan' : 'completed'),
                    _figure(p, _game.unlockedBadges.length,
                        _isTr ? 'rozet' : 'badges'),
                  ],
                ),
                if (habits.isNotEmpty)
                  FormSection(
                    title: _isTr ? 'Son yedi gün' : 'The last seven days',
                    child: _week(p, l10n, habits),
                  ),
                FormSection(
                  title: _isTr ? 'Örgü sepetin' : 'Your knitting basket',
                  child: const KnittingShelf(),
                ),
                FormSection(
                  title: _isTr ? 'Rozetlerin' : 'Your badges',
                  detail: _isTr
                      ? 'Hedefe ulaştıkça dallar çiçek açar.'
                      : 'The branches flower as you reach your goals.',
                  child: Column(
                    children: [
                      for (final (i, branch) in branches.entries.indexed)
                        BadgeBranch(
                          title: branch.key,
                          badges: branch.value,
                          color: colors[i % colors.length],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _figure(NaturePalette p, int value, String label) => Expanded(
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                NumberFormat.decimalPattern(
                        Localizations.localeOf(context).toString())
                    .format(value),
                style: TextStyle(
                  fontSize: 30,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -1,
                  color: p.ink,
                ),
              ),
            ),
            Text(label, textAlign: TextAlign.center, style: FormText.detail(p)),
          ],
        ),
      );

  /// One tree per level, and the one that is growing in the middle.
  Widget _wood(AppLocalizations l10n, SkyTone tone, double hour) {
    final done = (_game.xpIntoLevel / _game.xpPerLevel).clamp(0.0, 1.0);
    final name = _profile.name.trim();
    return ClipPath(
      clipper: const ShoreClipper(),
      child: RepaintBoundary(
        child: NatureClock(
          builder: (context, wind) => CustomPaint(
            painter: _WoodPainter(
                hour: hour,
                seed: ThemeTint.of(context),
                level: _game.level,
                grown: done,
                wind: wind),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 212),
              child: Column(
                children: [
                  SceneBar(
                    ink: tone.ink,
                    action: widget.onOpenSettings == null
                        ? null
                        : IconButton(
                            tooltip: l10n.settings,
                            onPressed: widget.onOpenSettings,
                            icon: const Icon(Icons.settings_outlined),
                          ),
                  ),
                  Semantics(
                    button: true,
                    label: _isTr ? 'Profili düzenle' : 'Edit profile',
                    child: InkWell(
                      borderRadius: BorderRadius.circular(28),
                      onTap: _edit,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Column(
                          children: [
                            _face(44),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // As wide as the pencil, so the name is in the
                                // middle.
                                const SizedBox(width: 26),
                                Flexible(
                                  child: Text(
                                    name.isEmpty
                                        ? (_isTr
                                            ? 'Adını yaz'
                                            : 'Add your name')
                                        : name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 29,
                                      height: 1.2,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: -.9,
                                      color: tone.ink,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(Icons.edit_outlined,
                                    size: 18,
                                    color: tone.ink.withValues(alpha: .7)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Text(
                      _isTr
                          ? 'Seviye ${_game.level}, yeni ağaca ${_game.xpToNextLevel} XP kaldı'
                          : 'Level ${_game.level}, ${_game.xpToNextLevel} XP to the next tree',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 16, height: 1.35, color: tone.ink),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _week(NaturePalette p, AppLocalizations l10n, List<Habit> habits) {
    final locale = Localizations.localeOf(context).toString();
    final today = DateUtils.dateOnly(DateTime.now());
    final days = [
      for (var i = 6; i >= 0; i--)
        DateTime(today.year, today.month, today.day - i)
    ];
    final shown = _allHabits ? habits : habits.take(5).toList();
    const cell = 22.0;
    bool done(Habit habit, DateTime day) => day == today
        ? habit.isCompleted
        : HabitRepository.evaluateCompletionFromLog(
            habit, DateFormat('yyyy-MM-dd', 'en').format(day));

    return Material(
      color: p.card,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 14, 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                for (final day in days)
                  SizedBox(
                    width: cell,
                    child: Text(
                      DateFormat.E(locale).format(day).characters.first,
                      textAlign: TextAlign.center,
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight:
                            day == today ? FontWeight.w700 : FontWeight.w500,
                        color: day == today ? p.ink : p.muted,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          for (final habit in shown)
            InkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => HabitAnalysisScreen(
                    habitTitle: habit.title,
                    habitDescription: habit.description,
                    habitIcon: habit.icon,
                    habitColor: habit.color,
                    currentStreak: habit.currentStreak,
                    targetCount: habit.targetCount,
                    unit: habit.unit,
                    habitId: habit.id,
                  ),
                ),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 50),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 14, 6),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 28,
                        child: (habit.emoji ?? '').isNotEmpty
                            ? Text(habit.emoji!,
                                textScaler: TextScaler.noScaling,
                                style: const TextStyle(fontSize: 20))
                            : Icon(habit.icon, size: 21, color: p.ink),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          habit.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: FormText.option(p).copyWith(fontSize: 16),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Semantics(
                        label:
                            '${days.where((day) => done(habit, day)).length} / 7',
                        child: Row(
                          children: [
                            for (final day in days)
                              SizedBox(
                                width: cell,
                                child: Center(
                                  child: Container(
                                    width: 14,
                                    height: 14,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color:
                                          done(habit, day) ? p.accent : p.empty,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (shown.length < habits.length)
            TextButton(
              onPressed: () => setState(() => _allHabits = true),
              style:
                  TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              child: Text(
                _isTr
                    ? '${habits.length - shown.length} alışkanlık daha'
                    : '${habits.length - shown.length} more habits',
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: p.text(p.accent)),
              ),
            )
          else
            const SizedBox(height: 10),
        ],
      ),
    );
  }
}

class _WoodPainter extends CustomPainter {
  _WoodPainter({
    required this.hour,
    required this.seed,
    required this.level,
    required this.grown,
    required this.wind,
  }) : super(repaint: wind);
  final Color seed;
  final double hour;
  final int level;
  final double grown;
  final Animation<double> wind;

  /// Where the trees of the finished levels stand, in the order they come, and
  /// how large they are next to the one in the middle.
  static const _places = [
    (.2, .82), (.8, .88), (.06, .66), (.93, .68), (.34, .62), (.66, .66), //
    (.13, .5), (.865, .48), (.27, .46), (.73, .48), (.01, .42), (.985, .46),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    // A grown tree just fits below the text.
    final full = 112 / (49 * size.shortestSide / 216);
    paintLandscape(
      canvas,
      Offset.zero & size,
      hour: hour,
      seed: seed,
      sun: .9,
      arch: .2,
      grown: .12 + .88 * grown,
      wind: wind.value,
      treeSize: full,
      horizonAt: 1 - 96 / size.height,
      more: [
        // The small ones stand furthest back.
        for (final (at, scale) in _places.take(level - 1).toList().reversed)
          (at, 1, scale * full),
      ],
    );
  }

  @override
  bool shouldRepaint(_WoodPainter old) =>
      old.hour != hour ||
      old.grown != grown ||
      old.level != level ||
      old.seed != seed;
}
