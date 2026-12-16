import 'package:flutter/material.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/widgets/wizard_base_widgets.dart';
import '../domain/habit_model.dart';
import '../domain/habit_types.dart';
import '../../rhythm/domain/live_rhythm_model.dart';
import '../../../design_system/nature/nature_form.dart';
import 'widgets/habit_form_parts.dart';
import '../../../design_system/components/nature_date_picker.dart';
import 'package:provider/provider.dart';
import '../../../providers/premium_provider.dart';

/// Basit alışkanlık oluşturma wizard'ı - 5 sayfalı kompakt akış
class SimpleHabitWizardScreen extends StatefulWidget {
  const SimpleHabitWizardScreen({super.key, this.existingHabit});

  /// The habit to change; a new one is made when there is none.
  final Habit? existingHabit;

  @override
  State<SimpleHabitWizardScreen> createState() =>
      _SimpleHabitWizardScreenState();
}

class _SimpleHabitWizardScreenState extends State<SimpleHabitWizardScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Wizard data
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedEmoji = '✅';
  Color _selectedColor = const Color(0xFFA5D6A7);
  String _selectedFrequency = 'daily';
  final Set<int> _weeklyDays = {};
  final Set<int> _monthDays = {};
  int _periodicDays = 2;
  DateTime _startDate = DateTime.now();
  bool _reminderEnabled = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 9, minute: 0);
  RhythmWindow? _selectedRhythmWindow;

  // 5 sayfa:
  // 0: İsim + Açıklama
  // 1: Emoji + Renk
  // 2: Sıklık + Gün seçimi (conditional)
  // 3: Tarih + Hatırlatıcı + Ritim
  // 4: Önizleme
  static const int _totalPages = 5;

  // Renk paleti
  static const List<Color> _colors = [
    Color(0xFF90CAF9),
    Color(0xFFB39DDB),
    Color(0xFFF48FB1),
    Color(0xFFFFCC80),
    Color(0xFFFFF59D),
    Color(0xFFA5D6A7),
    Color(0xFF80CBC4),
    Color(0xFFEF9A9A),
    Color(0xFFBCAAA4),
    Color(0xFF9FA8DA),
  ];

  static const List<String> _quickEmojis = [
    '✅',
    '⭐',
    '💪',
    '🎯',
    '📚',
    '💧',
    '🏃',
    '🧘',
    '💤',
    '🍎',
    '🏋️',
    '🚴',
    '🧠',
    '💊',
    '🌱',
    '☀️',
    '🎨',
    '🎵',
    '✈️',
    '🐶',
    '🎓',
    '💼',
    '💰',
  ];

  @override
  void initState() {
    super.initState();
    final habit = widget.existingHabit;
    if (habit == null) return;
    _nameController.text = habit.title;
    _descriptionController.text = habit.description;
    _selectedEmoji = (habit.emoji ?? '').isEmpty ? '✅' : habit.emoji!;
    _selectedColor = habit.color;
    _selectedFrequency = wizardFrequencyOf(habit) ?? 'daily';
    _weeklyDays.addAll(habit.selectedWeekdays ?? const []);
    _monthDays.addAll(habit.selectedMonthDays ?? const []);
    _periodicDays = habit.periodicDays ?? 2;
    _startDate = habitDay(habit.startDate) ?? DateTime.now();
    _reminderEnabled = habit.reminderEnabled;
    _reminderTime = habit.reminderTime ?? _reminderTime;
    // Chosen already: the wizard does not pick a time of day for it again.
    _selectedRhythmWindow = habit.rhythmWindow;
  }

  bool get _editing => widget.existingHabit != null;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _totalPages - 1) {
      if (_currentPage == 2 &&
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

  void _saveHabit() async {
    if (!mounted) return;
    await _createAndSaveHabit(
      rhythmWindow: context.read<PremiumProvider>().isPremium
          ? _selectedRhythmWindow
          : widget.existingHabit?.rhythmWindow,
      reminderEnabled: _reminderEnabled,
      reminderTime: _reminderEnabled ? _reminderTime : null,
    );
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

  Future<void> _createAndSaveHabit({
    required RhythmWindow? rhythmWindow,
    required bool reminderEnabled,
    required TimeOfDay? reminderTime,
  }) async {
    try {
      final today = DateTime.now();
      final dateStr =
          '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

      String freqText;
      try {
        freqText = _getFrequencyText();
      } catch (e) {
        freqText = mounted ? AppLocalizations.of(context).daily : 'Daily';
      }

      final startDateStr =
          '${_startDate.year}-${_startDate.month.toString().padLeft(2, '0')}-${_startDate.day.toString().padLeft(2, '0')}';

      final habit = Habit(
        id: widget.existingHabit?.id ??
            'habit_${DateTime.now().millisecondsSinceEpoch}',
        title: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        icon: Icons.check_circle,
        emoji: _selectedEmoji,
        color: _selectedColor,
        habitType: HabitType.simple,
        targetCount: 1,
        unit: '',
        currentStreak: 0,
        isCompleted: false,
        progressDate: dateStr,
        frequencyType: _selectedFrequency,
        frequency: freqText,
        selectedWeekdays:
            _selectedFrequency == 'weekly' ? (_weeklyDays.toList()..sort()) : null,
        selectedMonthDays:
            _selectedFrequency == 'monthly' ? _monthDays.toList() : null,
        periodicDays: _selectedFrequency == 'periodic' ? _periodicDays : null,
        startDate: startDateStr,
        reminderEnabled: reminderEnabled,
        reminderTime: reminderTime,
        rhythmWindow: rhythmWindow,
      );

      if (mounted) {
        Navigator.of(context).pop(habit);
      }
    } catch (e, stack) {
      debugPrint('DEBUG: CRITICAL ERROR in _createAndSaveHabit: $e');
      debugPrint(stack.toString());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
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

  bool get _isFrequencyPageValid {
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
      emoji: _currentPage == 0 ? null : _selectedEmoji,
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
          _buildNamePage(),
          _buildEmojiColorPage(),
          _buildFrequencyDaysPage(),
          _buildSchedulePage(),
          _buildPreviewPage(),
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
          EmojiChoice(
            emojis: _quickEmojis,
            selected: _selectedEmoji,
            color: _selectedColor,
            onSelected: (emoji) => setState(() => _selectedEmoji = emoji),
            onMore: _showCustomEmojiInput,
            moreLabel: l10n.customEmoji,
          ),
          FormSection(
            title: l10n.simpleHabitColorTitle,
            child: ColorChoice(
              colors: _colors,
              selected: _selectedColor,
              onSelected: (color) => setState(() => _selectedColor = color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFrequencyDaysPage() {
    final l10n = AppLocalizations.of(context);

    return WizardPage(
      title: l10n.simpleHabitFrequencyTitle,
      subtitle: l10n.simpleHabitFrequencySubtitle,
      bottomWidget: WizardNavigationButtons(
        onNext: _nextPage,
        isNextEnabled: _isFrequencyPageValid,
      ),
      child: FrequencyChoice(
        frequency: _selectedFrequency,
        weeklyDays: _weeklyDays,
        monthDays: _monthDays,
        periodicDays: _periodicDays,
        color: _selectedColor,
        onFrequency: (value) => setState(() => _selectedFrequency = value),
        onPeriodicDays: (days) => setState(() => _periodicDays = days),
        onDays: () => setState(() {}),
      ),
    );
  }

  Widget _buildSchedulePage() {
    final l10n = AppLocalizations.of(context);
    final today = DateTime.now();
    final quickDates = [
      (today, l10n.today),
      (today.add(const Duration(days: 1)), l10n.tomorrow),
      (today.add(const Duration(days: 7)), l10n.nextWeek),
    ];
    final other =
        !quickDates.any((date) => DateUtils.isSameDay(date.$1, _startDate));

    return WizardPage(
      title: l10n.simpleHabitStartDateTitle,
      subtitle: l10n.simpleHabitStartDateSubtitle,
      bottomWidget: WizardNavigationButtons(onNext: _nextPage),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (date, label) in quickDates)
                ChoicePill(
                  label: label,
                  color: _selectedColor,
                  selected: DateUtils.isSameDay(date, _startDate),
                  onTap: () => setState(() => _startDate = date),
                ),
              ChoicePill(
                icon: Icons.calendar_today_rounded,
                label: other
                    ? MaterialLocalizations.of(context)
                        .formatShortMonthDay(_startDate)
                    : (_isTr ? 'Tarih seç' : 'Pick a date'),
                color: _selectedColor,
                selected: other,
                onTap: () async {
                  final picked = await pickNatureDate(
                    context: context,
                    initialDate: _startDate,
                    firstDate: _startDate.isBefore(DateTime.now())
                        ? _startDate
                        : DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) setState(() => _startDate = picked);
                },
              ),
            ],
          ),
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
    final name = _nameController.text.trim();
    final description = _descriptionController.text.trim();
    final words = MaterialLocalizations.of(context);

    return WizardPage(
      title: name.isEmpty ? l10n.habitNamePlaceholder : name,
      subtitle:
          description.isEmpty ? l10n.simpleHabitPreviewSubtitle : description,
      bottomWidget: WizardNavigationButtons(
        onNext: () => _saveHabit(),
        nextLabel: _editing ? l10n.saveChanges : l10n.createHabit,
        isLastStep: true,
      ),
      child: FactList(
        facts: [
          (
            l10n.frequency,
            frequencyFact(l10n, _selectedFrequency, _weeklyDays, _monthDays,
                _periodicDays),
            () => _goTo(2)
          ),
          (l10n.startsOn, words.formatFullDate(_startDate), () => _goTo(3)),
          (
            l10n.reminder,
            _reminderEnabled
                ? _reminderTime.format(context)
                : l10n.reminderDisabled,
            () => _goTo(3)
          ),
          if (_selectedRhythmWindow case final window?)
            (
              l10n.rhythmWindowStepTitle,
              rhythmWindowName(l10n, window),
              () => _goTo(3)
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
