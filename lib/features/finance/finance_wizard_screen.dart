import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../core/utils/emoji_presets.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/widgets/wizard_base_widgets.dart';
import '../../ui/widgets/wizard_scenes.dart';
import '../../design_system/nature/nature.dart';
import 'data/finance_category.dart';
import 'data/finance_category_repository.dart';
import 'data/transaction_model.dart';
import 'data/transaction_repository.dart';
import '../../design_system/nature/nature_form.dart';
import '../../design_system/nature/nature_sheet.dart';
import '../../design_system/components/nature_date_picker.dart';

/// Finans işlemi oluşturma wizard'ı - Cotton Design System 4 adımlı akış
class FinanceWizardScreen extends StatefulWidget {
  const FinanceWizardScreen({
    super.key,
    required this.repo,
    required this.catRepo,
    this.initialType = TransactionType.expense,
    this.existing,
  });

  final TransactionRepository repo;
  final FinanceCategoryRepository catRepo;
  final TransactionType initialType;
  final FinanceTransaction? existing;

  @override
  State<FinanceWizardScreen> createState() => _FinanceWizardScreenState();
}

class _FinanceWizardScreenState extends State<FinanceWizardScreen> {
  // An existing one opens with its summary.
  late int _currentPage = widget.existing == null ? 0 : _totalPages - 1;
  late final PageController _pageController =
      PageController(initialPage: _currentPage);

  // Wizard data
  TransactionType _type = TransactionType.expense;
  FinanceCategory? _selectedCategory;
  final _titleCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  bool _isRecurring = false;
  bool _recurringForever = true;
  int _recurringMonths = 12;

  static const int _totalPages = 4;

  Color get _accentColor => _type == TransactionType.income
      ? NaturePalette(context).leaf
      : NaturePalette(context).clay;

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      final tx = widget.existing!;
      _type = tx.type;
      _titleCtrl.text = tx.title;
      _selectedDate = tx.date;
      _isRecurring = tx.isRecurring;
      _recurringForever = tx.recurringForever;
      _recurringMonths = tx.recurringMonths ?? 12;

      try {
        final cats = widget.catRepo.byType(_type);
        if (cats.isNotEmpty && tx.categoryId != null) {
          _selectedCategory = cats.firstWhere(
            (c) => c.id == tx.categoryId,
            orElse: () => cats.first,
          );
        }
      } catch (_) {}
    } else {
      _type = widget.initialType;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Written the way the locale does, which initState cannot ask for.
    if (_written || widget.existing == null) return;
    _written = true;
    _amountCtrl.text =
        NumberFormat.decimalPattern(Localizations.localeOf(context).toString())
            .format(widget.existing!.amount);
  }

  bool _written = false;

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final tx = widget.existing!;
    final confirmed = await confirmNature(
      context,
      title: _isTr ? 'Bu işlem silinsin mi?' : 'Delete this transaction?',
      detail: tx.title,
      action: l10n.delete,
    );
    if (!confirmed) return;
    await widget.repo.remove(tx.recurrenceId ?? tx.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  void _nextPage() {
    HapticFeedback.lightImpact();
    if (_currentPage < _totalPages - 1) {
      _pageController.animateToPage(
        _currentPage + 1,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _previousPage() {
    HapticFeedback.lightImpact();
    final summary = widget.existing != null && _currentPage == _totalPages - 1;
    if (_currentPage > 0 && !summary) {
      _pageController.animateToPage(
        _currentPage - 1,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    } else {
      Navigator.pop(context);
    }
  }

  double _parsedAmount() {
    final localeName = Localizations.localeOf(context).toString();
    final raw = _amountCtrl.text.trim();
    try {
      final num parsed = NumberFormat.decimalPattern(localeName).parse(raw);
      return parsed.toDouble();
    } catch (_) {
      final normalized = raw
          .replaceAll(RegExp('[^0-9.,-]'), '')
          .replaceAll('.', '')
          .replaceAll(',', '.');
      return double.tryParse(normalized) ?? 0;
    }
  }

  bool get _isTr => Localizations.localeOf(context).languageCode == 'tr';

  void _quickAddAmount(double add) {
    HapticFeedback.selectionClick();
    final current = _parsedAmount();
    final updated = current + add;
    final localeName = Localizations.localeOf(context).toString();
    _amountCtrl.text = NumberFormat.decimalPattern(localeName).format(updated);
    setState(() {});
  }

  Future<void> _saveTransaction() async {
    HapticFeedback.mediumImpact();
    final tx = FinanceTransaction(
      id: widget.existing?.id ?? 'tx_${DateTime.now().millisecondsSinceEpoch}',
      title: _titleCtrl.text.trim().isNotEmpty
          ? _titleCtrl.text.trim()
          : (_selectedCategory?.label(context) ??
              (_isTr ? 'İşlem' : 'Transaction')),
      amount: _parsedAmount(),
      date: _selectedDate,
      type: _type,
      categoryId: _selectedCategory?.id,
      isRecurring: _isRecurring,
      recurringForever: _recurringForever,
      recurringMonths:
          _isRecurring && !_recurringForever ? _recurringMonths : null,
    );

    if (widget.existing != null) {
      await widget.repo.update(tx);
    } else {
      await widget.repo.add(tx);
    }

    if (mounted) {
      Navigator.pop(context, tx);
    }
  }

  /// Name and emoji of a category, the new one or the changed [old] one.
  Future<FinanceCategory?> _categorySheet([FinanceCategory? old]) {
    final l10n = AppLocalizations.of(context);
    final name = TextEditingController(text: old?.label(context));
    var emoji = old?.emoji ?? '🏷️';

    return showNatureSheet<FinanceCategory>(
      context,
      title: old == null ? l10n.newCategory : l10n.editCategory,
      action: old == null ? l10n.create : l10n.update,
      enabled: () => name.text.trim().isNotEmpty,
      onAction: () => FinanceCategory(
        id: old?.id ?? 'user_${DateTime.now().microsecondsSinceEpoch}',
        name: name.text.trim(),
        iconCodePoint: old?.iconCodePoint ?? Icons.category.codePoint,
        emoji: emoji,
        type: old?.type ?? _type,
        colorValue: old?.colorValue ?? _accentColor.toARGB32(),
      ),
      builder: (context, setSheetState) => Column(
        children: [
          Row(
            children: [
              Container(
                width: 62,
                height: 62,
                alignment: Alignment.center,
                decoration:
                    BoxDecoration(shape: BoxShape.circle, color: _accentColor),
                child: Text(emoji,
                    textScaler: TextScaler.noScaling,
                    style: const TextStyle(fontSize: 30)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: LineField(
                  controller: name,
                  hint: l10n.categoryName,
                  color: _accentColor,
                  large: true,
                  onChanged: (_) => setSheetState(() {}),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          EmojiChoice(
            emojis: kEmojiPresets.toSet().toList(),
            selected: emoji,
            color: _accentColor,
            onSelected: (value) => setSheetState(() => emoji = value),
          ),
        ],
      ),
    );
  }

  void _showCategoryActions(BuildContext context, FinanceCategory cat) {
    final l10n = AppLocalizations.of(context);
    final p = NaturePalette(context);
    showNatureSheet<void>(
      context,
      title: cat.label(context),
      builder: (_, __) => Column(
        children: [
          SheetAction(
            icon: Icons.edit_outlined,
            label: l10n.editCategory,
            onTap: () => _editCategory(context, cat),
          ),
          SheetAction(
            icon: Icons.delete_outline_rounded,
            label: l10n.deleteCategoryTitle,
            color: p.text(p.clay),
            onTap: () async {
              final confirmed = await confirmNature(
                context,
                title: l10n.deleteCategoryTitle,
                detail: l10n.deleteCategoryConfirmNamed(cat.label(context)),
                action: l10n.delete,
              );
              if (!confirmed) return;
              await widget.catRepo.remove(cat.id);
              if (!mounted) return;
              setState(() {
                if (_selectedCategory?.id == cat.id) _selectedCategory = null;
              });
            },
          ),
        ],
      ),
    );
  }

  Future<void> _editCategory(BuildContext context, FinanceCategory cat) async {
    final changed = await _categorySheet(cat);
    if (changed == null) return;
    await widget.catRepo.update(changed);
    if (!mounted) return;
    setState(() {
      if (_selectedCategory?.id == changed.id) _selectedCategory = changed;
    });
  }

  void _goTo(int page) => _pageController.animateToPage(
        page,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );

  void _setType(TransactionType type) => setState(() {
        if (_type != type) _selectedCategory = null;
        _type = type;
      });

  @override
  Widget build(BuildContext context) {
    return WizardScaffold(
      currentStep: _currentPage,
      totalSteps: _totalPages,
      color: _accentColor,
      scene: LakeBoatScene(
        income: _type == TransactionType.income,
        amount: _parsedAmount(),
        color: _accentColor,
        emoji: _selectedCategory == null
            ? null
            : (_selectedCategory!.hasEmoji ? _selectedCategory!.emoji : '💰'),
      ),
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
          _buildNameAmountPage(),
          _buildCategoryPage(),
          _buildDateRecurringPage(),
          _buildPreviewPage(),
        ],
      ),
    );
  }

  /// What it was and how much: both above the keyboard, the name first.
  Widget _buildNameAmountPage() {
    final l10n = AppLocalizations.of(context);
    final p = NaturePalette(context);
    final income = _type == TransactionType.income;
    final number = TextStyle(
      fontSize: 56,
      height: 1.1,
      fontWeight: FontWeight.w600,
      letterSpacing: -2.4,
      color: p.ink,
    );
    Widget type(TransactionType type, String label) {
      final on = _type == type;
      return Semantics(
        button: true,
        selected: on,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            HapticFeedback.selectionClick();
            _setType(type);
          },
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AnimatedDefaultTextStyle(
              duration: growTime(context, 220),
              style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                    fontSize: 29,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -.9,
                    color: p.ink.withValues(alpha: on ? 1 : .42),
                  ),
              child: Text(label),
            ),
          ),
        ),
      );
    }

    return WizardPage(
      title: income ? l10n.incomeLabel : l10n.expenseLabel,
      heading: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          children: [
            type(TransactionType.expense, l10n.expenseLabel),
            const SizedBox(width: 20),
            type(TransactionType.income, l10n.incomeLabel),
          ],
        ),
      ),
      bottomWidget: WizardNavigationButtons(
        onNext: _nextPage,
        isNextEnabled: _parsedAmount() > 0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LineField(
            controller: _titleCtrl,
            hint: income
                ? (_isTr ? 'Nereden geldi?' : 'Where is it from?')
                : (_isTr ? 'Ne aldın?' : 'What did you buy?'),
            color: _accentColor,
            large: true,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _amountCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: number,
            cursorColor: p.text(_accentColor),
            scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 92),
            decoration: InputDecoration(
              isDense: true,
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.zero,
              hintText: '0',
              hintStyle: number.copyWith(color: p.muted.withValues(alpha: .45)),
              prefixIcon: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(_currency,
                    style: number.copyWith(
                        fontWeight: FontWeight.w400, color: p.muted)),
              ),
              prefixIconConstraints: const BoxConstraints(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final value in const [100, 250, 500, 1000])
                ChoicePill(
                  label: '+$value',
                  color: _accentColor,
                  onTap: () => _quickAddAmount(value.toDouble()),
                ),
            ],
          ),
        ],
      ),
    );
  }

  String get _currency => NumberFormat.simpleCurrency(
          locale: Localizations.localeOf(context).toString())
      .currencySymbol;

  Widget _buildCategoryPage() {
    return WizardPage(
      title: _type == TransactionType.income
          ? (_isTr ? 'Ne tür bir gelir?' : 'What kind of income?')
          : (_isTr ? 'Hangi kategoriye girsin?' : 'Which category?'),
      subtitle: _titleCtrl.text.trim().isEmpty ? null : _titleCtrl.text.trim(),
      bottomWidget: WizardNavigationButtons(
        onNext: _nextPage,
        isNextEnabled: _selectedCategory != null,
      ),
      child: _CategoryGrid(
        categories: widget.catRepo.byType(_type),
        selected: _selectedCategory,
        accentColor: _accentColor,
        onSelect: (cat) => setState(() => _selectedCategory = cat),
        onLongPress: (cat) => _showCategoryActions(context, cat),
        onCreateNew: () async {
          final made = await _categorySheet();
          if (made == null) return;
          await widget.catRepo.add(made);
          if (mounted) setState(() => _selectedCategory = made);
        },
      ),
    );
  }

  Widget _buildDateRecurringPage() {
    final l10n = AppLocalizations.of(context);
    final today = DateTime.now();
    final quickDates = [
      (today, l10n.today),
      (today.subtract(const Duration(days: 1)), l10n.yesterday),
    ];
    final other =
        !quickDates.any((date) => DateUtils.isSameDay(date.$1, _selectedDate));

    return WizardPage(
      title: _isTr ? 'Ne zaman?' : 'When?',
      subtitle: MaterialLocalizations.of(context).formatFullDate(_selectedDate),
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
                  color: _accentColor,
                  selected: DateUtils.isSameDay(date, _selectedDate),
                  onTap: () => setState(() => _selectedDate = date),
                ),
              ChoicePill(
                icon: Icons.calendar_today_rounded,
                label: other
                    ? MaterialLocalizations.of(context)
                        .formatShortMonthDay(_selectedDate)
                    : (_isTr ? 'Tarih seç' : 'Pick a date'),
                color: _accentColor,
                selected: other,
                onTap: () async {
                  final picked = await pickNatureDate(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now().add(const Duration(days: 3650)),
                  );
                  if (picked != null) setState(() => _selectedDate = picked);
                },
              ),
            ],
          ),
          FormSection(
            title: _isTr ? 'Her ay tekrarlansın' : 'Repeat every month',
            detail: _isRecurring
                ? null
                : (_isTr
                    ? 'Kira, maaş ya da abonelik gibi düzenli işlemler için.'
                    : 'For regular ones such as rent, salary or a subscription.'),
            trailing: NatureSwitch(
              value: _isRecurring,
              color: _accentColor,
              onChanged: (on) => setState(() => _isRecurring = on),
            ),
            child: AnimatedSize(
              duration: growTime(context, 260),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: !_isRecurring
                  ? const SizedBox(width: double.infinity)
                  : ChoiceList<bool>(
                      color: _accentColor,
                      selected: _recurringForever,
                      onSelected: (forever) =>
                          setState(() => _recurringForever = forever),
                      choices: [
                        FormChoice(true, l10n.durationIndefinite),
                        FormChoice(false,
                            _isTr ? 'Belirli bir süre' : 'For a limited time'),
                      ],
                      more: (forever) => forever
                          ? null
                          : NumberStepper(
                              value: _recurringMonths,
                              label: l10n.durationMonths(_recurringMonths),
                              max: 60,
                              onChanged: (months) =>
                                  setState(() => _recurringMonths = months),
                            ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviewPage() {
    final l10n = AppLocalizations.of(context);
    final income = _type == TransactionType.income;
    final category = _selectedCategory?.label(context) ?? '';
    final name = _titleCtrl.text.trim();
    final amount = NumberFormat.simpleCurrency(
            locale: Localizations.localeOf(context).toString())
        .format(_parsedAmount());

    return WizardPage(
      title: '${income ? '+' : '-'}$amount',
      subtitle: name.isEmpty ? category : name,
      bottomWidget: WizardNavigationButtons(
        onNext: _saveTransaction,
        nextLabel: l10n.save,
        isLastStep: true,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FactList(
            facts: [
              (l10n.nameLabel, name.isEmpty ? category : name, () => _goTo(0)),
              // The amount on its own row, so changing it is one tap away.
              (
                l10n.amountLabel,
                '${income ? '+' : '-'}$amount',
                () => _goTo(0)
              ),
              (
                income ? l10n.incomeLabel : l10n.expenseLabel,
                category,
                () => _goTo(1)
              ),
              (
                l10n.date,
                MaterialLocalizations.of(context).formatFullDate(_selectedDate),
                () => _goTo(2)
              ),
              (
                _isTr ? 'Tekrar' : 'Repeats',
                !_isRecurring
                    ? (_isTr ? 'Tek seferlik' : 'Once')
                    : '${_isTr ? 'Her ay' : 'Every month'}, '
                        '${_recurringForever ? l10n.durationIndefinite : l10n.durationMonths(_recurringMonths)}',
                () => _goTo(2)
              ),
            ],
          ),
          if (widget.existing != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: TextButton(
                onPressed: _delete,
                style: TextButton.styleFrom(minimumSize: const Size(0, 50)),
                child: Text(
                  _isTr ? 'İşlemi sil' : 'Delete transaction',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: NaturePalette(context)
                        .text(NaturePalette(context).clay),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The categories on an even grid, each a round leaf with its name below.
class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({
    required this.categories,
    required this.selected,
    required this.onSelect,
    this.onLongPress,
    required this.onCreateNew,
    required this.accentColor,
  });

  final List<FinanceCategory> categories;
  final FinanceCategory? selected;
  final ValueChanged<FinanceCategory> onSelect;
  final ValueChanged<FinanceCategory>? onLongPress;
  final VoidCallback onCreateNew;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    return LayoutBuilder(builder: (context, box) {
      final width = box.maxWidth / (box.maxWidth ~/ 82).clamp(3, 6);
      return Wrap(
        runSpacing: 16,
        children: [
          for (final c in categories)
            _cell(
              context,
              width,
              c.hasEmoji
                  ? Text(c.emoji!,
                      textScaler: TextScaler.noScaling,
                      style: const TextStyle(fontSize: 28))
                  : Icon(c.icon, size: 26, color: p.ink),
              c.label(context),
              on: selected?.id == c.id,
              onTap: () => onSelect(c),
              onLongPress: onLongPress == null ? null : () => onLongPress!(c),
            ),
          _cell(
            context,
            width,
            Icon(Icons.add_rounded, size: 28, color: p.muted),
            AppLocalizations.of(context).newCategory,
            onTap: onCreateNew,
          ),
        ],
      );
    });
  }

  Widget _cell(BuildContext context, double width, Widget mark, String label,
      {bool on = false,
      required VoidCallback onTap,
      VoidCallback? onLongPress}) {
    final p = NaturePalette(context);
    return Semantics(
      button: true,
      selected: on,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        onLongPress: onLongPress,
        child: SizedBox(
          width: width.floorToDouble(),
          child: Column(
            children: [
              AnimatedContainer(
                duration: growTime(context, 180),
                width: 62,
                height: 62,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: on ? accentColor : p.card,
                ),
                child: AnimatedScale(
                  scale: on ? 1.1 : 1,
                  duration: growTime(context, 260),
                  curve: Curves.easeOutBack,
                  child: mark,
                ),
              ),
              const SizedBox(height: 7),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.2,
                    fontWeight: on ? FontWeight.w600 : FontWeight.w400,
                    color: p.ink,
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
