import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../design_system/components/pressable_scale.dart';
import '../../../design_system/theme/theme_variations.dart';
import '../../../services/premium_manager.dart';
import '../../../ui/premium_gate.dart';
import '../../finance/data/finance_category_repository.dart';
import '../../finance/data/transaction_repository.dart';
import '../../finance/finance_wizard_screen.dart';
import '../../habit/domain/daily_task_model.dart';
import '../../habit/domain/daily_task_repository.dart';
import '../../habit/domain/habit_model.dart';
import '../../habit/domain/habit_repository.dart';
import '../../habit/domain/list_model.dart';
import '../../habit/domain/list_repository.dart';
import '../../habit/presentation/advanced_habit_wizard_screen.dart';
import '../../habit/presentation/simple_habit_wizard_screen.dart';
import '../../habit/presentation/widgets/daily_task_dialog.dart';
import '../../habit/presentation/widgets/list_creation_dialog.dart';
import '../../vision/data/vision_repository.dart';
import '../../vision/presentation/vision_wizard_screen.dart';

/// Available creation actions returned by the quick create modal sheet.
enum QuickCreateAction {
  simpleHabit,
  advancedHabit,
  dailyTask,
  newList,
  vision,
  finance,
}

/// Opens the unified Quick Create sheet from the bottom navbar.
///
/// Returns the selected action and executes navigation using the stable
/// root [context] to prevent deactivated widget lifecycle issues.
Future<void> showQuickCreateSheet(
  BuildContext context, {
  ThemeVariant variant = ThemeVariant.cotton,
}) async {
  final action = await showModalBottomSheet<QuickCreateAction>(
    context: context,
    isScrollControlled: true,
    showDragHandle: false,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.38),
    builder: (ctx) => QuickCreateSheet(variant: variant),
  );

  if (action == null || !context.mounted) return;

  final locale = Localizations.localeOf(context).toString();
  final isTr = locale.startsWith('tr');

  switch (action) {
    case QuickCreateAction.simpleHabit:
      final habit = await Navigator.of(context).push<Habit>(
        MaterialPageRoute(
          builder: (_) => const SimpleHabitWizardScreen(),
        ),
      );
      if (habit != null && context.mounted) {
        await HabitRepository.instance.addHabit(habit);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isTr
                    ? 'Alışkanlık oluşturuldu: ${habit.title}'
                    : 'Habit created: ${habit.title}',
              ),
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),
          );
        }
      }
      break;

    case QuickCreateAction.advancedHabit:
      if (!await requirePremium(context)) return;
      if (!context.mounted) return;
      final habit = await Navigator.of(context).push<Habit>(
        MaterialPageRoute(
          builder: (_) => const AdvancedHabitWizardScreen(),
        ),
      );
      if (habit != null && context.mounted) {
        habit.isAdvanced = true;
        await HabitRepository.instance.addHabit(habit);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isTr
                    ? 'Alışkanlık oluşturuldu: ${habit.title}'
                    : 'Habit created: ${habit.title}',
              ),
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),
          );
        }
      }
      break;

    case QuickCreateAction.dailyTask:
      final result = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (_) => const DailyTaskDialog(),
      );
      if (result != null && context.mounted) {
        final title = (result['title'] as String?)?.trim() ?? '';
        final description = (result['description'] as String?)?.trim() ?? '';
        if (title.isEmpty) return;

        final now = DateTime.now();
        final dayKey =
            '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
        final task = DailyTask(
          id: UniqueKey().toString(),
          title: title,
          description: description,
          dateKey: dayKey,
        );
        await DailyTaskRepository.instance.addTask(task);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isTr
                    ? 'Görev oluşturuldu: $title'
                    : 'Daily task created: $title',
              ),
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),
          );
        }
      }
      break;

    case QuickCreateAction.newList:
      final result = await showDialog<Map<String, dynamic>>(
        context: context,
        builder: (_) => const ListCreationDialog(),
      );
      if (result != null && context.mounted) {
        final title = (result['title'] as String?)?.trim() ?? '';
        if (title.isEmpty) return;

        final newList = AppList(id: UniqueKey().toString(), title: title);
        await ListRepository.instance.addList(newList);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isTr ? 'Liste oluşturuldu: $title' : 'List created: $title',
              ),
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),
          );
        }
      }
      break;

    case QuickCreateAction.vision:
      if (!await requirePremium(context)) return;
      if (!context.mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              VisionWizardScreen(repo: VisionRepository.instance),
        ),
      );
      break;

    case QuickCreateAction.finance:
      final txRepo = TransactionRepository();
      final catRepo = FinanceCategoryRepository();
      await Future.wait([
        txRepo.initialize(),
        catRepo.initialize(),
      ]);
      if (!context.mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => FinanceWizardScreen(
            repo: txRepo,
            catRepo: catRepo,
          ),
        ),
      );
      break;
  }
}

/// Everything that can be created, in one calm sheet. The two daily things
/// come first, the rest is a short list.
class QuickCreateSheet extends StatefulWidget {
  const QuickCreateSheet({
    super.key,
    this.variant = ThemeVariant.cotton,
  });

  final ThemeVariant variant;

  @override
  State<QuickCreateSheet> createState() => _QuickCreateSheetState();
}

class _QuickCreateSheetState extends State<QuickCreateSheet> {
  bool _choosingHabit = false;

  void _pick(QuickCreateAction action) => Navigator.of(context).pop(action);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final still = MediaQuery.disableAnimationsOf(context);

    return PopScope(
      canPop: !_choosingHabit,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _choosingHabit = false);
      },
      child: Container(
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.onSurface.withValues(alpha: .18),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                AnimatedSize(
                  duration: Duration(milliseconds: still ? 0 : 240),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: AnimatedSwitcher(
                    duration: Duration(milliseconds: still ? 0 : 180),
                    layoutBuilder: (current, previous) => Stack(
                      alignment: Alignment.topCenter,
                      children: [...previous, if (current != null) current],
                    ),
                    child: _choosingHabit ? _habitKinds(isTr) : _all(isTr),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _title(String text, {VoidCallback? onBack}) => SizedBox(
        height: 48,
        child: Row(
          children: [
            if (onBack != null)
              Transform.translate(
                offset: const Offset(-12, 0),
                child: IconButton(
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: onBack,
                ),
              ),
            Expanded(
              child: Transform.translate(
                offset: Offset(onBack == null ? 0 : -8, 0),
                child: Text(
                  text,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700, letterSpacing: -.3),
                ),
              ),
            ),
          ],
        ),
      );

  Widget _all(bool isTr) => Column(
        key: const ValueKey('all'),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _title(isTr ? 'Ne eklemek istersin?' : 'What would you like to add?'),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _BigTile(
                  title: isTr ? 'Alışkanlık' : 'Habit',
                  subtitle: isTr ? 'Düzenli bir rutin' : 'A regular routine',
                  picture: const _SproutPainter(),
                  color: const Color(0xFFDDE8D3),
                  onTap: () => setState(() => _choosingHabit = true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _BigTile(
                  title: isTr ? 'Günlük görev' : 'Daily task',
                  subtitle: isTr ? 'Yalnızca bugün için' : 'Just for today',
                  picture: const _NotePainter(),
                  color: const Color(0xFFF3E3C3),
                  onTap: () => _pick(QuickCreateAction.dailyTask),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _Rows(children: [
            _Row(
              icon: Icons.format_list_bulleted_rounded,
              title: isTr ? 'Liste' : 'List',
              subtitle: isTr
                  ? 'İlgili işleri bir arada tut'
                  : 'Keep related items together',
              onTap: () => _pick(QuickCreateAction.newList),
            ),
            _Row(
              icon: Icons.account_balance_wallet_outlined,
              title: isTr ? 'Gelir veya gider' : 'Income or expense',
              subtitle: isTr ? 'Bütçene kaydet' : 'Add it to your budget',
              onTap: () => _pick(QuickCreateAction.finance),
            ),
            _Row(
              icon: Icons.landscape_outlined,
              title: isTr ? 'Vizyon' : 'Vision',
              subtitle: isTr
                  ? 'Büyük hedefini bir görselle sabitle'
                  : 'Pin a big goal with a picture',
              plus: true,
              onTap: () => _pick(QuickCreateAction.vision),
            ),
          ]),
        ],
      );

  Widget _habitKinds(bool isTr) => Column(
        key: const ValueKey('habit'),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _title(
            isTr ? 'Nasıl takip edelim?' : 'How should we track it?',
            onBack: () => setState(() => _choosingHabit = false),
          ),
          const SizedBox(height: 8),
          _Rows(children: [
            _Row(
              icon: Icons.check_circle_outline_rounded,
              title: isTr ? 'Yaptım, yapmadım' : 'Done or not',
              subtitle: isTr
                  ? 'Tek dokunuşla işaretle: kitap okumak, erken kalkmak'
                  : 'One tap a day: reading, waking up early',
              onTap: () => _pick(QuickCreateAction.simpleHabit),
            ),
            _Row(
              icon: Icons.speed_rounded,
              title: isTr ? 'Sayı, süre veya adımlar' : 'Number, time or steps',
              subtitle: isTr
                  ? 'Bir hedefe doğru ilerle: 2 litre su, 20 dakika yoga'
                  : 'Work towards a target: 2 litres of water, 20 minutes of yoga',
              plus: true,
              onTap: () => _pick(QuickCreateAction.advancedHabit),
            ),
          ]),
        ],
      );
}

class _BigTile extends StatelessWidget {
  const _BigTile({
    required this.title,
    required this.subtitle,
    required this.picture,
    required this.color,
    required this.onTap,
  });
  final String title;
  final String subtitle;
  final CustomPainter picture;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    return Semantics(
      button: true,
      child: PressableScale(
        scale: .97,
        onTap: onTap,
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(22),
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: cs.onSurface.withValues(alpha: .08)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: 104,
                color: isDark
                    ? Color.lerp(color, const Color(0xFF1B201C), .72)
                    : color,
                child: ClipRect(child: CustomPaint(painter: picture)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 13, color: cs.onSurfaceVariant),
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

class _Rows extends StatelessWidget {
  const _Rows({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: cs.onSurface.withValues(alpha: .08)),
      ),
      child: Column(
        children: [
          for (final (i, row) in children.indexed) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: 56,
                color: cs.onSurface.withValues(alpha: .07),
              ),
            row,
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.plus = false,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  /// Part of Mira Plus; only said to those who do not have it.
  final bool plus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Icon(icon, size: 24, color: cs.primary),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontSize: 15.5, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 13, height: 1.3, color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            if (plus && !PremiumManager.instance.isPremium)
              Padding(
                padding: const EdgeInsets.only(left: 10),
                child: Text(
                  'Plus',
                  style: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A young plant in a pot.
class _SproutPainter extends CustomPainter {
  const _SproutPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height);
    final s = size.height / 104;
    Offset p(double x, double y) => c + Offset(x, y) * s;
    final leaf = Paint()..color = const Color(0xFF7E9C74);
    final leafDark = Paint()..color = const Color(0xFF5F7F5B);

    canvas.drawCircle(
        p(34, -74), 11 * s, Paint()..color = const Color(0xFFE9C56F));
    canvas.drawPath(
      Path()
        ..moveTo(p(0, -34).dx, p(0, -34).dy)
        ..quadraticBezierTo(
            p(-3, -56).dx, p(-3, -56).dy, p(1, -74).dx, p(1, -74).dy),
      Paint()
        ..color = const Color(0xFF5F7F5B)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 3 * s,
    );
    void blade(Offset from, Offset bend1, Offset tip, Offset bend2, Paint f) =>
        canvas.drawPath(
          Path()
            ..moveTo(from.dx, from.dy)
            ..quadraticBezierTo(bend1.dx, bend1.dy, tip.dx, tip.dy)
            ..quadraticBezierTo(bend2.dx, bend2.dy, from.dx, from.dy),
          f,
        );
    blade(p(-1, -54), p(-12, -74), p(-31, -70), p(-24, -50), leaf);
    blade(p(-1, -47), p(10, -64), p(27, -58), p(20, -42), leafDark);
    blade(p(1, -72), p(-8, -84), p(3, -97), p(13, -84), leaf);
    canvas.drawPath(
      Path()
        ..moveTo(p(-19, -30).dx, p(-19, -30).dy)
        ..lineTo(p(19, -30).dx, p(19, -30).dy)
        ..lineTo(p(14, 2).dx, p(14, 2).dy)
        ..lineTo(p(-14, 2).dx, p(-14, 2).dy)
        ..close(),
      Paint()..color = const Color(0xFFC98263),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromPoints(p(-22, -37), p(22, -27)), Radius.circular(3 * s)),
      Paint()..color = const Color(0xFFD9967A),
    );
  }

  @override
  bool shouldRepaint(_SproutPainter old) => false;
}

/// A sheet of paper with two things done and one to go.
class _NotePainter extends CustomPainter {
  const _NotePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.height / 104;
    canvas.translate(size.width / 2, size.height);
    canvas.scale(s);
    canvas.rotate(-.06);
    RRect box(double l, double t, double r, double b, double radius) =>
        RRect.fromLTRBR(l, t, r, b, Radius.circular(radius));
    canvas.drawRRect(box(-31, -80, 37, 20, 8),
        Paint()..color = const Color(0xFFD9B978));
    canvas.drawRRect(box(-35, -84, 33, 20, 8),
        Paint()..color = const Color(0xFFFFFCF5));
    final line = Paint()..color = const Color(0xFFD8CDB8);
    final tick = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 2.2;
    for (final (i, width) in [30.0, 22.0, 26.0].indexed) {
      final y = -70.0 + i * 22;
      final done = i < 2;
      canvas.drawRRect(
        box(-27, y, -14, y + 13, 4),
        Paint()
          ..color = Color(done ? 0xFF7E9C74 : 0xFFD8CDB8)
          ..style = done ? PaintingStyle.fill : PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      if (done) {
        canvas.drawPath(
          Path()
            ..moveTo(-23.6, y + 6.6)
            ..lineTo(-21.3, y + 9)
            ..lineTo(-17.2, y + 4.2),
          tick,
        );
      }
      canvas.drawRRect(box(-7, y + 4, -7 + width, y + 9, 2.5), line);
    }
    // Pencil
    canvas.translate(43, -22);
    canvas.rotate(.5);
    canvas.drawRRect(
        box(-4, -46, 4, 10, 2), Paint()..color = const Color(0xFFCC7A5C));
    canvas.drawPath(
      Path()
        ..moveTo(-4, 9)
        ..lineTo(4, 9)
        ..lineTo(0, 19)
        ..close(),
      Paint()..color = const Color(0xFF5B4B3F),
    );
  }

  @override
  bool shouldRepaint(_NotePainter old) => false;
}
