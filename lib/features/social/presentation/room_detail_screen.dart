import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../data/moderation.dart';
import '../data/room_service.dart';
import '../../../core/language_manager.dart';
import '../../../services/growth_service.dart';
import '../domain/room_model.dart';
import '../domain/room_member_model.dart';
import '../domain/room_habit_model.dart';
import '../domain/room_post_model.dart';
import '../domain/room_progress_models.dart';
import '../../habit/domain/habit_model.dart';
import '../../habit/domain/habit_types.dart';
import '../../habit/domain/subtask_model.dart';
import '../../habit/presentation/simple_habit_wizard_screen.dart';
import '../../habit/presentation/advanced_habit_wizard_screen.dart';
import '../../habit/presentation/simple_habit_screen.dart';
import '../../habit/presentation/advanced_habit_screen.dart';
import '../../habit/presentation/widgets/habit_card.dart';
import 'member_profile_screen.dart';
import '../../../design_system/components/banner_ad_widget.dart';
import '../../../l10n/app_localizations.dart';
import 'widgets/moderation_actions.dart';
import 'widgets/room_arena.dart';
import 'widgets/room_card.dart';
import 'widgets/room_date_selector_bar.dart';
import 'widgets/room_game_ui.dart';
import 'widgets/room_scene.dart';
import 'widgets/room_today.dart';
import 'widgets/room_world.dart';
import 'package:intl/intl.dart';
import '../../../config/constants.dart';

/// Detail view for a social room — live dashboard + notes.
class RoomDetailScreen extends StatelessWidget {
  const RoomDetailScreen({super.key, required this.room});
  final Room room;

  @override
  Widget build(BuildContext context) {
    final currentUid = FirebaseAuth.instance.currentUser?.uid;
    final isOwner = currentUid == room.ownerId;

    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          [room.emoji, room.name].nonNulls.join('  '),
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: -.3),
        ),
        actions: [
          IconButton(
            tooltip: l10n.inviteCodeTooltip,
            icon: const Icon(Icons.person_add_alt_1_rounded),
            onPressed: () => _showInviteCode(context),
          ),
          PopupMenuButton<String>(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            onSelected: (v) => _handleMenu(context, v, isOwner),
            itemBuilder: (_) => [
              PopupMenuItem(value: 'code', child: Text(l10n.copyCodeTitle)),
              PopupMenuItem(
                value: isOwner ? 'delete' : 'leave',
                child: Text(
                  isOwner ? l10n.deleteRoomTitle : l10n.leaveRoomTitle,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ],
          ),
        ],
      ),
      body: RoomBody(
        room: room,
        onAddHabit: () => _openRoomHabitCreationFlow(context, room.id),
        onAddNote: () => _addNote(context),
      ),
    );
  }

  Future<void> _addNote(BuildContext context) async {
    if (!await ensureRoomRules(context) || !context.mounted) return;
    final ctrl = TextEditingController();
    final l10n = AppLocalizations.of(context);
    final isTr = l10n.localeName.startsWith('tr');
    showGameSheet<void>(
      context,
      title: l10n.shareNoteTitle,
      subtitle: isTr
          ? 'Ekibine birkaç güzel söz bırak'
          : 'Leave a few kind words for your team',
      children: (ctx) => [
        TextField(
          controller: ctrl,
          decoration: gameField(ctx, l10n.shareNoteHint),
          minLines: 3,
          maxLines: 5,
          maxLength: 500,
          textCapitalization: TextCapitalization.sentences,
          autofocus: true,
        ),
        const SizedBox(height: 16),
        GameButton(
          label: l10n.shareButton,
          onTap: () async {
            final text = ctrl.text.trim();
            if (text.isEmpty) return;
            final messenger = ScaffoldMessenger.of(context);
            var shared = true;
            try {
              await RoomService.instance.shareNote(room.id, text);
            } catch (e) {
              debugPrint('Share note error: $e');
              shared = false;
            }
            // Keep the sheet and the text when it could not be sent.
            if (shared && ctx.mounted) Navigator.pop(ctx);
            messenger.showSnackBar(
              SnackBar(
                behavior: SnackBarBehavior.floating,
                content: Text(shared
                    ? l10n.noteSharedSnackbar
                    : isTr
                        ? 'Not gönderilemedi. Bağlantını kontrol et.'
                        : 'The note could not be sent. Check your connection.'),
              ),
            );
          },
        ),
      ],
    );
  }

  void _showInviteCode(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    showGameSheet<void>(
      context,
      title: l10n.inviteCodeTooltip,
      subtitle: l10n.shareInviteCodeMessage,
      children: (ctx) {
        final theme = Theme.of(ctx);
        return [
          Semantics(
            label: room.inviteCode,
            excludeSemantics: true,
            child: Row(
              children: [
                for (final (i, c) in room.inviteCode.characters.indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: GamePanel(
                      radius: 14,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Text(
                        c,
                        textAlign: TextAlign.center,
                        textScaler: TextScaler.noScaling,
                        style: theme.textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          GameButton(
            icon: Icons.ios_share_rounded,
            label: LanguageManager.isTr ? 'Arkadaşına gönder' : 'Send to a friend',
            onTap: () {
              Navigator.pop(ctx);
              GrowthService.instance
                  .shareInvite(roomName: room.name, code: room.inviteCode);
            },
          ),
          if (AppConstants.subscriptionsEnabled) ...[
            const SizedBox(height: 10),
            Text(
              LanguageManager.isTr
                  ? 'Katılan her arkadaş için sana 3 gün Premium.'
                  : '3 days of Premium for you for every friend who joins.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 10),
          GameButton(
            icon: Icons.copy_rounded,
            label: l10n.copyButton,
            onTap: () {
              Clipboard.setData(ClipboardData(text: room.inviteCode));
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  behavior: SnackBarBehavior.floating,
                  content: Text(l10n.inviteCodeCopiedSnackbar),
                ),
              );
            },
          ),
        ];
      },
    );
  }

  void _handleMenu(BuildContext context, String value, bool isOwner) async {
    switch (value) {
      case 'code':
        Clipboard.setData(ClipboardData(text: room.inviteCode));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text(AppLocalizations.of(context).inviteCodeCopiedSnackbar)),
        );
        break;
      case 'leave':
        final confirm = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(AppLocalizations.of(context).leaveRoomTitle),
            content: Text(AppLocalizations.of(context).leaveRoomWarning),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(AppLocalizations.of(context).cancelButton)),
              FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(AppLocalizations.of(context).leaveButton)),
            ],
          ),
        );
        if (confirm == true && context.mounted) {
          await RoomService.instance.leaveRoom(room.id);
          if (context.mounted) Navigator.of(context).pop();
        }
        break;
      case 'delete':
        final confirm = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(AppLocalizations.of(context).deleteRoomTitle),
            content: Text(AppLocalizations.of(context).deleteRoomWarning),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(AppLocalizations.of(context).cancelButton)),
              FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: Theme.of(ctx).colorScheme.error),
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(AppLocalizations.of(context).deleteButton),
              ),
            ],
          ),
        );
        if (confirm == true && context.mounted) {
          await RoomService.instance.deleteRoom(room.id);
          if (context.mounted) Navigator.of(context).pop();
        }
        break;
    }
  }
}

// ─── Room Body ────────────────────────────────────────────

class RoomBody extends StatefulWidget {
  const RoomBody({
    super.key,
    required this.room,
    required this.onAddHabit,
    required this.onAddNote,
  });
  final Room room;
  final VoidCallback onAddHabit;
  final VoidCallback onAddNote;

  @override
  State<RoomBody> createState() => _RoomBodyState();
}

class _RoomBodyState extends State<RoomBody> {
  /// 0 tasks, 1 ranking, 2 wall.
  int _tab = 0;
  late DateTime _date = _today();

  static DateTime _today() => DateUtils.dateOnly(DateTime.now());

  void _openMember(RoomMember member) => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => MemberProfileScreen(
            roomId: widget.room.id,
            member: member,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return RoomTodayBuilder(
      roomId: widget.room.id,
      builder: (context, today) {
        final isTr = Localizations.localeOf(context).languageCode == 'tr';
        final myUid = FirebaseAuth.instance.currentUser?.uid;
        final world = RoomWorld.at(context);
        final habits =
            today.allHabits.where((h) => h.isScheduledForDate(_date)).toList();

        return Stack(
          children: [
            ListView(
              padding: const EdgeInsets.only(bottom: 120),
              children: [
                _NudgeBanner(roomId: widget.room.id),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: GamePanel(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        SizedBox(
                          height: 230,
                          child: RoomScene(
                            world: world,
                            today: today,
                            myUid: myUid,
                            onMember: _openMember,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                          child: TeamProgress(
                            today: today,
                            color: world.accent,
                            label: roomStatus(today, myUid, isTr),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                GameTabs(
                  labels: isTr
                      ? const ['Görevler', 'Sıralama', 'Duvar']
                      : const ['Tasks', 'Ranking', 'Wall'],
                  selected: _tab,
                  onSelected: (i) => setState(() => _tab = i),
                ),
                if (_tab == 0) ...[
                  RoomDateSelectorBar(
                    selectedDate: _date,
                    onDateSelected: (d) =>
                        setState(() => _date = DateUtils.dateOnly(d)),
                  ),
                  if (!today.loading)
                    _HabitsDashboard(
                      roomId: widget.room.id,
                      roomMembers: today.members,
                      habits: habits,
                      allRoomHabitsCount: today.allHabits.length,
                      selectedDate: _date,
                      onResetToToday: () => setState(() => _date = _today()),
                    ),
                  const _AdBanner(),
                ] else if (_tab == 1)
                  RoomArena(
                    roomId: widget.room.id,
                    scores: today.scores,
                    world: world,
                    myUid: myUid,
                    onMember: (uid) => _openMember(
                        today.members.firstWhere((m) => m.uid == uid)),
                  )
                else
                  _NotesFeed(roomId: widget.room.id),
              ],
            ),
            if (_tab == 2 || (_tab == 0 && today.allHabits.isNotEmpty))
              Positioned(
                left: 0,
                right: 0,
                bottom: 16 + MediaQuery.paddingOf(context).bottom,
                child: Center(
                  child: GameButton(
                    expand: false,
                    icon: _tab == 0 ? Icons.add_rounded : Icons.edit_rounded,
                    label: _tab == 0
                        ? (isTr ? 'Görev ekle' : 'Add task')
                        : (isTr ? 'Not yaz' : 'Write a note'),
                    onTap: _tab == 0 ? widget.onAddHabit : widget.onAddNote,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

// ─── Habits Dashboard ─────────────────────────────────────

class _HabitsDashboard extends StatelessWidget {
  const _HabitsDashboard({
    required this.roomId,
    required this.roomMembers,
    required this.habits,
    required this.allRoomHabitsCount,
    required this.selectedDate,
    required this.onResetToToday,
  });

  final String roomId;
  final List<RoomMember> roomMembers;
  final List<RoomHabit> habits;
  final int allRoomHabitsCount;
  final DateTime selectedDate;
  final VoidCallback onResetToToday;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final isTr = locale.startsWith('tr');
    if (allRoomHabitsCount == 0) {
      return GameNotice(
        title: isTr ? 'Henüz görev yok' : 'No tasks yet',
        message: isTr
            ? 'Bir alışkanlık ekle. Herkes onu tamamladıkça zirveye yaklaşır.'
            : 'Add a habit. Everyone climbs as they complete it.',
        action: GameButton(
          icon: Icons.add_rounded,
          label: isTr ? 'Görev ekle' : 'Add task',
          onTap: () => _openRoomHabitCreationFlow(context, roomId),
        ),
      );
    }
    if (habits.isEmpty) {
      final day = DateFormat.MMMMd(locale).format(selectedDate);
      final isToday = DateUtils.isSameDay(selectedDate, DateTime.now());
      return GameNotice(
        title: isTr ? '$day için görev yok' : 'No tasks on $day',
        message: isTr
            ? 'Diğer günlere tarih çubuğundan bakabilirsin.'
            : 'Use the date bar to see other days.',
        action: isToday
            ? null
            : GameButton(
                quiet: true,
                label: isTr ? 'Bugüne dön' : 'Back to today',
                onTap: onResetToToday,
              ),
      );
    }
    return Column(
      children: [
        for (final h in habits)
          _InteractiveRoomHabitCard(
            key: ValueKey(
                'room_habit_${h.id}_${selectedDate.year}_${selectedDate.month}_${selectedDate.day}'),
            roomId: roomId,
            habit: h,
            roomMembers: roomMembers,
            selectedDate: selectedDate,
          ),
      ],
    );
  }
}

/// Interactive room habit card with native-feeling animations, completion tracking,
/// steppers, member completion drawer, and creator-only controls.
class _InteractiveRoomHabitCard extends StatefulWidget {
  const _InteractiveRoomHabitCard({
    super.key,
    required this.roomId,
    required this.habit,
    required this.roomMembers,
    required this.selectedDate,
  });

  final String roomId;
  final RoomHabit habit;
  final List<RoomMember> roomMembers;
  final DateTime selectedDate;

  @override
  State<_InteractiveRoomHabitCard> createState() =>
      _InteractiveRoomHabitCardState();
}

class _InteractiveRoomHabitCardState extends State<_InteractiveRoomHabitCard> {
  bool _isExpanded = false;

  DateTime get _targetDayOnly => DateTime(
        widget.selectedDate.year,
        widget.selectedDate.month,
        widget.selectedDate.day,
      );

  DateTime get _todayDate {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  bool get _isToday => _targetDayOnly == _todayDate;
  bool get _isFuture => _targetDayOnly.isAfter(_todayDate);

  String get _dateStr =>
      '${_targetDayOnly.year.toString().padLeft(4, "0")}-${_targetDayOnly.month.toString().padLeft(2, "0")}-${_targetDayOnly.day.toString().padLeft(2, "0")}';

  Stream<List<MemberProgress>>? _progressStream;
  Stream<List<ProgressHistoryEntry>>? _historyStream;

  @override
  void initState() {
    super.initState();
    _initStreams();
  }

  void _initStreams() {
    if (_isToday) {
      _progressStream = RoomService.instance
          .streamHabitProgress(widget.roomId, widget.habit.id);
      _historyStream = null;
    } else if (!_isFuture) {
      _historyStream = RoomService.instance.streamHabitProgressHistoryForDate(
        roomId: widget.roomId,
        habitId: widget.habit.id,
        date: _dateStr,
      );
      _progressStream = null;
    } else {
      _progressStream = null;
      _historyStream = null;
    }
  }

  @override
  void didUpdateWidget(covariant _InteractiveRoomHabitCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldDay = DateTime(
      oldWidget.selectedDate.year,
      oldWidget.selectedDate.month,
      oldWidget.selectedDate.day,
    );
    if (oldWidget.roomId != widget.roomId ||
        oldWidget.habit.id != widget.habit.id ||
        oldDay != _targetDayOnly) {
      _initStreams();
    }
  }

  Future<void> _openEditSheet() async {
    final l10n = AppLocalizations.of(context);
    final isTr = l10n.localeName.startsWith('tr');
    final currentUid = FirebaseAuth.instance.currentUser?.uid;
    if (widget.habit.createdBy != currentUid) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isTr
              ? 'Sadece alışkanlığı oluşturan kişi düzenleyebilir.'
              : 'Only the creator can edit this habit.'),
        ),
      );
      return;
    }

    final habitToEdit = widget.habit.toHabit(
      roomId: widget.roomId,
      date: widget.selectedDate,
    );
    final edited = habitToEdit.habitType == HabitType.simple &&
            !habitToEdit.isAdvanced
        ? await Navigator.of(context).push<Habit>(
            MaterialPageRoute(
              builder: (_) => SimpleHabitScreen(
                existingHabit: habitToEdit,
                isDateLocked: true,
              ),
            ),
          )
        : await Navigator.of(context).push<Habit>(
            MaterialPageRoute(
              builder: (_) => AdvancedHabitScreen(
                existingHabit: habitToEdit,
                isDateLocked: true,
              ),
            ),
          );

    if (edited != null && mounted) {
      final updated = RoomHabit.fromHabit(
        edited,
        createdBy: widget.habit.createdBy,
        createdAt: widget.habit.createdAt,
        id: widget.habit.id,
      );
      await RoomService.instance.updateRoomHabitFull(widget.roomId, updated);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                isTr ? 'Oda alışkanlığı güncellendi' : 'Room habit updated'),
          ),
        );
      }
    }
  }

  Future<void> _confirmDelete() async {
    final l10n = AppLocalizations.of(context);
    final isTr = l10n.localeName.startsWith('tr');
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isTr ? 'Alışkanlığı Sil' : 'Delete Habit'),
        content: Text(
          isTr
              ? '"${widget.habit.title}" alışkanlığı odadaki tüm üyeler için silinecek. Emin misiniz?'
              : 'The habit "${widget.habit.title}" will be deleted for all members. Are you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(isTr ? 'Herkes İçin Sil' : 'Delete for Everyone'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await RoomService.instance.deleteRoomHabit(
        widget.roomId,
        widget.habit.id,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final habitColor = widget.habit.color;
    final currentUid = FirebaseAuth.instance.currentUser?.uid;
    final isCreator = currentUid != null && currentUid == widget.habit.createdBy;
    final totalMembers =
        widget.roomMembers.isNotEmpty ? widget.roomMembers.length : 1;

    if (_isFuture) {
      return _buildCardUI(
        theme: theme,
        isDark: isDark,
        habitColor: habitColor,
        isCompleted: false,
        value: 0,
        streak: 0,
        completedSubtaskIds: const [],
        completedUids: const {},
        isCreator: isCreator,
        totalMembers: totalMembers,
        memberValues: const {},
      );
    }

    if (_isToday) {
      return StreamBuilder<List<MemberProgress>>(
        stream: _progressStream,
        initialData: RoomService.instance
            .getHabitProgressInMemory(widget.roomId, widget.habit.id),
        builder: (context, snap) {
          final progressList = (snap.data != null && snap.data!.isNotEmpty)
              ? snap.data!
              : RoomService.instance
                  .getHabitProgressInMemory(widget.roomId, widget.habit.id);
          final myProgress = progressList
                  .where((p) => p.uid == currentUid)
                  .firstOrNull ??
              RoomService.instance
                  .getMemberProgressInMemory(widget.roomId, widget.habit.id);
          final isCompletedToday = myProgress?.isCompletedToday ?? false;
          final todayValue = myProgress?.todayValue ?? 0;
          final streak = myProgress?.streak ?? 0;
          final completedUids = progressList
              .where((p) => p.isCompletedToday)
              .map((p) => p.uid)
              .toSet();
          final memberValues = {
            for (final p in progressList) p.uid: p.todayValue,
          };
          final completedSubtasks =
              myProgress?.completedSubtaskIds ?? const <String>[];

          return _buildCardUI(
            theme: theme,
            isDark: isDark,
            habitColor: habitColor,
            isCompleted: isCompletedToday,
            value: todayValue,
            streak: streak,
            completedSubtaskIds: completedSubtasks,
            completedUids: completedUids,
            isCreator: isCreator,
            totalMembers: totalMembers,
            memberValues: memberValues,
          );
        },
      );
    }

    // Past date: stream history
    return StreamBuilder<List<ProgressHistoryEntry>>(
      stream: _historyStream,
      builder: (context, snap) {
        final historyList = snap.data ?? const <ProgressHistoryEntry>[];
        final myEntry =
            historyList.where((e) => e.uid == currentUid).firstOrNull;
        final isCompleted = myEntry?.isCompleted ?? false;
        final todayValue = myEntry?.value ?? 0;
        final completedUids = historyList
            .where((e) => e.isCompleted)
            .map((e) => e.uid)
            .toSet();
        final memberValues = {
          for (final e in historyList) e.uid: e.value,
        };
        final completedSubtasks =
            myEntry?.completedSubtaskIds ?? const <String>[];

        return _buildCardUI(
          theme: theme,
          isDark: isDark,
          habitColor: habitColor,
          isCompleted: isCompleted,
          value: todayValue,
          streak: 0,
          completedSubtaskIds: completedSubtasks,
          completedUids: completedUids,
          isCreator: isCreator,
          totalMembers: totalMembers,
          memberValues: memberValues,
        );
      },
    );
  }

  Widget _buildCardUI({
    required ThemeData theme,
    required bool isDark,
    required Color habitColor,
    required bool isCompleted,
    required int value,
    required int streak,
    required List<String> completedSubtaskIds,
    required Set<String> completedUids,
    required bool isCreator,
    required int totalMembers,
    required Map<String, int> memberValues,
  }) {
    final l10n = AppLocalizations.of(context);
    final isTr = l10n.localeName.startsWith('tr');
    final completedCount = completedUids.length;
    final habitSubtitle = widget.habit.isNumerical
        ? '${isTr ? "Hedef" : "Target"}: ${widget.habit.targetCount} ${widget.habit.unit ?? ""} • $completedCount/$totalMembers ${isTr ? "üye" : "members"}'
        : l10n.membersCompletedStatus(completedCount, totalMembers);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HabitCard(
          key: ValueKey(
              'habit_card_${widget.habit.id}_${widget.selectedDate.year}_${widget.selectedDate.month}_${widget.selectedDate.day}'),
          heroTag:
              'room_${widget.roomId}_${widget.habit.id}_${widget.selectedDate.millisecondsSinceEpoch}',
          title: widget.habit.title,
          description: habitSubtitle,
          icon: Icons.track_changes,
          emoji: widget.habit.emoji,
          color: habitColor,
          currentStreak: value,
          streakCount: streak,
          targetCount: widget.habit.targetCount,
          isCompleted: isCompleted,
          habitType: widget.habit.habitType,
          numericalTargetType: widget.habit.numericalTargetType,
          timerTargetType: widget.habit.timerTargetType,
          unit: widget.habit.unit,
          categoryName: isTr ? 'Oda görevi' : 'Room task',
          readOnly: _isFuture,
          subtasks: widget.habit.subtasks.map((s) {
            final isDone = completedSubtaskIds.contains(s.id);
            return Subtask(id: s.id, title: s.title, isCompleted: isDone);
          }).toList(),
          onSubtaskToggle: (subtaskId, completed) {
            if (_isFuture) return;
            RoomService.instance.toggleMyRoomHabitSubtask(
              roomId: widget.roomId,
              habitId: widget.habit.id,
              habit: widget.habit,
              subtaskId: subtaskId,
              isCompleted: completed,
              date: widget.selectedDate,
            );
          },
          showStreakIndicator: false,
          margin: const EdgeInsets.fromLTRB(16, 6, 16, 0),
          onTap: () {
            if (_isFuture) {
              HapticFeedback.heavyImpact();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded,
                          color: Colors.white, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          isTr
                              ? 'Gelecek günlerin alışkanlıkları gününden önce işaretlenemez.'
                              : 'Habits for future days cannot be marked in advance.',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              );
              return;
            }
            RoomService.instance.updateMyRoomHabitProgress(
              roomId: widget.roomId,
              habitId: widget.habit.id,
              habit: widget.habit,
              isCompleted: !isCompleted,
              date: widget.selectedDate,
            );
          },
          onValueUpdate: (newValue) {
            if (_isFuture) return;
            RoomService.instance.updateMyRoomHabitProgress(
              roomId: widget.roomId,
              habitId: widget.habit.id,
              habit: widget.habit,
              value: newValue,
              date: widget.selectedDate,
            );
          },
          onEdit: isCreator ? _openEditSheet : null,
          onDelete: isCreator ? _confirmDelete : null,
        ),

        _buildSocialProgressFooter(
          theme: theme,
          completedUids: completedUids,
          isCreator: isCreator,
          memberValues: memberValues,
        ),
      ],
    );
  }

  /// Who is done at a glance; opens into one line per member.
  Widget _buildSocialProgressFooter({
    required ThemeData theme,
    required Set<String> completedUids,
    required bool isCreator,
    required Map<String, int> memberValues,
  }) {
    final l10n = AppLocalizations.of(context);
    final isTr = l10n.localeName.startsWith('tr');
    final cs = theme.colorScheme;
    final myUid = FirebaseAuth.instance.currentUser?.uid;
    final members = [
      ...widget.roomMembers.where((m) => completedUids.contains(m.uid)),
      ...widget.roomMembers.where((m) => !completedUids.contains(m.uid)),
    ];
    final doneCount =
        members.where((m) => completedUids.contains(m.uid)).length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _isExpanded = !_isExpanded);
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 2, 4, 2),
              child: Row(
                children: [
                  for (final m in members.take(5))
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: Opacity(
                        opacity: completedUids.contains(m.uid) ? 1 : .35,
                        child: RoomAvatar(
                          uid: m.uid,
                          name: m.displayName,
                          url: m.avatarUrl,
                          size: 24,
                          isMe: m.uid == myUid,
                        ),
                      ),
                    ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l10n.membersCompletedStatus(doneCount, members.length),
                      style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 12.5, color: cs.onSurfaceVariant),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (_isToday)
                    Text(
                      '50 XP',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: completedUids.contains(myUid)
                            ? cs.primary
                            : cs.onSurfaceVariant,
                      ),
                    ),
                  AnimatedRotation(
                    turns: _isExpanded ? .5 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: Icon(Icons.keyboard_arrow_down_rounded,
                        size: 20, color: cs.onSurfaceVariant),
                  ),
                  if (isCreator)
                    PopupMenuButton<String>(
                      icon: Icon(Icons.more_vert_rounded,
                          size: 20, color: cs.onSurfaceVariant),
                      tooltip: isTr ? 'Görev işlemleri' : 'Task actions',
                      onSelected: (val) =>
                          val == 'edit' ? _openEditSheet() : _confirmDelete(),
                      itemBuilder: (_) => [
                        PopupMenuItem(
                            value: 'edit', child: Text(l10n.editButton)),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text(
                            isTr ? 'Herkes için sil' : 'Delete for everyone',
                            style: TextStyle(color: cs.error),
                          ),
                        ),
                      ],
                    )
                  else
                    const SizedBox(height: 40, width: 6),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: !_isExpanded
                ? const SizedBox(width: double.infinity)
                : GamePanel(
                    radius: 18,
                    padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
                    child: Column(
                      children: [
                        for (final m in members)
                          _memberLine(
                            theme,
                            isTr,
                            m,
                            isMe: m.uid == myUid,
                            isDone: completedUids.contains(m.uid),
                            value: memberValues[m.uid] ?? 0,
                          ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _memberLine(
    ThemeData theme,
    bool isTr,
    RoomMember member, {
    required bool isMe,
    required bool isDone,
    required int value,
  }) {
    final cs = theme.colorScheme;
    final status = isDone
        ? (isTr ? 'Tamam' : 'Done')
        : _isFuture
            ? ''
            : widget.habit.isNumerical && value > 0
                ? '$value / ${widget.habit.targetCount}'
                : !_isToday
                    ? (isTr ? 'Yapılmadı' : 'Missed')
                    : (isTr ? 'Yolda' : 'On the way');
    return SizedBox(
      height: 44,
      child: Row(
        children: [
          RoomAvatar(
            uid: member.uid,
            name: member.displayName,
            url: member.avatarUrl,
            size: 28,
            isMe: isMe,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              isMe
                  ? '${member.displayName} (${isTr ? 'sen' : 'you'})'
                  : member.displayName,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: isMe ? FontWeight.w700 : FontWeight.w500),
            ),
          ),
          if (isDone) ...[
            Icon(Icons.check_rounded, size: 17, color: cs.primary),
            const SizedBox(width: 4),
          ],
          Text(
            status,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 13,
              fontWeight: isDone ? FontWeight.w600 : FontWeight.w400,
              color: isDone ? cs.primary : cs.onSurfaceVariant,
            ),
          ),
          if (!isMe && !isDone && !_isFuture)
            TextButton(
              onPressed: () => _nudge(member, isTr),
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
              child: Text(isTr ? 'Dürt' : 'Nudge'),
            )
          else
            const SizedBox(width: 10),
        ],
      ),
    );
  }

  Future<void> _nudge(RoomMember member, bool isTr) async {
    HapticFeedback.lightImpact();
    await RoomService.instance.sendNudge(
      roomId: widget.roomId,
      toUid: member.uid,
      toName: member.displayName,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isTr
            ? '${member.displayName} dürtüldü'
            : '${member.displayName} was nudged'),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

// ─── Room Habit Creation Flow ─────────────────────────

Future<void> _openRoomHabitCreationFlow(BuildContext context, String roomId) async {
  final l10n = AppLocalizations.of(context);
  final isTr = Localizations.localeOf(context).languageCode == 'tr';

  final habitType = await showGameSheet<String>(
    context,
    title: isTr ? 'Ekip görevi ekle' : 'Add a team task',
    subtitle: isTr
        ? 'Odadaki herkes bu alışkanlığı takip eder.'
        : 'Everyone in the room tracks this habit.',
    children: (ctx) => [
      GameTile(
        icon: Icons.check_circle_outline_rounded,
        title: l10n.simpleHabitTitle,
        subtitle: l10n.simpleHabitSubtitle,
        onTap: () => Navigator.pop(ctx, 'simple'),
      ),
      const SizedBox(height: 10),
      GameTile(
        icon: Icons.tune_rounded,
        title: l10n.advancedHabit,
        subtitle: l10n.advancedHabitSubtitle,
        onTap: () => Navigator.pop(ctx, 'advanced'),
      ),
    ],
  );

  if (habitType == null || !context.mounted) return;

  final Habit? createdHabit = habitType == 'simple'
      ? await Navigator.of(context).push<Habit>(
          MaterialPageRoute(
            builder: (_) => const SimpleHabitWizardScreen(),
          ),
        )
      : await Navigator.of(context).push<Habit>(
          MaterialPageRoute(
            builder: (_) => const AdvancedHabitWizardScreen(),
          ),
        );

  if (createdHabit != null && context.mounted) {
    await RoomService.instance.addHabitToRoom(roomId, createdHabit);
    if (context.mounted) {
      final l10nCtx = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10nCtx.addedToRoomSnackbar(createdHabit.title)),
        ),
      );
    }
  }
}

// _MemberProgressTile removed — replaced by RoomLeaderboard widget.

// ─── Nudge Banner ────────────────────────────────────────

class _NudgeBanner extends StatelessWidget {
  const _NudgeBanner({required this.roomId});
  final String roomId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return StreamBuilder<List<RoomNudge>>(
      stream: RoomService.instance.streamMyNudges(roomId),
      builder: (ctx, snap) {
        return ListenableBuilder(
          listenable: Moderation.instance,
          builder: (context, _) => Column(
            children: [
              for (final nudge in snap.data ?? const <RoomNudge>[])
                if (!Moderation.instance.isBlocked(nudge.fromUid))
                  _NudgeCard(nudge: nudge, roomId: roomId),
            ],
          ),
        );
      },
    );
  }
}

class _NudgeCard extends StatelessWidget {
  const _NudgeCard({required this.nudge, required this.roomId});
  final RoomNudge nudge;
  final String roomId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: GamePanel(
        radius: 18,
        padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
        child: Row(
          children: [
            RoomAvatar(
              uid: nudge.fromUid,
              name: nudge.fromName,
              url: nudge.fromAvatarUrl,
              size: 34,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isTr
                        ? '${nudge.fromName} seni dürttü'
                        : '${nudge.fromName} nudged you',
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    nudge.message,
                    style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 13,
                        color: theme.colorScheme.onSurfaceVariant),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              icon: Icon(Icons.close_rounded,
                  size: 20, color: theme.colorScheme.onSurfaceVariant),
              onPressed: () =>
                  RoomService.instance.markNudgeRead(roomId, nudge.id),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Notes Feed ───────────────────────────────────────────

class _NotesFeed extends StatefulWidget {
  const _NotesFeed({required this.roomId});
  final String roomId;

  @override
  State<_NotesFeed> createState() => _NotesFeedState();
}

class _NotesFeedState extends State<_NotesFeed> {
  late final _posts = RoomService.instance.streamPosts(widget.roomId);

  @override
  Widget build(BuildContext context) {
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    return StreamBuilder<List<RoomPost>>(
      stream: _posts,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const SizedBox(height: 120);
        }
        return ListenableBuilder(
          listenable: Moderation.instance,
          builder: (context, _) {
            final posts = [
              for (final p in snap.data ?? const <RoomPost>[])
                if (!Moderation.instance.isBlocked(p.authorUid) &&
                    !Moderation.instance.isHidden(p.id))
                  p,
            ];
            if (posts.isEmpty) {
              return GameNotice(
                title: isTr ? 'Duvar henüz boş' : 'The wall is empty',
                message: isTr
                    ? 'İlk notu sen yaz, ekibin burada görsün.'
                    : 'Write the first note for your team.',
              );
            }
            return Column(
              children: [for (final p in posts) _NoteCard(post: p)],
            );
          },
        );
      },
    );
  }
}

class _NoteCard extends StatelessWidget {
  const _NoteCard({required this.post});
  final RoomPost post;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isMine = post.authorUid == FirebaseAuth.instance.currentUser?.uid;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
      child: GamePanel(
        radius: 20,
        padding: const EdgeInsets.fromLTRB(14, 14, 4, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RoomAvatar(
              uid: post.authorUid,
              name: post.authorName,
              url: post.authorAvatarUrl,
              size: 36,
              isMe: isMine,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          post.authorName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _timeAgo(context, post.createdAt),
                        style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 12.5, color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(Moderation.clean(post.content),
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.4)),
                ],
              ),
            ),
            if (isMine)
              IconButton(
                tooltip: AppLocalizations.of(context).deleteButton,
                icon: Icon(Icons.close_rounded,
                    size: 20, color: cs.onSurfaceVariant),
                onPressed: () =>
                    RoomService.instance.deletePost(post.roomId, post.id),
              )
            else
              ModerationMenu(
                roomId: post.roomId,
                authorUid: post.authorUid,
                authorName: post.authorName,
                postId: post.id,
                content: post.content,
              ),
          ],
        ),
      ),
    );
  }

  String _timeAgo(BuildContext context, DateTime dt) {
    final l10n = AppLocalizations.of(context);
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return l10n.justNow;
    if (diff.inMinutes < 60)
      return '${diff.inMinutes} ${l10n.minutesSuffixShort}';
    if (diff.inHours < 24) return '${diff.inHours} ${l10n.hoursSuffixShort}';
    if (diff.inDays < 7) return '${diff.inDays} ${l10n.daysSuffixShort}';
    return '${dt.day}.${dt.month}.${dt.year}';
  }
}

// ─── Ad Banner Widget ───────────────────────────────────────

class _AdBanner extends StatelessWidget {
  const _AdBanner();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: BannerAdWidget(),
    );
  }
}
