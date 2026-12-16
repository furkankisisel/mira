import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/widgets/wizard_base_widgets.dart';
import '../../../design_system/nature/nature.dart';
import '../domain/habit_model.dart';
import '../domain/habit_types.dart';
import '../domain/subtask_model.dart';
import '../../rhythm/domain/live_rhythm_model.dart';
import '../../../design_system/nature/nature_form.dart';
import 'widgets/habit_form_parts.dart';
import '../../../design_system/components/nature_date_picker.dart';
import 'package:provider/provider.dart';
import '../../../providers/premium_provider.dart';

/// Gelişmiş alışkanlık oluşturma wizard'ı - 6 sayfalı kompakt akış
class AdvancedHabitWizardScreen extends StatefulWidget {
  const AdvancedHabitWizardScreen({super.key, this.existingHabit});

  /// The habit to change; a new one is made when there is none.
  final Habit? existingHabit;

  @override
  State<AdvancedHabitWizardScreen> createState() =>
      _AdvancedHabitWizardScreenState();
}

class _AdvancedHabitWizardScreenState extends State<AdvancedHabitWizardScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Wizard data
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _targetController = TextEditingController(text: '1');
  final _unitController = TextEditingController();

  HabitType _habitType = HabitType.numerical;
  String _selectedEmoji = '🎯';
  Color _selectedColor = const Color(0xFFA5D6A7);
  String _selectedFrequency = 'daily';
  final Set<int> _weeklyDays = {};
  final Set<int> _monthDays = {};
  int _periodicDays = 2;
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;
  bool _reminderEnabled = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 9, minute: 0);
  RhythmWindow? _selectedRhythmWindow;

  NumericalTargetType _numericalTargetType = NumericalTargetType.minimum;
  final TimerTargetType _timerTargetType = TimerTargetType.minimum;
  Duration _timerDuration = const Duration(minutes: 30);

  final List<TextEditingController> _subtaskControllers = [];

  /// The ids of the subtasks that were there already, so their days stay.
  final Map<TextEditingController, String> _subtaskIds = {};

  // 6 sayfa:
  // 0: Tip seçimi
  // 1: İsim + Açıklama
  // 2: Emoji + Renk (birleşik)
  // 3: Hedef + Sıklık + Gün seçimi
  // 4: Tarih aralığı + Hatırlatıcı
  // 5: Önizleme
  static const int _totalPages = 6;

  static const List<Color> _colors = [
    Color(0xFFEF9A9A),
    Color(0xFFF48FB1),
    Color(0xFFCE93D8),
    Color(0xFFB39DDB),
    Color(0xFF9FA8DA),
    Color(0xFF90CAF9),
    Color(0xFF81D4FA),
    Color(0xFF80CBC4),
    Color(0xFFA5D6A7),
    Color(0xFFC5E1A5),
    Color(0xFFFFCC80),
    Color(0xFFFFAB91),
  ];

  static const List<String> _quickEmojis = [
    '🎯', '📊', '⏱️', '✅', '💪', '🏃', '📚', '💧', '🧘', '💤', '🍎', '🏋️',
    '🧠', '💊', '🌱', '☀️', '🎨', '🎵', '🎬', '✈️', '🐶', '🎓', '💼', '💰',
    '✨', '🚀', '💡', '🔥', '📈', '🏠', '🌊', '🌈', '🎮', '🎬', '🍕', '🛒', '🎁', '🔔'
  ];

  @override
  void initState() {
    super.initState();
    final habit = widget.existingHabit;
    if (habit == null) {
      _subtaskControllers.add(TextEditingController());
      return;
    }
    _habitType = habit.habitType == HabitType.simple
        ? HabitType.numerical
        : habit.habitType;
    _nameController.text = habit.title;
    _descriptionController.text = habit.description;
    _targetController.text = '${habit.targetCount}';
    _unitController.text = habit.unit ?? '';
    _selectedEmoji = (habit.emoji ?? '').isEmpty ? '🎯' : habit.emoji!;
    _selectedColor = habit.color;
    _selectedFrequency = wizardFrequencyOf(habit) ?? 'daily';
    _weeklyDays.addAll(habit.selectedWeekdays ?? const []);
    _monthDays.addAll(habit.selectedMonthDays ?? const []);
    _periodicDays = habit.periodicDays ?? 2;
    _startDate = habitDay(habit.startDate) ?? DateTime.now();
    _endDate = habitDay(habit.endDate);
    _reminderEnabled = habit.reminderEnabled;
    _reminderTime = habit.reminderTime ?? _reminderTime;
    _selectedRhythmWindow = habit.rhythmWindow;
    _numericalTargetType = habit.numericalTargetType;
    if (habit.habitType == HabitType.timer) {
      _timerDuration = Duration(minutes: habit.targetCount.clamp(1, 24 * 60));
    }
    for (final subtask in habit.subtasks) {
      final controller = TextEditingController(text: subtask.title);
      _subtaskControllers.add(controller);
      _subtaskIds[controller] = subtask.id;
    }
    if (_subtaskControllers.isEmpty) {
      _subtaskControllers.add(TextEditingController());
    }
  }

  bool get _editing => widget.existingHabit != null;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _targetController.dispose();
    _unitController.dispose();
    for (final c in _subtaskControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _totalPages - 1) {
      if (_currentPage == 3 &&
          !_editing &&
          _selectedRhythmWindow == null) {
        final optimalWindow = _determineOptimalRhythmWindow();
        final optimalTime = _determineOptimalReminderTime(optimalWindow);
        setState(() {
          _selectedRhythmWindow = optimalWindow;
          _reminderEnabled = true;
          _reminderTime = optimalTime;
        });
      }

      _pageController.animateToPage(
        _currentPage + 1,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  RhythmWindow _determineOptimalRhythmWindow() {
    final title = _nameController.text.toLowerCase();

    if (title.contains('medita') ||
        title.contains('yat') ||
        title.contains('günlük') ||
        title.contains('journal') ||
        title.contains('uyku') ||
        title.contains('gece')) {
      return RhythmWindow.reflection;
    }
    if (title.contains('spor') ||
        title.contains('egzersiz') ||
        title.contains('koş') ||
        title.contains('yürü') ||
        title.contains('fitness') ||
        title.contains('workout')) {
      return RhythmWindow.energy;
    }
    if (title.contains('oku') ||
        title.contains('öğren') ||
        title.contains('çalış') ||
        title.contains('study') ||
        title.contains('kod') ||
        title.contains('program')) {
      return RhythmWindow.focus;
    }
    return RhythmWindow.light;
  }

  TimeOfDay _determineOptimalReminderTime(RhythmWindow window) {
    switch (window) {
      case RhythmWindow.focus:
        return const TimeOfDay(hour: 9, minute: 0);
      case RhythmWindow.energy:
        return const TimeOfDay(hour: 14, minute: 0);
      case RhythmWindow.light:
        return const TimeOfDay(hour: 17, minute: 0);
      case RhythmWindow.reflection:
        return const TimeOfDay(hour: 21, minute: 0);
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.animateToPage(
        _currentPage - 1,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _saveHabit() async {
    final today = DateTime.now();
    final dateStr =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

    int targetCount = 1;
    if (_habitType == HabitType.numerical) {
      targetCount = int.tryParse(_targetController.text) ?? 1;
    } else if (_habitType == HabitType.timer) {
      targetCount = _timerDuration.inMinutes;
    }

    List<Subtask>? subtasks;
    if (_habitType == HabitType.subtasks) {
      subtasks = _subtaskControllers
          .where((c) => c.text.trim().isNotEmpty)
          .map(
            (c) => Subtask(
              id: _subtaskIds[c] ??
                  'subtask_${DateTime.now().millisecondsSinceEpoch}_${_subtaskControllers.indexOf(c)}',
              title: c.text.trim(),
            ),
          )
          .toList();
    }

    final habit = Habit(
      id: widget.existingHabit?.id ??
          'habit_${DateTime.now().millisecondsSinceEpoch}',
      title: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      icon: Icons.auto_graph,
      emoji: _selectedEmoji,
      color: _selectedColor,
      habitType: _habitType,
      targetCount: targetCount,
      unit:
          _habitType == HabitType.numerical ? _unitController.text.trim() : '',
      currentStreak: 0,
      isCompleted: false,
      progressDate: dateStr,
      frequencyType: _selectedFrequency,
      frequency: _getFrequencyText(),
      selectedWeekdays:
          _selectedFrequency == 'weekly' ? (_weeklyDays.toList()..sort()) : null,
      selectedMonthDays:
          _selectedFrequency == 'monthly' ? _monthDays.toList() : null,
      periodicDays: _selectedFrequency == 'periodic' ? _periodicDays : null,
      startDate:
          '${_startDate.year}-${_startDate.month.toString().padLeft(2, '0')}-${_startDate.day.toString().padLeft(2, '0')}',
      endDate: _endDate != null
          ? '${_endDate!.year}-${_endDate!.month.toString().padLeft(2, '0')}-${_endDate!.day.toString().padLeft(2, '0')}'
          : null,
      reminderEnabled: _reminderEnabled,
      reminderTime: _reminderEnabled ? _reminderTime : null,
      numericalTargetType: _numericalTargetType,
      timerTargetType: _timerTargetType,
      subtasks: subtasks ?? [],
      subtasksLog: widget.existingHabit?.subtasksLog,
      rhythmWindow: context.read<PremiumProvider>().isPremium
          ? _selectedRhythmWindow
          : widget.existingHabit?.rhythmWindow,
    )..isAdvanced = true;

    Navigator.pop(context, habit);
  }

  String _getFrequencyText() {
    final l10n = AppLocalizations.of(context);
    switch (_selectedFrequency) {
      case 'daily':
        return l10n.daily;
      case 'weekly':
        return l10n.weekly;
      case 'monthly':
        return l10n.monthly;
      case 'periodic':
        return l10n.everyXDays(_periodicDays);
      default:
        return l10n.daily;
    }
  }

  bool get _isTargetFrequencyPageValid {
    if (_habitType == HabitType.numerical) {
      if ((int.tryParse(_targetController.text) ?? 0) <= 0) return false;
    }
    if (_habitType == HabitType.subtasks) {
      if (!_subtaskControllers.any((c) => c.text.trim().isNotEmpty))
        return false;
    }
    // gün seçimi validasyonu
    if (_selectedFrequency == 'weekly') return _weeklyDays.isNotEmpty;
    if (_selectedFrequency == 'monthly') return _monthDays.isNotEmpty;
    return true;
  }

  void _goTo(int page) => _pageController.animateToPage(
        page,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );

  bool get _isTr => Localizations.localeOf(context).languageCode == 'tr';

  @override
  Widget build(BuildContext context) {
    return WizardScaffold(
      currentStep: _currentPage,
      totalSteps: _totalPages,
      color: _selectedColor,
      emoji: _currentPage < 2 ? null : _selectedEmoji,
      onBack: _previousPage,
      onClose: () => Navigator.pop(context),
      child: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (index) {
          FocusManager.instance.primaryFocus?.unfocus();
          setState(() {
            _currentPage = index;
          });
        },
        children: [
          // 0: Tip seçimi
          _buildTypePage(),

          // 1: İsim + Açıklama
          _buildNamePage(),

          // 2: Emoji + Renk
          _buildEmojiColorPage(),

          // 3: Hedef + Sıklık + Gün seçimi
          _buildTargetFrequencyPage(),

          // 4: Tarih aralığı + Hatırlatıcı
          _buildSchedulePage(),

          // 5: Önizleme
          _buildPreviewPage(),
        ],
      ),
    );
  }

  Widget _buildTypePage() {
    final l10n = AppLocalizations.of(context);
    Widget icon(IconData icon) => Icon(icon,
        size: 26, color: NaturePalette(context).text(_selectedColor));

    return WizardPage(
      title: _isTr ? 'Nasıl takip edeceksin?' : l10n.howToTrackHabit,
      bottomWidget: WizardNavigationButtons(onNext: _nextPage),
      child: ChoiceList<HabitType>(
        color: _selectedColor,
        selected: _habitType,
        onSelected: (type) => setState(() => _habitType = type),
        choices: [
          FormChoice(HabitType.numerical, l10n.numericalType,
              detail: l10n.numericTypeDesc, leading: icon(Icons.tag_rounded)),
          FormChoice(HabitType.timer, l10n.timer,
              detail: l10n.timerTracking, leading: icon(Icons.timer_outlined)),
          FormChoice(HabitType.simple, l10n.checkboxType,
              detail: l10n.checkboxTypeDesc,
              leading: icon(Icons.task_alt_rounded)),
          FormChoice(HabitType.subtasks, l10n.subtasks,
              detail: l10n.multipleSubItems,
              leading: icon(Icons.checklist_rounded)),
        ],
      ),
    );
  }

  Widget _buildNamePage() {
    final l10n = AppLocalizations.of(context);
    final isValid = _nameController.text.trim().isNotEmpty;

    return WizardPage(
      title: l10n.simpleHabitNameTitle,
      subtitle: l10n.simpleHabitNameSubtitle,
      bottomWidget: WizardNavigationButtons(
        onNext: _nextPage,
        isNextEnabled: isValid,
      ),
      child: HabitNameFields(
        name: _nameController,
        description: _descriptionController,
        color: _selectedColor,
        onChanged: () => setState(() {}),
        onIdea: (emoji) => setState(() => _selectedEmoji = emoji),
        onSubmitted: () {
          if (isValid) _nextPage();
        },
      ),
    );
  }

  Widget _buildEmojiColorPage() {
    final l10n = AppLocalizations.of(context);

    return WizardPage(
      title: l10n.simpleHabitEmojiTitle,
      subtitle: l10n.simpleHabitEmojiSubtitle,
      bottomWidget: WizardNavigationButtons(onNext: _nextPage),
      child: Column(
        children: [
          // The colours first: the emojis are many.
          ColorChoice(
            colors: _colors,
            selected: _selectedColor,
            onSelected: (color) => setState(() => _selectedColor = color),
          ),
          const SizedBox(height: 18),
          EmojiChoice(
            emojis: _quickEmojis.toSet().toList(),
            selected: _selectedEmoji,
            color: _selectedColor,
            onSelected: (emoji) => setState(() => _selectedEmoji = emoji),
            onMore: _showCustomEmojiInput,
            moreLabel: l10n.customEmoji,
          ),
        ],
      ),
    );
  }

  Widget _buildTargetFrequencyPage() {
    final l10n = AppLocalizations.of(context);
    final target = _buildTargetSection();
    final frequency = FrequencyChoice(
      frequency: _selectedFrequency,
      weeklyDays: _weeklyDays,
      monthDays: _monthDays,
      periodicDays: _periodicDays,
      color: _selectedColor,
      onFrequency: (value) => setState(() => _selectedFrequency = value),
      onPeriodicDays: (days) => setState(() => _periodicDays = days),
      onDays: () => setState(() {}),
    );

    return WizardPage(
      title: target == null
          ? l10n.simpleHabitFrequencyTitle
          : (_isTr ? 'Hedefin ne olsun?' : 'What is your goal?'),
      subtitle: target == null ? l10n.simpleHabitFrequencySubtitle : null,
      bottomWidget: WizardNavigationButtons(
        onNext: _nextPage,
        isNextEnabled: _isTargetFrequencyPageValid,
      ),
      child: target == null
          ? frequency
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                target,
                FormSection(
                  title: l10n.simpleHabitFrequencyTitle,
                  child: frequency,
                ),
              ],
            ),
    );
  }

  Widget? _buildTargetSection() {
    final l10n = AppLocalizations.of(context);

    switch (_habitType) {
      case HabitType.numerical:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (type, label) in [
                  (NumericalTargetType.minimum, l10n.atLeast),
                  (NumericalTargetType.exact, l10n.exact),
                  (NumericalTargetType.maximum, l10n.atMost),
                ])
                  ChoicePill(
                    label: label,
                    color: _selectedColor,
                    selected: _numericalTargetType == type,
                    onTap: () => setState(() => _numericalTargetType = type),
                  ),
              ],
            ),
            const SizedBox(height: 22),
            NumberStepper(
              value: int.tryParse(_targetController.text) ?? 0,
              label: _targetController.text,
              controller: _targetController,
              max: 999999,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            LineField(
              controller: _unitController,
              hint: l10n.customUnitHint,
              color: _selectedColor,
            ),
          ],
        );

      case HabitType.timer:
        final minutes = _timerDuration.inMinutes;
        return Column(
          children: [
            NumberStepper(
              value: minutes,
              label: '$minutes ${l10n.minLabel}',
              min: 1,
              max: 24 * 60 - 1,
              step: minutes >= 10 ? 5 : 1,
              onChanged: (value) =>
                  setState(() => _timerDuration = Duration(minutes: value)),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final value in const [10, 20, 30, 45, 60])
                  ChoicePill(
                    label: '$value',
                    color: _selectedColor,
                    selected: minutes == value,
                    onTap: () => setState(
                        () => _timerDuration = Duration(minutes: value)),
                  ),
              ],
            ),
          ],
        );

      case HabitType.subtasks:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (index, controller) in _subtaskControllers.indexed)
              Row(
                key: ObjectKey(controller),
                children: [
                  Expanded(
                    child: LineField(
                      controller: controller,
                      hint: l10n.subtaskIndex(index + 1),
                      color: _selectedColor,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  if (_subtaskControllers.length > 1)
                    IconButton(
                      tooltip: l10n.delete,
                      icon: Icon(Icons.close_rounded,
                          size: 22, color: NaturePalette(context).muted),
                      onPressed: () {
                        setState(() => _subtaskControllers.removeAt(index));
                        // Its field is still on the screen until then.
                        WidgetsBinding.instance
                            .addPostFrameCallback((_) => controller.dispose());
                      },
                    ),
                ],
              ),
            const SizedBox(height: 16),
            ChoicePill(
              icon: Icons.add_rounded,
              label: l10n.addSubtask,
              color: _selectedColor,
              onTap: () => setState(
                  () => _subtaskControllers.add(TextEditingController())),
            ),
          ],
        );

      default: // Only done or not done.
        return null;
    }
  }

  Widget _buildSchedulePage() {
    final l10n = AppLocalizations.of(context);
    final words = MaterialLocalizations.of(context);

    return WizardPage(
      title: l10n.simpleHabitStartDateTitle,
      subtitle: l10n.simpleHabitStartDateSubtitle,
      bottomWidget: WizardNavigationButtons(onNext: _nextPage),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FactList(
            facts: [
              (
                l10n.startDate,
                words.formatFullDate(_startDate),
                () async {
                  final picked = await pickNatureDate(
                    context: context,
                    initialDate: _startDate,
                    firstDate: _startDate.isBefore(DateTime.now()
                            .subtract(const Duration(days: 30)))
                        ? _startDate
                        : DateTime.now().subtract(const Duration(days: 30)),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) setState(() => _startDate = picked);
                }
              ),
              (
                l10n.endDate,
                _endDate == null
                    ? l10n.durationIndefinite
                    : words.formatFullDate(_endDate!),
                () async {
                  final picked = await pickNatureDate(
                    context: context,
                    initialDate:
                        _endDate ?? _startDate.add(const Duration(days: 30)),
                    firstDate: _startDate,
                    lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
                  );
                  if (picked != null) setState(() => _endDate = picked);
                }
              ),
            ],
          ),
          if (_endDate != null) ...[
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: ChoicePill(
                icon: Icons.all_inclusive_rounded,
                label: l10n.durationIndefinite,
                color: _selectedColor,
                onTap: () => setState(() => _endDate = null),
              ),
            ),
          ],
          TimeChoice(
            title: l10n.simpleHabitReminderTitle,
            offText: l10n.reminderDisabled,
            enabled: _reminderEnabled,
            time: _reminderTime,
            color: _selectedColor,
            onEnabled: (on) => setState(() => _reminderEnabled = on),
            onTime: (time) => setState(() => _reminderTime = time),
          ),
          RhythmWindowChoice(
            selected: _selectedRhythmWindow,
            color: _selectedColor,
            onSelected: (window) =>
                setState(() => _selectedRhythmWindow = window),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewPage() {
    final l10n = AppLocalizations.of(context);

    String targetText = '';
    if (_habitType == HabitType.numerical) {
      final unit = _unitController.text.trim();
      targetText = '${_targetController.text} ${unit.isNotEmpty ? unit : ''}';
    } else if (_habitType == HabitType.timer) {
      targetText = '${_timerDuration.inMinutes} ${l10n.minLabel}';
    } else if (_habitType == HabitType.subtasks) {
      final count =
          _subtaskControllers.where((c) => c.text.trim().isNotEmpty).length;
      targetText = Localizations.localeOf(context).languageCode == 'tr'
          ? '$count alt görev'
          : '$count subtasks';
    }

    final name = _nameController.text.trim();
    final description = _descriptionController.text.trim();
    final words = MaterialLocalizations.of(context);

    return WizardPage(
      title: name.isEmpty ? l10n.habitNamePlaceholder : name,
      subtitle:
          description.isEmpty ? l10n.simpleHabitPreviewSubtitle : description,
      bottomWidget: WizardNavigationButtons(
        onNext: _saveHabit,
        nextLabel: _editing ? l10n.saveChanges : l10n.createHabit,
        isLastStep: true,
      ),
      child: FactList(
        facts: [
          if (targetText.isNotEmpty)
            (
              _isTr ? 'Hedef' : 'Goal',
              _habitType == HabitType.numerical
                  ? '${switch (_numericalTargetType) {
                      NumericalTargetType.minimum => l10n.atLeast,
                      NumericalTargetType.exact => l10n.exact,
                      NumericalTargetType.maximum => l10n.atMost,
                    }} ${targetText.trim()}'
                  : targetText,
              () => _goTo(3)
            ),
          (
            l10n.frequency,
            frequencyFact(l10n, _selectedFrequency, _weeklyDays, _monthDays,
                _periodicDays),
            () => _goTo(3)
          ),
          (
            l10n.startsOn,
            _endDate == null
                ? words.formatFullDate(_startDate)
                : '${words.formatMediumDate(_startDate)} – '
                    '${words.formatMediumDate(_endDate!)}',
            () => _goTo(4)
          ),
          (
            l10n.reminder,
            _reminderEnabled
                ? _reminderTime.format(context)
                : l10n.reminderDisabled,
            () => _goTo(4)
          ),
          if (_selectedRhythmWindow case final window?)
            (
              l10n.rhythmWindowStepTitle,
              rhythmWindowName(l10n, window),
              () => _goTo(4)
            ),
        ],
      ),
    );
  }

  Future<void> _showCustomEmojiInput() async {
    String? customEmoji;
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context).customEmoji),
        content: TextField(
          autofocus: true,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 32),
          decoration: InputDecoration(
            hintText: '😀',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
          onChanged: (value) {
            if (value.characters.isNotEmpty) {
              customEmoji = value.characters.first;
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context).cancel),
          ),
          FilledButton(
            onPressed: () {
              if (customEmoji != null) {
                setState(() => _selectedEmoji = customEmoji!);
              }
              Navigator.pop(context);
            },
            child: Text(AppLocalizations.of(context).select),
          ),
        ],
      ),
    );
  }
}
