import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../domain/habit_types.dart';
import '../../domain/subtask_model.dart';
import '../../../../core/settings/settings_repository.dart' as app_settings;
import '../../../../l10n/app_localizations.dart';
import '../../../timer/timer_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter/cupertino.dart';


class HabitCard extends StatefulWidget {
  final String title;
  final String description;
  final IconData icon;
  final String? emoji;
  final Color color;
  final int currentStreak;
  final int streakCount;
  final int targetCount;
  final bool isCompleted;
  final HabitType habitType;
  final NumericalTargetType? numericalTargetType;
  final TimerTargetType? timerTargetType;
  final String? unit;
  final String? categoryName;
  final VoidCallback onTap;
  final Function(int)? onValueUpdate;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onAnalyze;
  final bool readOnly;
  final VoidCallback? onAssignToList;
  final VoidCallback?
      onSetAsFocus; // Callback to set this habit as focus for today
  final int requiredBreakTaps;
  final bool iceEnabled;

  /// When true, card appears muted/dimmed (used when another item is focused)
  final bool isMuted;

  // Per-habit control: whether to show the streak indicator for this habit.
  final bool showStreakIndicator;
  // Callback when user toggles the per-habit streak indicator from the menu.
  final ValueChanged<bool>? onToggleStreakIndicator;

  // NEW: optional margin so parent can override spacing (keeps default aesthetic)
  final EdgeInsets? margin;

  // Subtasks (for subtasks habit type)
  final List<Subtask>? subtasks;
  final Function(String, bool)? onSubtaskToggle;

  /// Custom hero tag to prevent collision across screens/rooms
  final String? heroTag;

  /// Social room integration
  final bool isRoomHabit;
  final String? roomName;
  final VoidCallback? onGoToRoom;

  const HabitCard({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    this.emoji,
    required this.color,
    required this.currentStreak,
    this.streakCount = 0,
    required this.targetCount,
    required this.isCompleted,
    this.habitType = HabitType.simple,
    this.numericalTargetType,
    this.timerTargetType,
    this.unit,
    required this.onTap,
    this.onValueUpdate,
    this.onEdit,
    this.onDelete,
    this.onAnalyze,
    this.readOnly = false,
    this.onAssignToList,
    this.onSetAsFocus,
    this.requiredBreakTaps = 0,
    this.iceEnabled = false,
    this.isMuted = false,
    this.categoryName,
    this.margin,
    this.showStreakIndicator = true,
    this.onToggleStreakIndicator,
    this.subtasks,
    this.onSubtaskToggle,
    this.heroTag,
    this.isRoomHabit = false,
    this.roomName,
    this.onGoToRoom,
  });

  @override
  State<HabitCard> createState() => _HabitCardState();
}

class _HabitCardState extends State<HabitCard>
    with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final AnimationController _completionController;
  late final Animation<double> _bounceAnimation;
  late final Animation<double> _badgeScaleAnimation;
  late final Animation<double> _sparkleAnimation;
  late final Animation<double> _rippleAnimation;
  late final Animation<double> _shimmerAnimation;
  int _brokenTaps = 0;

  // ── Drag-to-progress state ──
  bool _isDragging = false;
  double _dragProgress = 0.0;
  double _cardWidth = 0.0; // captured from LayoutBuilder
  int _lastHapticStep = -1; // to avoid repeated haptics

  bool get _isProgressDraggable =>
      !widget.readOnly &&
      !widget.isCompleted &&
      widget.onValueUpdate != null &&
      (widget.habitType == HabitType.numerical ||
          widget.habitType == HabitType.timer);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      reverseDuration: const Duration(milliseconds: 150),
    );
    _scale = Tween<double>(
      begin: 1.0,
      end: 0.90,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _completionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _bounceAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.025).chain(CurveTween(curve: Curves.easeOut)),
        weight: 35,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.025, end: 0.995).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 35,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 0.995, end: 1.0).chain(CurveTween(curve: Curves.easeOut)),
        weight: 30,
      ),
    ]).animate(_completionController);

    _badgeScaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.75, end: 1.25).chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.25, end: 1.0).chain(CurveTween(curve: Curves.bounceOut)),
        weight: 55,
      ),
    ]).animate(CurvedAnimation(
      parent: _completionController,
      curve: const Interval(0.0, 0.75),
    ));

    _sparkleAnimation = CurvedAnimation(
      parent: _completionController,
      curve: const Interval(0.1, 0.85, curve: Curves.easeOutCubic),
    );

    _rippleAnimation = CurvedAnimation(
      parent: _completionController,
      curve: const Interval(0.0, 0.65, curve: Curves.easeOutQuad),
    );

    _shimmerAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(
      parent: _completionController,
      curve: const Interval(0.05, 0.95, curve: Curves.easeInOutCubic),
    ));

    if (widget.isCompleted) {
      _completionController.value = 1.0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _completionController.dispose();
    super.dispose();
  }

  Widget _buildStatusIcon(bool isCompleted, [double progress = 0.0]) {
    if (isCompleted) {
      return const Icon(
        Icons.check_rounded,
        key: ValueKey('checked'),
        color: Colors.white,
        size: 18,
      );
    }
    // Timer: Clock icon
    if (widget.habitType == HabitType.timer) {
      return Icon(
        Icons.timer_outlined,
        key: const ValueKey('timer-icon'),
        color: widget.color,
        size: 15,
      );
    }
    // Numerical: Hash/Tag icon
    if (widget.habitType == HabitType.numerical) {
      return Icon(
        Icons.tag,
        key: const ValueKey('numerical-icon'),
        color: widget.color,
        size: 15,
      );
    }
    // Subtasks: Checklist icon
    if (widget.habitType == HabitType.subtasks) {
      return Icon(
        Icons.checklist_rounded,
        key: const ValueKey('subtask-icon'),
        color: widget.color,
        size: 15,
      );
    }
    // Simple/Checkbox: Unchecked percent or empty
    if (progress > 0.0) {
      return Text(
        '${(progress * 100).round()}%',
        key: const ValueKey('percent-text'),
        style: TextStyle(
          color: widget.color,
          fontSize: 8.5,
          fontWeight: FontWeight.w800,
        ),
      );
    }
    return const SizedBox(key: ValueKey('unchecked'));
  }

  Widget _buildCompletionBadge({
    required bool done,
    required ColorScheme cs,
    required bool isDark,
    required double effectiveProgress,
  }) {
    final bool hasPartialProgress = !done && effectiveProgress > 0.0;

    return AnimatedBuilder(
      animation: _completionController,
      builder: (context, _) {
        final rippleProgress = _rippleAnimation.value;
        final sparkleProgress = _sparkleAnimation.value;
        final isCompletedAnimating =
            _completionController.isAnimating && done;

        return Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            // Celebratory sparkles burst
            if (sparkleProgress > 0.0 && sparkleProgress < 1.0)
              Positioned(
                left: -20,
                top: -20,
                right: -20,
                bottom: -20,
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _SparklePainter(
                      progress: sparkleProgress,
                      primaryColor: widget.color,
                    ),
                  ),
                ),
              ),

            // Expanding ripple halo ring
            if (rippleProgress > 0.0 && rippleProgress < 1.0)
              IgnorePointer(
                child: Container(
                  width: 30 + (rippleProgress * 28),
                  height: 30 + (rippleProgress * 28),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: widget.color.withValues(
                        alpha: (1.0 - rippleProgress) * 0.75,
                      ),
                      width: 2.0 * (1.0 - rippleProgress * 0.5),
                    ),
                  ),
                ),
              ),

            // Status Badge Circle
            ScaleTransition(
              scale: isCompletedAnimating
                  ? _badgeScaleAnimation
                  : const AlwaysStoppedAnimation(1.0),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done
                      ? widget.color
                      : (hasPartialProgress
                          ? widget.color.withValues(alpha: 0.12)
                          : Color.alphaBlend(
                              widget.color.withValues(alpha: 0.10),
                              cs.surfaceContainerHighest,
                            )),
                  border: (!done && !hasPartialProgress)
                      ? Border.all(
                          color: widget.color.withValues(alpha: 0.25),
                          width: 1.2,
                        )
                      : null,
                  boxShadow: done
                      ? [
                          BoxShadow(
                            color: widget.color.withValues(alpha: 0.40),
                            blurRadius: 14,
                            spreadRadius: 1,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Circular progress arc for partial progress
                    if (hasPartialProgress)
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _StatusRingPainter(
                            progress: effectiveProgress,
                            color: widget.color,
                            trackColor: widget.color.withValues(alpha: 0.15),
                            strokeWidth: 2.5,
                          ),
                        ),
                      ),

                    // Icon / content
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      switchInCurve: Curves.easeOutBack,
                      switchOutCurve: Curves.easeIn,
                      child: _buildStatusIcon(done, effectiveProgress),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  EdgeInsets _defaultMargin(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    // side inset = %3 of width, clamped between 12 and 20 for reasonable spacing
    final side = (w * 0.03).clamp(12.0, 20.0);
    return EdgeInsets.symmetric(horizontal: side, vertical: 6);
  }

  // ... (didUpdateWidget, handlers, dialogs, menu, etc. remain unchanged) ...
  @override
  void didUpdateWidget(covariant HabitCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final int oldNeed = oldWidget.iceEnabled && !oldWidget.isCompleted
        ? oldWidget.requiredBreakTaps.clamp(0, 7)
        : 0;
    final int newNeed = widget.iceEnabled && !widget.isCompleted
        ? widget.requiredBreakTaps.clamp(0, 7)
        : 0;
    if (newNeed != oldNeed ||
        newNeed == 0 ||
        widget.isCompleted != oldWidget.isCompleted) {
      if (_brokenTaps != 0) {
        setState(() => _brokenTaps = 0);
      }
    }

    if (!oldWidget.isCompleted && widget.isCompleted) {
      _completionController.forward(from: 0.0);
      HapticFeedback.mediumImpact();
    } else if (oldWidget.isCompleted && !widget.isCompleted) {
      _completionController.reset();
    }
  }

  void _handleTapDown(TapDownDetails d) {
    if (!widget.readOnly) {
      HapticFeedback.selectionClick();
      _controller.forward();
    }
  }

  void _handleTapUp(TapUpDetails d) async {
    if (!widget.readOnly) {
      // Simple ve checkbox: doğrudan toggle
      if (widget.habitType == HabitType.simple ||
          widget.habitType == HabitType.checkbox) {
        final need = widget.iceEnabled && !widget.isCompleted
            ? widget.requiredBreakTaps.clamp(0, 7)
            : 0;
        if (need > 0) {
          final next = _brokenTaps + 1;
          if (next < need) {
            HapticFeedback.lightImpact();
            setState(() => _brokenTaps = next);
          } else {
            if (!widget.isCompleted) {
              _completionController.forward(from: 0.0);
              HapticFeedback.mediumImpact();
            } else {
              HapticFeedback.lightImpact();
            }
            widget.onTap();
            if (_brokenTaps != 0) setState(() => _brokenTaps = 0);
          }
        } else {
          if (!widget.isCompleted) {
            _completionController.forward(from: 0.0);
            HapticFeedback.mediumImpact();
          } else {
            HapticFeedback.lightImpact();
          }
          widget.onTap();
          if (_brokenTaps != 0) setState(() => _brokenTaps = 0);
        }
      }
      // Subtasks: diyalog gösterme, alt görevlerden tıklama gerekiyor
      else if (widget.habitType == HabitType.subtasks) {
        // Alt görevler kartın içinde gösterilecek, buradan bir şey yapmaya gerek yok
      }
      // Numerical ve timer: manuel değer girişi
      else {
        HapticFeedback.lightImpact();
        _showManualValueDialog();
      }
    }
    // A little delay guarantees the card visibly squishes even on very quick taps
    await Future.delayed(const Duration(milliseconds: 60));
    if (mounted) {
      _controller.reverse();
    }
  }

  void _handleTapCancel() {
    _controller.reverse();
  }

  // ── Drag-to-progress handlers ──
  void _handleDragStart(DragStartDetails details) {
    if (!_isProgressDraggable) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final localX = box.globalToLocal(details.globalPosition).dx;
    setState(() {
      _isDragging = true;
      _dragProgress = (_cardWidth > 0 ? (localX / _cardWidth) : 0.0).clamp(0.0, 1.0);
      _lastHapticStep = (_dragProgress * 20).floor(); // 5% steps
    });
    HapticFeedback.selectionClick();
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    if (!_isDragging || _cardWidth <= 0) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null) return;
    final localX = box.globalToLocal(details.globalPosition).dx;
    final newProgress = (localX / _cardWidth).clamp(0.0, 1.0);
    final step = (newProgress * 20).floor();
    if (step != _lastHapticStep) {
      HapticFeedback.selectionClick();
      _lastHapticStep = step;
    }
    setState(() => _dragProgress = newProgress);
  }

  void _handleDragEnd(DragEndDetails details) {
    if (!_isDragging) return;
    final int newValue = (_dragProgress * widget.targetCount).round();
    setState(() {
      _isDragging = false;
    });
    if (newValue != widget.currentStreak) {
      if (widget.targetCount > 0 && newValue >= widget.targetCount) {
        _completionController.forward(from: 0.0);
        HapticFeedback.mediumImpact();
      } else {
        HapticFeedback.lightImpact();
      }
      widget.onValueUpdate?.call(newValue);
    }
  }

  // (showManualValueDialog, _submitManual, _showMenu, _confirmDelete remain identical — omitted here for brevity)
  void _showManualValueDialog() {
    if (widget.readOnly || widget.onValueUpdate == null) return;
    
    // Initial value from habit state
    int currentValue = widget.currentStreak;
    bool isManualEntry = false;
    
    final c = TextEditingController(text: currentValue.toString());
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final bool isTimer = widget.habitType == HabitType.timer;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          final double progress = widget.targetCount > 0
              ? (currentValue / widget.targetCount).clamp(0.0, 1.0)
              : 0.0;

          String? ruleHint() {
            String unitLabel = '';
            if (widget.unit != null && widget.unit!.isNotEmpty) {
              unitLabel = ' ${widget.unit}';
            } else if (widget.habitType == HabitType.timer) {
              unitLabel = ' ${l10n.minutes.toLowerCase()}';
            }
            final targetText = '${widget.targetCount}$unitLabel';
            if (widget.habitType == HabitType.numerical &&
                widget.numericalTargetType != null) {
              switch (widget.numericalTargetType!) {
                case NumericalTargetType.minimum:
                  return l10n.ruleEnteredValueAtLeast(targetText);
                case NumericalTargetType.exact:
                  return l10n.ruleEnteredValueExactly(targetText);
                case NumericalTargetType.maximum:
                  return l10n.ruleEnteredValueAtMost(targetText);
              }
            }
            if (widget.habitType == HabitType.timer &&
                widget.timerTargetType != null) {
              switch (widget.timerTargetType!) {
                case TimerTargetType.minimum:
                  return l10n.ruleEnteredDurationAtLeast(targetText);
                case TimerTargetType.exact:
                  return l10n.ruleEnteredDurationExactly(targetText);
                case TimerTargetType.maximum:
                  return l10n.ruleEnteredDurationAtMost(targetText);
              }
            }
            return null;
          }

          return Dialog(
            backgroundColor: theme.colorScheme.surface,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
            insetPadding:
                const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l10n.enterValueTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: cs.onSurface,
                        letterSpacing: 0.2,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),

                    if (isTimer) ...[
                      SizedBox(
                        height: 46,
                        child: FilledButton.icon(
                          onPressed: () {
                            Navigator.pop(ctx);
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (_) => const TimerScreen()),
                            );
                          },
                          icon: const Icon(Icons.play_arrow_rounded, size: 22),
                          label: Text(
                            Localizations.localeOf(context).languageCode == 'tr'
                                ? "Süre Tut"
                                : "Track Time",
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              height: 1.0,
                            ),
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: widget.color,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Divider(
                        color: cs.outlineVariant.withValues(alpha: 0.2),
                        height: 1,
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Main Value Entry Area
                    if (!isManualEntry)
                      Column(
                        children: [
                          if (isTimer)
                            SizedBox(
                              height: 150,
                              child: CupertinoTimerPicker(
                                mode: CupertinoTimerPickerMode.hm,
                                initialTimerDuration:
                                    Duration(minutes: currentValue),
                                onTimerDurationChanged: (Duration newDuration) {
                                  setDialogState(() {
                                    currentValue = newDuration.inMinutes;
                                    c.text = currentValue.toString();
                                  });
                                },
                              ),
                            )
                          else
                            Container(
                              height: 64,
                              decoration: BoxDecoration(
                                color: widget.color.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: widget.color.withValues(alpha: 0.15),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _buildAdjustButton(
                                    icon: Icons.remove_rounded,
                                    onPressed: () {
                                      if (currentValue > 0) {
                                        setDialogState(() {
                                          currentValue--;
                                          c.text = currentValue.toString();
                                        });
                                        HapticFeedback.lightImpact();
                                      }
                                    },
                                  ),
                                  VerticalDivider(
                                    color: widget.color.withValues(alpha: 0.2),
                                    width: 1,
                                    indent: 12,
                                    endIndent: 12,
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      setDialogState(() => isManualEntry = true);
                                      HapticFeedback.selectionClick();
                                    },
                                    child: Container(
                                      constraints: const BoxConstraints(minWidth: 80),
                                      padding: const EdgeInsets.symmetric(horizontal: 20),
                                      color: Colors.transparent,
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            currentValue.toString(),
                                            style: theme.textTheme.headlineLarge?.copyWith(
                                              color: widget.color,
                                              fontWeight: FontWeight.w900,
                                              height: 1.0,
                                            ),
                                          ),
                                          const SizedBox(height: 1),
                                          Text(
                                            widget.unit ?? l10n.valueLabel,
                                            style: theme.textTheme.labelSmall?.copyWith(
                                              color: cs.onSurfaceVariant,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 9,
                                              height: 1.0,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  VerticalDivider(
                                    color: widget.color.withValues(alpha: 0.2),
                                    width: 1,
                                    indent: 12,
                                    endIndent: 12,
                                  ),
                                  _buildAdjustButton(
                                    icon: Icons.add_rounded,
                                    onPressed: () {
                                      setDialogState(() {
                                        currentValue++;
                                        c.text = currentValue.toString();
                                      });
                                      HapticFeedback.lightImpact();
                                    },
                                  ),
                                ],
                              ),
                            ),
                          const SizedBox(height: 12),
                          GestureDetector(
                            onTap: () {
                              setDialogState(() => isManualEntry = true);
                              HapticFeedback.selectionClick();
                            },
                            child: Text(
                              Localizations.localeOf(context).languageCode == 'tr'
                                  ? (isTimer
                                      ? "Klavyeyle girmek için dokun"
                                      : "Klavyeyle girmek için rakama dokun")
                                  : (isTimer
                                      ? "Tap to type it in"
                                      : "Tap the number to type it in"),
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: cs.onSurfaceVariant.withValues(alpha: 0.7),
                                fontSize: 11,
                                decoration: isTimer ? TextDecoration.underline : null,
                                fontStyle: isTimer ? null : FontStyle.italic,
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      TextField(
                        controller: c,
                        keyboardType: TextInputType.number,
                        autofocus: true,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                        textAlign: TextAlign.center,
                        decoration: InputDecoration(
                          labelText: widget.unit ?? l10n.valueLabel,
                          hintText: l10n.targetShort('${widget.targetCount}'),
                          labelStyle: const TextStyle(fontSize: 14),
                          prefixIcon: Icon(
                            Icons.edit_note_rounded,
                            color: widget.color,
                            size: 20,
                          ),
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.check_circle_outline, size: 20),
                            onPressed: () {
                              setDialogState(() {
                                final v = int.tryParse(c.text.trim()) ?? currentValue;
                                currentValue = v;
                                isManualEntry = false;
                              });
                            },
                          ),
                          filled: true,
                          fillColor: widget.color.withValues(alpha: 0.05),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                                color: widget.color.withValues(alpha: 0.2)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide:
                                BorderSide(color: widget.color, width: 1.5),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                        ),
                        onChanged: (val) {
                          final v = int.tryParse(val.trim());
                          if (v != null) {
                            setDialogState(() => currentValue = v);
                          }
                        },
                        onSubmitted: (_) {
                          final v = int.tryParse(c.text.trim()) ?? currentValue;
                          widget.onValueUpdate?.call(v);
                          Navigator.pop(ctx);
                        },
                      ),

                    const SizedBox(height: 20),
                    if (ruleHint() != null)
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: cs.onSurface.withValues(alpha: 0.03),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline,
                                size: 14, color: widget.color),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                ruleHint()!,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: cs.onSurfaceVariant,
                                  height: 1.2,
                                  fontSize: 10.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 20),

                    // Progress Section
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              Localizations.localeOf(context).languageCode == 'tr'
                                  ? 'Bugünkü İlerleme'
                                  : 'Today\'s Progress',
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: cs.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              '${(progress * 100).round()}%',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: widget.color,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            minHeight: 8,
                            value: progress <= 0 ? 0 : progress,
                            backgroundColor: widget.color.withValues(alpha: 0.08),
                            valueColor: AlwaysStoppedAnimation(widget.color),
                          ),
                        ),
                        const SizedBox(height: 6),
                        if (widget.habitType != HabitType.simple)
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              '$currentValue / ${widget.targetCount}${widget.unit != null ? ' ${widget.unit}' : ''}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: cs.onSurfaceVariant.withValues(alpha: 0.6),
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: Text(
                              l10n.cancel,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: widget.color,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: () {
                              final v = int.tryParse(c.text.trim()) ?? currentValue;
                              widget.onValueUpdate?.call(v);
                              Navigator.pop(ctx);
                            },
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              backgroundColor: widget.color,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              elevation: 0,
                            ),
                            child: Text(
                              l10n.save,
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildAdjustButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      icon: Icon(icon, color: widget.color, size: 24),
      onPressed: onPressed,
      constraints: const BoxConstraints(
        minWidth: 56,
        minHeight: 56,
      ),
      padding: EdgeInsets.zero,
      splashRadius: 24,
    );
  }


  void _submitManual(TextEditingController c, BuildContext ctx) {
    final v = int.tryParse(c.text.trim());
    if (v != null && v >= 0) {
      widget.onValueUpdate?.call(v);
      Navigator.pop(ctx);
    }
  }

  void _showMenu() async {
    // We allow showing the menu even if readOnly (e.g. future habits) so users can Edit/Delete them.
    // However, we still prevent tapping to complete via _handleTapUp checks.
    // Unfocus any active input and wait for the keyboard/focus to settle
    // This prevents gesture/focus conflicts when returning from other tabs
    FocusScope.of(context).unfocus();
    await Future.delayed(const Duration(milliseconds: 100));

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        final cs = theme.colorScheme;
        final l10n = AppLocalizations.of(ctx);
        return SafeArea(
          child: Container(
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.15),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 6),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 42,
                        height: 42,
                        child: Center(
                          child:
                              (widget.emoji != null && widget.emoji!.isNotEmpty)
                                  ? Text(
                                      widget.emoji!,
                                      style: const TextStyle(fontSize: 22),
                                    )
                                  : Icon(
                                      widget.icon,
                                      color: widget.color,
                                      size: 22,
                                    ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          widget.title,
                          style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                if (widget.categoryName != null &&
                    widget.categoryName!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        widget.categoryName!,
                        style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.analytics_outlined),
                  title: Text(l10n.analysis),
                  onTap: () {
                    Navigator.pop(ctx);
                    widget.onAnalyze?.call();
                  },
                ),
                if (widget.onAssignToList != null)
                  ListTile(
                    leading: const Icon(Icons.playlist_add_outlined),
                    title: Text(l10n.addToList),
                    onTap: () {
                      Navigator.pop(ctx);
                      widget.onAssignToList?.call();
                    },
                  ),

                // Set as Focus option
                if (widget.onGoToRoom != null)
                  ListTile(
                    leading: Icon(Icons.meeting_room_outlined, color: widget.color),
                    title: Text(Localizations.localeOf(context).languageCode == 'tr'
                        ? 'Odaya Git'
                        : 'Go to Room'),
                    onTap: () {
                      Navigator.pop(ctx);
                      widget.onGoToRoom?.call();
                    },
                  ),
                if (widget.isRoomHabit && widget.onEdit == null && widget.onDelete == null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: Text(
                      Localizations.localeOf(context).languageCode == 'tr'
                          ? 'Bu bir oda alışkanlığıdır. Sadece oluşturan kişi düzenleyebilir veya silebilir.'
                          : 'This is a room habit. Only its creator can edit or delete it.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant.withValues(alpha: 0.7),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                if (widget.onSetAsFocus != null)
                  ListTile(
                    leading: Icon(
                      Icons.center_focus_strong_rounded,
                      color: widget.color,
                    ),
                    title: Text(l10n.setAsTodayFocus),
                    subtitle: Text(Localizations.localeOf(context).languageCode == 'tr'
                        ? 'Bu alışkanlığı önceliklendir'
                        : 'Give this habit priority'),
                    onTap: () {
                      Navigator.pop(ctx);
                      widget.onSetAsFocus?.call();
                    },
                  ),
                if (widget.onEdit != null)
                  ListTile(
                    leading: const Icon(Icons.edit_outlined),
                    title: Text(l10n.edit),
                    onTap: () {
                      Navigator.pop(ctx);
                      widget.onEdit?.call();
                    },
                  ),
                // Per-habit streak toggle (user can show/hide the flame for this habit)
                if (widget.onToggleStreakIndicator != null)
                  ListTile(
                    leading: Icon(
                      widget.showStreakIndicator
                          ? Icons.visibility
                          : Icons.visibility_off,
                      color: cs.onSurfaceVariant,
                    ),
                    title: Text(l10n.streakIndicator),
                    trailing: Switch(
                      value: widget.showStreakIndicator,
                      onChanged: (v) {
                        Navigator.pop(ctx);
                        widget.onToggleStreakIndicator?.call(v);
                      },
                    ),
                  ),
                if (widget.onDelete != null)
                  ListTile(
                    leading: Icon(Icons.delete_outline, color: Colors.red[600]),
                    title: Text(
                      l10n.delete,
                      style: TextStyle(color: Colors.red[600]),
                    ),
                    onTap: () {
                      Navigator.pop(ctx);
                      widget.onDelete?.call();
                    },
                  ),
                const SizedBox(height: 6),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final bool done = widget.isCompleted;
    final Color completedBg = widget.color;
    final Color onCompleted =
        completedBg.computeLuminance() < 0.5 ? Colors.white : Colors.black;

    double targetProgress = 0.0;
    if (widget.habitType == HabitType.subtasks &&
        widget.subtasks != null &&
        widget.subtasks!.isNotEmpty) {
      final total = widget.subtasks!.length;
      final completed = widget.subtasks!.where((s) => s.isCompleted).length;
      targetProgress = done ? 1.0 : (total > 0 ? (completed / total) : 0.0);
    } else if (widget.targetCount > 0) {
      targetProgress = done
          ? 1.0
          : (widget.currentStreak / widget.targetCount).clamp(0.0, 1.0);
    } else {
      targetProgress = done ? 1.0 : 0.0;
    }

    final double effectiveProgress =
        _isDragging ? _dragProgress : targetProgress;

    final int need =
        widget.iceEnabled && !done ? widget.requiredBreakTaps.clamp(0, 7) : 0;
    final int remaining = (need - _brokenTaps).clamp(0, 7);
    final bool remainingCapped = need - _brokenTaps > 7;
    final double frostStrength =
        need == 0 ? 0 : (remaining / need).clamp(0.0, 1.0);

    // Resolve margin (allow override)
    final resolvedMargin = widget.margin ?? _defaultMargin(context);

    // Muted styling when another item is focused
    final double mutedOpacity = widget.isMuted ? 0.45 : 1.0;
    final double mutedScale = widget.isMuted ? 0.92 : 1.0;

    return Opacity(
      opacity: widget.readOnly ? 0.55 : mutedOpacity,
      // KEEP margin OUTSIDE the scale transform so spacing is stable during press/swipe
      child: Transform.scale(
        scale: mutedScale,
        child: Padding(
          padding: resolvedMargin,
          child: GestureDetector(
            onTapDown: _handleTapDown,
            onTapUp: _handleTapUp,
            onTapCancel: _handleTapCancel,
            onLongPress: _showMenu,
            // Drag-to-progress for numerical/timer habits
            onHorizontalDragStart: _isProgressDraggable ? _handleDragStart : null,
            onHorizontalDragUpdate: _isProgressDraggable ? _handleDragUpdate : null,
            onHorizontalDragEnd: _isProgressDraggable ? _handleDragEnd : null,
            // translucent so parent horizontal drags (PageView/Dismissible) work nicer
            behavior: HitTestBehavior.translucent,
            child: ScaleTransition(
              scale: _bounceAnimation,
              child: ScaleTransition(
                scale: _scale,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          color: widget.isMuted
                              ? Colors.transparent
                              : (isDark
                                  ? Color.alphaBlend(
                                      widget.color.withValues(alpha: 0.16),
                                      cs.surfaceContainerHighest,
                                    )
                                  : Color.alphaBlend(
                                      widget.color.withValues(alpha: done ? 0.15 : 0.08),
                                      Colors.white,
                                    )),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.12)
                                : (done
                                    ? widget.color.withValues(alpha: 0.3)
                                    : Colors.white.withValues(alpha: 0.95)),
                            width: 1.2,
                          ),
                          boxShadow: widget.isMuted
                              ? null
                              : [
                                  BoxShadow(
                                    color: done
                                        ? widget.color.withValues(alpha: isDark ? 0.25 : 0.18)
                                        : Colors.black.withValues(alpha: isDark ? 0.25 : 0.05),
                                    blurRadius: done ? 20 : 12,
                                    spreadRadius: -2,
                                    offset: const Offset(0, 4),
                                  ),
                                  if (!isDark)
                                    BoxShadow(
                                      color: Colors.white.withValues(alpha: 0.8),
                                      blurRadius: 2,
                                      offset: const Offset(0, -1),
                                    ),
                                ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              _cardWidth = constraints.maxWidth;

                              return TweenAnimationBuilder<double>(
                                duration: _isDragging
                                    ? Duration.zero
                                    : const Duration(milliseconds: 520),
                                curve: Curves.easeOutCubic,
                                tween: Tween<double>(
                                  begin: 0.0,
                                  end: effectiveProgress,
                                ),
                                builder: (context, animProgress, _) {
                                  final double fillWidth =
                                      (constraints.maxWidth * animProgress)
                                          .clamp(0.0, constraints.maxWidth);

                                  return Stack(
                                    children: [
                                      // 1. Progress fill container
                                      if (animProgress > 0)
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: Container(
                                            width: fillWidth,
                                            height: constraints.maxHeight,
                                            decoration: BoxDecoration(
                                              gradient: done
                                                  ? LinearGradient(
                                                      begin: Alignment.topLeft,
                                                      end: Alignment.bottomRight,
                                                      colors: [
                                                        widget.color.withValues(
                                                          alpha: isDark
                                                              ? 0.88
                                                              : 0.92,
                                                        ),
                                                        widget.color,
                                                      ],
                                                    )
                                                  : LinearGradient(
                                                      begin: Alignment.centerLeft,
                                                      end: Alignment.centerRight,
                                                      colors: [
                                                        widget.color.withValues(
                                                          alpha: isDark
                                                              ? 0.10
                                                              : 0.07,
                                                        ),
                                                        widget.color.withValues(
                                                          alpha: isDark
                                                              ? 0.30
                                                              : 0.24,
                                                        ),
                                                      ],
                                                    ),
                                            ),
                                          ),
                                        ),

                                      // 2. Leading edge indicator (tactile glow line for partial fill)
                                      if (!done &&
                                          animProgress > 0.02 &&
                                          animProgress < 0.99)
                                        Positioned(
                                          left: (fillWidth - 3.5).clamp(
                                            0.0,
                                            constraints.maxWidth - 3.5,
                                          ),
                                          top: 3,
                                          bottom: 3,
                                          child: Container(
                                            width: 3.5,
                                            decoration: BoxDecoration(
                                              color: widget.color.withValues(
                                                alpha: 0.90,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: widget.color.withValues(
                                                    alpha: 0.55,
                                                  ),
                                                  blurRadius: 7,
                                                  spreadRadius: 0.5,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),

                                      // 3. Shimmer sweep on completion
                                      if (done)
                                        AnimatedBuilder(
                                          animation: _completionController,
                                          builder: (context, _) {
                                            if (_shimmerAnimation.value <= 0.0 ||
                                                _shimmerAnimation.value >= 1.0) {
                                              return const SizedBox.shrink();
                                            }
                                            return CustomPaint(
                                              size: Size(
                                                constraints.maxWidth,
                                                constraints.maxHeight,
                                              ),
                                              painter: _ShimmerPainter(
                                                progress: _shimmerAnimation.value,
                                                color: Colors.white.withValues(
                                                  alpha: 0.35,
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                    ],
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Hero(
                                    tag: widget.heroTag ?? 'habit_icon_${widget.title}',
                                    child: SizedBox(
                                      width: 44,
                                      height: 44,
                                      child: Center(
                                        child: (widget.emoji != null &&
                                                widget.emoji!.isNotEmpty)
                                            ? Text(
                                                widget.emoji!,
                                                style: const TextStyle(fontSize: 24),
                                              )
                                            : Icon(
                                                widget.icon,
                                                color:
                                                    done ? onCompleted : widget.color,
                                                size: 24,
                                              ),
                                      ),
                                    ),
                                  ),
                                  if (widget.isRoomHabit)
                                    Positioned(
                                      right: -2,
                                      bottom: -2,
                                      child: Container(
                                        padding: const EdgeInsets.all(2.5),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: isDark
                                              ? const Color(0xFF1E293B)
                                              : Colors.white,
                                          border: Border.all(
                                            color: done
                                                ? onCompleted.withValues(alpha: 0.4)
                                                : widget.color.withValues(alpha: 0.35),
                                            width: 1,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withValues(alpha: 0.18),
                                              blurRadius: 3,
                                              offset: const Offset(0, 1),
                                            ),
                                          ],
                                        ),
                                        child: Icon(
                                          Icons.groups_rounded,
                                          size: 10,
                                          color: done ? onCompleted : widget.color,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ConstrainedBox(
                                  constraints:
                                      const BoxConstraints(minHeight: 44),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              widget.title,
                                              style:
                                                  theme.textTheme.titleMedium?.copyWith(
                                                fontWeight: FontWeight.w600,
                                                color:
                                                    done ? onCompleted : cs.onSurface,
                                                height: widget.description.isEmpty
                                                    ? 1.02
                                                    : null,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (widget.description.isNotEmpty)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 2.5),
                                          child: Text(
                                            widget.description,
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(
                                              color: done
                                                  ? onCompleted
                                                  : cs.onSurfaceVariant,
                                              height: 1.25,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                    // Swipe hint for numerical/timer habits
                                    if (_isProgressDraggable && !_isDragging)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 2),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.swipe,
                                              size: 12,
                                              color: cs.onSurfaceVariant.withValues(alpha: 0.5),
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${widget.currentStreak} / ${widget.targetCount}${widget.unit != null ? ' ${widget.unit}' : widget.habitType == HabitType.timer ? (Localizations.localeOf(context).languageCode == 'tr' ? ' dk' : ' min') : ''}',
                                              style: theme.textTheme.bodySmall?.copyWith(
                                                fontSize: 10,
                                                color: cs.onSurfaceVariant.withValues(alpha: 0.5),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (need > 0 && !done && remaining > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.35),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.ac_unit,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      remainingCapped ? '+7' : '$remaining',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            else if (app_settings.SettingsRepository.instance
                                    .showStreakIndicators &&
                                widget.showStreakIndicator &&
                                (widget.streakCount > 0 ||
                                    (widget.habitType == HabitType.simple &&
                                        widget.streakCount == 0 &&
                                        widget.currentStreak > 0)))
                              Container(
                                key: const ValueKey('streak-flame-emoji'),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.35),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(
                                      '🔥',
                                      style: TextStyle(fontSize: 14),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${widget.streakCount > 0 ? widget.streakCount : (widget.habitType == HabitType.simple ? widget.currentStreak : widget.streakCount)}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            else
                              _buildCompletionBadge(
                                done: done,
                                cs: cs,
                                isDark: isDark,
                                effectiveProgress: effectiveProgress,
                              ),
                          ],
                        ),
                        if (widget.habitType == HabitType.subtasks &&
                            widget.subtasks != null &&
                            widget.subtasks!.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxHeight: 150),
                            child: ListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: widget.subtasks!.length,
                              itemBuilder: (context, index) {
                                final subtask = widget.subtasks![index];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: Checkbox(
                                          value: subtask.isCompleted,
                                          onChanged: widget.readOnly
                                              ? null
                                              : (val) {
                                                  if (widget.onSubtaskToggle !=
                                                      null) {
                                                    widget.onSubtaskToggle!(
                                                      subtask.id,
                                                      val ?? false,
                                                    );
                                                  }
                                                },
                                          activeColor: done
                                              ? onCompleted.withValues(
                                                  alpha: 0.8,
                                                )
                                              : widget.color,
                                          checkColor: Colors.white,
                                          materialTapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                          visualDensity: VisualDensity.compact,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          subtask.title,
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                            color: done
                                                ? onCompleted.withValues(
                                                    alpha: 0.9,
                                                  )
                                                : cs.onSurface.withValues(
                                                    alpha: 0.8,
                                                  ),
                                            decoration: subtask.isCompleted
                                                ? TextDecoration.lineThrough
                                                : null,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  // ── Drag value overlay ──
                  if (_isDragging)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: widget.color.withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: widget.color.withValues(alpha: 0.3),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Text(
                              widget.habitType == HabitType.timer
                                  ? (Localizations.localeOf(context).languageCode == 'tr'
                                      ? '${(_dragProgress * widget.targetCount).round()} / ${widget.targetCount} dk (%${(_dragProgress * 100).round()})'
                                      : '${(_dragProgress * widget.targetCount).round()} / ${widget.targetCount} min (${(_dragProgress * 100).round()}%)')
                                  : '${(_dragProgress * widget.targetCount).round()} / ${widget.targetCount}${widget.unit != null ? ' ${widget.unit}' : ''} (${Localizations.localeOf(context).languageCode == 'tr' ? '%${(_dragProgress * 100).round()}' : '${(_dragProgress * 100).round()}%'})',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  if (need > 0 && !done)
                    Positioned.fill(
                      child: IgnorePointer(
                        child: AnimatedOpacity(
                          duration: const Duration(milliseconds: 180),
                          opacity: frostStrength * 0.9,
                          curve: Curves.easeOut,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        Colors.blueGrey.shade100.withOpacity(
                                          0.6,
                                        ),
                                        Colors.lightBlue.shade100.withOpacity(
                                          0.5,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                CustomPaint(painter: _FrostPainter()),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
}

class _FrostPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.10)
      ..style = PaintingStyle.fill;
    for (int i = 0; i < 40; i++) {
      final dx = (i * 37) % size.width;
      final dy = (i * 59) % size.height;
      final r = 1.0 + (i % 3);
      canvas.drawCircle(Offset(dx, dy), r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ShimmerPainter extends CustomPainter {
  final double progress; // 0.0 to 1.0
  final Color color;

  _ShimmerPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.0 || progress >= 1.0) return;
    final width = size.width;
    final height = size.height;
    final currentX = -width * 0.4 + (width * 1.8) * progress;

    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          color.withValues(alpha: 0.0),
          color.withValues(alpha: 0.40),
          color.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromLTWH(currentX - 60, 0, 120, height));

    canvas.drawRect(Rect.fromLTWH(0, 0, width, height), paint);
  }

  @override
  bool shouldRepaint(covariant _ShimmerPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

class _SparklePainter extends CustomPainter {
  final double progress; // 0.0 to 1.0
  final Color primaryColor;

  _SparklePainter({required this.progress, required this.primaryColor});

  static const _offsets = [
    Offset(1.0, 0.0),
    Offset(0.707, 0.707),
    Offset(0.0, 1.0),
    Offset(-0.707, 0.707),
    Offset(-1.0, 0.0),
    Offset(-0.707, -0.707),
    Offset(0.0, -1.0),
    Offset(0.707, -0.707),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.0 || progress >= 1.0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final double distance = 14.0 + progress * 24.0;
    final double opacity = (1.0 - progress).clamp(0.0, 1.0);
    final double radius = (1.0 - progress * 0.5) * 2.8;

    final colors = [
      primaryColor,
      const Color(0xFFFFD54F), // Amber/gold
      Colors.white,
      primaryColor.withValues(alpha: 0.85),
    ];

    for (int i = 0; i < _offsets.length; i++) {
      final offset = _offsets[i];
      final pos = center + offset * distance;
      final paint = Paint()
        ..color = colors[i % colors.length].withValues(alpha: opacity)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(pos, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SparklePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.primaryColor != primaryColor;
}

class _StatusRingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  _StatusRingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    this.strokeWidth = 2.5,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Background track
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    // Active progress arc
    if (progress > 0.0) {
      final arcPaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      const startAngle = -math.pi / 2;
      final sweepAngle = 2 * math.pi * progress.clamp(0.0, 1.0);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        arcPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StatusRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor;
}
