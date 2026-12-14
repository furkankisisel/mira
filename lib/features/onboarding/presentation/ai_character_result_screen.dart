import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../l10n/app_localizations.dart';
import '../../habit/domain/ai_habit_dto.dart';
import '../../habit/domain/habit_model.dart';
import '../../habit/domain/habit_repository.dart';
import '../../vision/domain/ai_vision_dto.dart';
import '../domain/personality_report.dart';
import 'onboarding_art.dart';
import 'onboarding_landscape.dart';
import 'onboarding_story_widgets.dart';
import 'personality_flower.dart';

/// The result of the personality test in three scenes, one thought in each:
/// who you are, your five sides, and a first habit to start with.
class AiCharacterResultScreen extends StatefulWidget {
  final AiVisionDto result;
  final PersonalityReport report;

  const AiCharacterResultScreen({
    super.key,
    required this.result,
    required this.report,
  });

  @override
  State<AiCharacterResultScreen> createState() =>
      _AiCharacterResultScreenState();
}

class _AiCharacterResultScreenState extends State<AiCharacterResultScreen> {
  late final Set<int> _selectedHabitIndices;
  bool _isAdding = false;
  PersonalitySide? _openSide;
  final _pages = PageController();
  int _page = 0;

  /// How far each scene is scrolled, so that the hills scroll along.
  final _scrolled = ValueNotifier<List<double>>(const [0, 0, 0]);
  final _addedHabitIndices = <int>{};
  final _preparedHabits = <int, Habit>{};

  @override
  void initState() {
    super.initState();
    // A small start is more manageable than adopting the entire plan at once.
    _selectedHabitIndices = widget.result.habits.isEmpty ? <int>{} : {0};
  }

  @override
  void dispose() {
    _pages.dispose();
    _scrolled.dispose();
    super.dispose();
  }

  bool get _hasHabits => widget.result.habits.isNotEmpty;
  int get _pageCount => _hasHabits ? 3 : 2;

  OnboardingArt get _art => switch (widget.report.leading.firstOrNull) {
        PersonalitySide.curiosity => OnboardingArt.balloon,
        PersonalitySide.structure => OnboardingArt.pots,
        PersonalitySide.people => OnboardingArt.campfire,
        PersonalitySide.cooperation => OnboardingArt.rowing,
        PersonalitySide.calm => OnboardingArt.pond,
        null => OnboardingArt.sunrise,
      };

  Future<void> _addSelectedHabits() async {
    if (_isAdding) return;
    if (_selectedHabitIndices.isEmpty) {
      _navigateToHome();
      return;
    }

    setState(() => _isAdding = true);

    try {
      final repository = HabitRepository.instance;
      await repository.initialize();

      for (final index in _selectedHabitIndices) {
        if (_addedHabitIndices.contains(index)) continue;
        if (index < widget.result.habits.length) {
          final aiHabit = widget.result.habits[index];
          final habit = _preparedHabits.putIfAbsent(index, () {
            final item = aiHabit.toHabit();
            item.description = aiHabit.description.trim();
            return item;
          });
          if (repository.habits.any((existing) => existing.id == habit.id)) {
            await repository.updateHabit(habit);
          } else {
            await repository.addHabit(habit);
          }
          _addedHabitIndices.add(index);
        }
      }

      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.habitAddSuccess(_selectedHabitIndices.length)),
            duration: const Duration(seconds: 2),
          ),
        );
        _navigateToHome();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).onboardingPlanSaveError),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isAdding = false);
    }
  }

  void _navigateToHome() {
    Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
  }

  void _toggle(int index) {
    HapticFeedback.selectionClick();
    setState(() => _selectedHabitIndices.contains(index)
        ? _selectedHabitIndices.remove(index)
        : _selectedHabitIndices.add(index));
  }

  void _turnTo(int page) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(page);
    } else {
      _pages.animateToPage(page,
          duration: const Duration(milliseconds: 520),
          curve: Curves.easeInOutCubic);
    }
  }

  void _openRoadmap(SideColors colors) => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        backgroundColor: colors.palette.background,
        constraints: const BoxConstraints(maxWidth: 520),
        builder: (_) => _Roadmap(steps: widget.result.tasks, colors: colors),
      );

  @override
  Widget build(BuildContext context) {
    final palette = OnboardingPalette(context);
    final colors = SideColors(palette, widget.report.leading.firstOrNull);
    final l10n = AppLocalizations.of(context);
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final count = _selectedHabitIndices.length;
    final lastPage = _page == _pageCount - 1;

    final label = switch (_page) {
      0 => isTr ? 'Beş yanını gör' : 'See your five sides',
      1 when _hasHabits =>
        isTr ? 'İlk alışkanlığıma geç' : 'On to my first habit',
      _ when count == 0 => l10n.skipOnboarding,
      _ when count == 1 =>
        isTr ? 'Bu alışkanlıkla başla' : 'Start with this habit',
      _ => isTr ? '$count alışkanlıkla başla' : 'Start with $count habits',
    };

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: palette.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: PopScope(
        canPop: _page == 0 && !_isAdding,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop && !_isAdding) _turnTo(_page - 1);
        },
        child: Scaffold(
          backgroundColor: palette.background,
          body: Column(
            children: [
              Expanded(
                child: LayoutBuilder(builder: (context, box) {
                  final top = MediaQuery.paddingOf(context).top;
                  final room = box.maxHeight - top;
                  // Where the near hill of each scene begins.
                  final horizons = [
                    top + (room * .63).clamp(250.0, 520.0),
                    top + (room * .57).clamp(320.0, 440.0),
                    top + 142.0,
                  ];
                  return Stack(
                    children: [
                      AnimatedBuilder(
                        animation: Listenable.merge([_pages, _scrolled]),
                        builder: (context, _) {
                          final at = (_pages.hasClients &&
                                      _pages.position.haveDimensions
                                  ? _pages.page ?? 0.0
                                  : _page.toDouble())
                              .clamp(0.0, 2.0);
                          final from = at.floor().clamp(0, 1);
                          double between(List<double> of) =>
                              of[from] +
                              (of[from + 1] - of[from]) * (at - from);
                          return HillBackdrop(
                            colors: colors,
                            phase: at,
                            height:
                                between(horizons) - between(_scrolled.value),
                          );
                        },
                      ),
                      PageView(
                        controller: _pages,
                        onPageChanged: (page) => setState(() => _page = page),
                        children: [
                          _scene(0, _who(palette, colors, horizons[0], top)),
                          _scene(1, _flower(palette, horizons[1], top, isTr)),
                          if (_hasHabits)
                            _scene(2,
                                _start(palette, colors, horizons[2], top, isTr)),
                        ],
                      ),
                    ],
                  );
                }),
              ),
              SafeArea(
                top: false,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 10, 24, 16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _Dots(
                            count: _pageCount, at: _page, color: colors.strong),
                        const SizedBox(height: 16),
                        OnboardingAction(
                          busy: _isAdding,
                          label: label,
                          onPressed: lastPage
                              ? (_hasHabits
                                  ? _addSelectedHabits
                                  : _navigateToHome)
                              : () => _turnTo(_page + 1),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _scene(int index, Widget child) => _KeepAlive(
        child: NotificationListener<ScrollUpdateNotification>(
          onNotification: (notification) {
            if (notification.metrics.axis == Axis.vertical) {
              _scrolled.value = [
                for (final (i, v) in _scrolled.value.indexed)
                  i == index ? notification.metrics.pixels : v
              ];
            }
            return false;
          },
          child: ListView(
            primary: false,
            padding: const EdgeInsets.only(bottom: 16),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      );

  TextStyle _title(OnboardingPalette palette, double size) => TextStyle(
      fontSize: size,
      height: 1.12,
      letterSpacing: -size * .025,
      fontWeight: FontWeight.w600,
      color: palette.ink);

  /// The first scene: who you are, in a picture, a name and two sentences.
  Widget _who(OnboardingPalette palette, SideColors colors, double horizon,
          double top) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: top + 20),
          _Appear(
            child: OnboardingScene(
                art: _art, height: horizon - top - 34, disc: colors.disc),
          ),
          const SizedBox(height: 30),
          _Appear(
            delay: 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                children: [
                  Text(widget.result.title,
                      textAlign: TextAlign.center, style: _title(palette, 34)),
                  const SizedBox(height: 14),
                  Text(widget.result.description,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 16.5, height: 1.5, color: palette.ink)),
                ],
              ),
            ),
          ),
        ],
      );

  /// The second scene: a flower to explore, and below it one text at a time.
  Widget _flower(
      OnboardingPalette palette, double horizon, double top, bool isTr) {
    final open = widget.report.sides
        .where((reading) => reading.side == _openSide)
        .firstOrNull;
    final still = MediaQuery.disableAnimationsOf(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: top + 18),
        PersonalityFlower(
          sides: widget.report.sides,
          selected: _openSide,
          height: horizon - top - 30,
          onSelected: (side) {
            HapticFeedback.selectionClick();
            setState(() => _openSide = side);
          },
        ),
        const SizedBox(height: 28),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: _Unfold(
            child: AnimatedSwitcher(
              duration: Duration(milliseconds: still ? 0 : 200),
              layoutBuilder: (current, previous) => Stack(
                alignment: Alignment.topCenter,
                children: [
                  for (final child in previous)
                    Positioned(top: 0, left: 0, right: 0, child: child),
                  if (current != null) current,
                ],
              ),
              child: open == null
                  ? _together(palette, isTr)
                  : _SidePanel(key: ValueKey(open.side), reading: open),
            ),
          ),
        ),
      ],
    );
  }

  Widget _together(OnboardingPalette palette, bool isTr) => Column(
        key: const ValueKey('together'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(isTr ? 'Bunlar bir araya gelince' : 'How they work together',
              style: _title(palette, 24)),
          const SizedBox(height: 10),
          Text(widget.report.together,
              style: TextStyle(fontSize: 16, height: 1.5, color: palette.ink)),
          const SizedBox(height: 14),
          Text(
              isTr
                  ? 'Uzun yapraklar öne çıkan yanların. Birine dokun, ne anlama geldiğini gör.'
                  : 'Longer petals are the sides that stand out. Touch one to see what it means.',
              style: TextStyle(
                  fontSize: 14.5, height: 1.45, color: palette.muted)),
          const SizedBox(height: 14),
          Text(
              isTr
                  ? 'On iki yanıtına dayanır; kesin bir kişilik tanımı veya psikolojik değerlendirme değildir.'
                  : 'Based on your twelve answers. It is not a fixed description of your personality or a psychological assessment.',
              style:
                  TextStyle(fontSize: 13, height: 1.45, color: palette.muted)),
        ],
      );

  /// The third scene: one small habit to begin with.
  Widget _start(OnboardingPalette palette, SideColors colors, double horizon,
          double top, bool isTr) =>
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: top + 24),
            SizedBox(
              height: horizon - top - 30,
              child: Align(
                alignment: Alignment.topLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                      isTr ? 'İlk alışkanlığını seç' : 'Pick your first habit',
                      style: _title(palette, 30)),
                ),
              ),
            ),
            const SizedBox(height: 18),
            if (widget.result.motivationSentence.isNotEmpty) ...[
              Text(widget.result.motivationSentence,
                  style: TextStyle(
                      fontSize: 15.5, height: 1.5, color: palette.muted)),
              const SizedBox(height: 22),
            ],
            for (final (i, habit) in widget.result.habits.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _HabitChoice(
                  habit: habit,
                  colors: colors,
                  selected: _selectedHabitIndices.contains(i),
                  onTap: _isAdding ? null : () => _toggle(i),
                ),
              ),
            if (widget.result.tasks.isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: colors.text,
                    minimumSize: const Size(0, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                  ),
                  onPressed: () => _openRoadmap(colors),
                  child: Text(AppLocalizations.of(context).onboardingPlanAdvice,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600)),
                ),
              ),
          ],
        ),
      );
}

/// What one side means, and a single thing to try.
class _SidePanel extends StatelessWidget {
  const _SidePanel({super.key, required this.reading});
  final SideReading reading;

  @override
  Widget build(BuildContext context) {
    final palette = OnboardingPalette(context);
    final colors = SideColors(palette, reading.side);
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          children: [
            Text(reading.name,
                style: TextStyle(
                    fontSize: 24,
                    height: 1.2,
                    letterSpacing: -.6,
                    fontWeight: FontWeight.w600,
                    color: palette.ink)),
            Text(reading.levelLabel,
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: colors.text)),
          ],
        ),
        const SizedBox(height: 10),
        Text(reading.text,
            style: TextStyle(fontSize: 16, height: 1.5, color: palette.ink)),
        const SizedBox(height: 16),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.tint,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(isTr ? 'Dene' : 'Try this',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: colors.text)),
                const SizedBox(height: 4),
                Text(reading.tip,
                    style: TextStyle(
                        fontSize: 15, height: 1.45, color: palette.ink)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// One suggestion. How to do it appears once it is chosen, and why it was
/// suggested only when asked for.
class _HabitChoice extends StatefulWidget {
  const _HabitChoice({
    required this.habit,
    required this.colors,
    required this.selected,
    required this.onTap,
  });
  final AiHabitDto habit;
  final SideColors colors;
  final bool selected;
  final VoidCallback? onTap;

  @override
  State<_HabitChoice> createState() => _HabitChoiceState();
}

class _HabitChoiceState extends State<_HabitChoice> {
  bool _showReason = false;

  @override
  Widget build(BuildContext context) {
    final habit = widget.habit;
    final colors = widget.colors;
    final selected = widget.selected;
    final palette = colors.palette;
    final l10n = AppLocalizations.of(context);
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final still = MediaQuery.disableAnimationsOf(context);
    final quick = Duration(milliseconds: still ? 0 : 200);
    final rhythm = habit.days.length >= 7
        ? (isTr ? 'Her gün' : 'Every day')
        : (isTr
            ? 'Haftada ${habit.days.length} gün'
            : '${habit.days.length} days a week');
    final reason = habit.rationale?.trim() ?? '';
    final detail = TextStyle(fontSize: 15, height: 1.5, color: palette.ink);

    return Semantics(
      checked: selected,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: quick,
          decoration: BoxDecoration(
            color: selected ? colors.field : palette.card,
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? colors.disc : colors.tint,
                    ),
                    child: Text(habit.emoji ?? '🌱',
                        textScaler: TextScaler.noScaling,
                        style: const TextStyle(fontSize: 24)),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(habit.title,
                            style: TextStyle(
                                fontSize: 16.5,
                                height: 1.3,
                                fontWeight: FontWeight.w600,
                                color: palette.ink)),
                        const SizedBox(height: 2),
                        Text(
                          [
                            rhythm,
                            if (habit.duration != null)
                              '${habit.duration} ${isTr ? 'dk' : 'min'}',
                          ].join(', '),
                          style: TextStyle(
                              fontSize: 14,
                              color: selected ? palette.ink : palette.muted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  AnimatedContainer(
                    duration: quick,
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? palette.ink : Colors.transparent,
                      border: Border.all(
                          color: selected ? palette.ink : palette.muted,
                          width: 1.6),
                    ),
                    child: selected
                        ? Icon(Icons.check_rounded,
                            size: 18, color: palette.background)
                        : null,
                  ),
                ],
              ),
              _Unfold(
                child: !selected
                    ? const SizedBox(width: double.infinity)
                    : Padding(
                        padding: const EdgeInsets.fromLTRB(6, 14, 6, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (habit.description.trim().isNotEmpty)
                              Text(habit.description.trim(), style: detail),
                            if (reason.isEmpty)
                              const SizedBox(height: 6)
                            else ...[
                              if (_showReason) ...[
                                const SizedBox(height: 12),
                                Text(reason, style: detail),
                              ],
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton(
                                  style: TextButton.styleFrom(
                                    foregroundColor: palette.ink,
                                    minimumSize: const Size(0, 48),
                                    padding: EdgeInsets.zero,
                                  ),
                                  onPressed: () => setState(
                                      () => _showReason = !_showReason),
                                  child: Text(
                                      _showReason
                                          ? (isTr
                                              ? 'Nedenini gizle'
                                              : 'Hide why')
                                          : l10n.onboardingPlanReason,
                                      style: const TextStyle(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w600)),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The plan for the first week, in a sheet of its own.
class _Roadmap extends StatelessWidget {
  const _Roadmap({required this.steps, required this.colors});
  final List<String> steps;
  final SideColors colors;

  @override
  Widget build(BuildContext context) {
    final palette = colors.palette;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(28, 4, 28, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppLocalizations.of(context).onboardingPlanAdvice,
                style: TextStyle(
                    fontSize: 24,
                    height: 1.2,
                    letterSpacing: -.6,
                    fontWeight: FontWeight.w600,
                    color: palette.ink)),
            for (final step in steps) ...[
              const SizedBox(height: 18),
              _step(step, palette),
            ],
          ],
        ),
      ),
    );
  }

  /// "Today: choose one" becomes a small heading and its text.
  Widget _step(String step, OnboardingPalette palette) {
    final cut = step.indexOf(': ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (cut > 0) ...[
          Text(step.substring(0, cut),
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: colors.text)),
          const SizedBox(height: 3),
        ],
        Text(cut > 0 ? step.substring(cut + 2) : step,
            style: TextStyle(fontSize: 15.5, height: 1.5, color: palette.ink)),
      ],
    );
  }
}

/// Which of the scenes is showing.
class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.at, required this.color});
  final int count;
  final int at;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final palette = OnboardingPalette(context);
    final still = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: '${at + 1} / $count',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: Duration(milliseconds: still ? 0 : 260),
              curve: Curves.easeOutCubic,
              width: i == at ? 24 : 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: i == at ? color : palette.line,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ],
      ),
    );
  }
}

/// Keeps a scene and its scroll position while another one is showing.
class _KeepAlive extends StatefulWidget {
  const _KeepAlive({required this.child});
  final Widget child;

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}

/// Animates to the height of its child, or jumps there when motion is reduced.
/// An [AnimatedSize] without a duration fails while it is laid out.
class _Unfold extends StatelessWidget {
  const _Unfold({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => MediaQuery.disableAnimationsOf(context)
      ? child
      : AnimatedSize(
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: child,
        );
}

/// Fades in and settles, a step after the one before it.
class _Appear extends StatelessWidget {
  const _Appear({required this.child, this.delay = 0});
  final Widget child;
  final int delay;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final start = delay * .2;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Interval(start, start + .6, curve: Curves.easeOutCubic),
      builder: (_, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, 18 * (1 - v)), child: child),
      ),
      child: child,
    );
  }
}
