import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../design_system/theme/theme_variations.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/premium_gate.dart';
import 'data/budget_repository.dart';
import 'data/finance_category.dart';
import 'data/finance_category_repository.dart';
import 'data/transaction_model.dart';
import 'data/transaction_repository.dart';
import 'finance_analysis_screen.dart';
import 'finance_wizard_screen.dart';
import '../../design_system/nature/nature.dart';
import '../../design_system/nature/nature_form.dart';
import '../../design_system/nature/nature_sheet.dart';
import 'widgets/finance_sheets.dart';
import '../onboarding/presentation/onboarding_story_widgets.dart';
import 'widgets/finance_lake_card.dart';

/// The money of a month: the lake with what is left, the budget, and what came
/// in and went out day by day.
class FinanceScreen extends StatefulWidget {
  const FinanceScreen({
    super.key,
    this.variant,
    this.onMonthChanged,
  });

  final ThemeVariant? variant;
  final ValueChanged<DateTime>? onMonthChanged;

  @override
  State<FinanceScreen> createState() => FinanceScreenState();
}

class FinanceScreenState extends State<FinanceScreen>
    with SingleTickerProviderStateMixin {
  late final TransactionRepository _repo;
  late final FinanceCategoryRepository _catRepo;
  late final BudgetRepository _budgetRepo;
  DateTime _currentMonth = DateTime.now();
  bool _loading = true;
  double? _plannedMonthlySpend;

  // Selected filter tab: 0 = All, 1 = Income, 2 = Expense
  int _selectedFilterIndex = 0;
  int _swipeDirection = 0;
  double _horizontalDragDistance = 0;

  void _nextFilterTab() {
    if (_selectedFilterIndex < 2) {
      HapticFeedback.selectionClick();
      setState(() {
        _swipeDirection = 1;
        _selectedFilterIndex++;
      });
    }
  }

  void _prevFilterTab() {
    if (_selectedFilterIndex > 0) {
      HapticFeedback.selectionClick();
      setState(() {
        _swipeDirection = -1;
        _selectedFilterIndex--;
      });
    }
  }

  void _setFilterTab(int index) {
    if (_selectedFilterIndex == index) return;
    HapticFeedback.selectionClick();
    setState(() {
      _swipeDirection = index > _selectedFilterIndex ? 1 : -1;
      _selectedFilterIndex = index;
    });
  }

  DateTime get currentMonth => _currentMonth;
  bool get isViewingCurrentMonth =>
      _currentMonth.year == DateTime.now().year &&
      _currentMonth.month == DateTime.now().month;

  @override
  void initState() {
    super.initState();
    _repo = TransactionRepository();
    _catRepo = FinanceCategoryRepository();
    _budgetRepo = BudgetRepository();
    _initializeData();
  }

  Future<void> _initializeData() async {
    await Future.wait([
      _repo.initialize(),
      _catRepo.initialize(),
      _budgetRepo.initialize(),
    ]);
    if (!mounted) return;
    _plannedMonthlySpend = _budgetRepo.getBudgetForMonth(
      DateTime(_currentMonth.year, _currentMonth.month, 1),
    );
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _repo.dispose();
    _catRepo.dispose();
    _budgetRepo.dispose();
    super.dispose();
  }

  void selectCurrentMonth() {
    final now = DateTime.now();
    setState(() {
      _currentMonth = DateTime(now.year, now.month, 1);
      _plannedMonthlySpend = _budgetRepo.getBudgetForMonth(_currentMonth);
    });
    widget.onMonthChanged?.call(_currentMonth);
  }

  void changeMonth(int delta) {
    HapticFeedback.selectionClick();
    setState(() {
      _currentMonth =
          DateTime(_currentMonth.year, _currentMonth.month + delta, 1);
      _plannedMonthlySpend = _budgetRepo.getBudgetForMonth(_currentMonth);
    });
    widget.onMonthChanged?.call(_currentMonth);
  }

  Future<void> showMonthPicker() async {
    final month = await showMonthSheet(context, _currentMonth);
    if (month == null || !mounted) return;
    setState(() {
      _currentMonth = month;
      _plannedMonthlySpend = _budgetRepo.getBudgetForMonth(_currentMonth);
    });
    widget.onMonthChanged?.call(_currentMonth);
  }

  Future<void> _openAddTransaction(TransactionType initialType) async {
    HapticFeedback.lightImpact();
    final result = await Navigator.of(context).push<FinanceTransaction>(
      MaterialPageRoute(
        builder: (_) => FinanceWizardScreen(
          repo: _repo,
          catRepo: _catRepo,
          initialType: initialType,
        ),
      ),
    );
    if (result != null && mounted) {
      setState(() {});
    }
  }

  Future<void> _openEditTransaction(FinanceTransaction tx) async {
    HapticFeedback.lightImpact();
    final baseId = tx.recurrenceId ?? tx.id;
    final base = _repo.all().firstWhere(
          (e) => e.id == baseId,
          orElse: () => tx,
        );
    await Navigator.of(context).push<FinanceTransaction>(
      MaterialPageRoute(
        builder: (_) => FinanceWizardScreen(
          repo: _repo,
          catRepo: _catRepo,
          existing: base,
        ),
      ),
    );
    // Also when it was deleted there.
    if (mounted) setState(() {});
  }

  Future<void> _deleteTransaction(FinanceTransaction tx) async {
    final l10n = AppLocalizations.of(context);
    final isTr = l10n.localeName.startsWith('tr');
    final confirmed = await confirmNature(
      context,
      title: isTr ? 'Bu işlem silinsin mi?' : 'Delete this transaction?',
      detail: tx.title,
      action: l10n.delete,
    );
    if (!confirmed) return;
    await _repo.remove(tx.recurrenceId ?? tx.id);
    if (mounted) setState(() {});
  }

  Future<void> _editBudget() async {
    if (!await requirePremium(context)) return;
    if (!mounted) return;
    final budget = await showBudgetSheet(context, _plannedMonthlySpend);
    if (budget == null) return;
    await _budgetRepo.setBudgetForMonth(_currentMonth, budget);
    if (mounted) setState(() => _plannedMonthlySpend = budget);
  }

  void openAnalysisScreen() {
    HapticFeedback.lightImpact();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FinanceAnalysisScreen(
          month: DateTime(_currentMonth.year, _currentMonth.month, 1),
          variant: widget.variant,
        ),
      ),
    );
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isTr = l10n.localeName.startsWith('tr');
    final locale = Localizations.localeOf(context).toString();

    // Data computations
    final monthIncomes = _loading
        ? const <FinanceTransaction>[]
        : _repo.incomesForMonth(_currentMonth);
    final monthExpenses = _loading
        ? const <FinanceTransaction>[]
        : _repo.expensesForMonth(_currentMonth);
    final incomeTotal =
        monthIncomes.fold<double>(0, (sum, e) => sum + e.amount);
    final expenseTotal =
        monthExpenses.fold<double>(0, (sum, e) => sum + e.amount);

    // Filter items based on active tab: 0 = All, 1 = Income, 2 = Expense
    List<FinanceTransaction> displayItems;
    if (_selectedFilterIndex == 1) {
      displayItems = monthIncomes;
    } else if (_selectedFilterIndex == 2) {
      displayItems = monthExpenses;
    } else {
      displayItems = _loading
          ? const <FinanceTransaction>[]
          : _repo.forMonth(_currentMonth);
    }

    final catMap = {for (final c in _catRepo.all()) c.id: c};

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _initializeData,
              child: SafeArea(
                bottom: false,
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onHorizontalDragStart: (_) => _horizontalDragDistance = 0,
                  onHorizontalDragUpdate: (details) {
                    _horizontalDragDistance += details.primaryDelta ?? 0;
                  },
                  onHorizontalDragEnd: (details) {
                    final velocity = details.primaryVelocity ?? 0;
                    if (_horizontalDragDistance < -35 || velocity < -120) {
                      _nextFilterTab();
                    } else if (_horizontalDragDistance > 35 || velocity > 120) {
                      _prevFilterTab();
                    }
                    _horizontalDragDistance = 0;
                  },
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    padding: const EdgeInsets.only(bottom: 110),
                    children: [
                      // ── 1. The lake: balance, income, expense and budget ──
                      FinanceLakeCard(
                        month: _currentMonth,
                        income: incomeTotal,
                        expense: expenseTotal,
                        budget: _plannedMonthlySpend,
                        onMonth: changeMonth,
                        onBudget: _editBudget,
                      ),

                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 20, 12, 0),
                        child: TextTabs(
                          labels: [
                            isTr ? 'Tümü' : 'All',
                            isTr ? 'Gelirler' : 'Incomes',
                            isTr ? 'Giderler' : 'Expenses',
                          ],
                          selected: _selectedFilterIndex,
                          onSelected: _setFilterTab,
                        ),
                      ),

                      // ── 5. Transactions List (Grouped by Day) ──
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, animation) {
                          final inFromRight = _swipeDirection >= 0;
                          final beginOffset = inFromRight
                              ? const Offset(0.08, 0.0)
                              : const Offset(-0.08, 0.0);
                          return SlideTransition(
                            position: Tween<Offset>(
                              begin: beginOffset,
                              end: Offset.zero,
                            ).animate(animation),
                            child: FadeTransition(
                              opacity: animation,
                              child: child,
                            ),
                          );
                        },
                        child: KeyedSubtree(
                          key: ValueKey('tx_tab_$_selectedFilterIndex'),
                          child: displayItems.isEmpty
                              ? _buildEmptyState(isTr)
                              : Column(
                                  children: _days(displayItems, catMap, locale),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  /// The transactions of a day share one card.
  List<Widget> _days(List<FinanceTransaction> items,
      Map<String, FinanceCategory> catMap, String locale) {
    final p = NaturePalette(context);
    final days = <DateTime, List<FinanceTransaction>>{};
    for (final tx in items) {
      days.putIfAbsent(DateUtils.dateOnly(tx.date), () => []).add(tx);
    }
    final symbol = NumberFormat.simpleCurrency(locale: locale).currencySymbol;
    String money(double value) {
      final format =
          NumberFormat(value % 1 == 0 ? '#,##0' : '#,##0.00', locale);
      return '${value >= 0 ? '+' : '-'}$symbol${format.format(value.abs())}';
    }

    double signed(FinanceTransaction tx) =>
        tx.type == TransactionType.income ? tx.amount : -tx.amount;

    return [
      for (final day in days.keys.toList()..sort((a, b) => b.compareTo(a))) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 10),
          child: Row(
            children: [
              Expanded(
                child: Text(DateFormat('d MMMM, EEEE', locale).format(day),
                    style: FormText.heading(p)),
              ),
              // The sum says something new only when there is more than one.
              if (days[day]!.length > 1)
                Text(money(days[day]!.fold(0, (sum, tx) => sum + signed(tx))),
                    style: FormText.detail(p)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Material(
            color: p.card,
            borderRadius: BorderRadius.circular(22),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (i, tx) in days[day]!.indexed) ...[
                  if (i > 0)
                    Divider(
                        height: 1,
                        thickness: 1,
                        indent: 76,
                        endIndent: 16,
                        color: p.line),
                  _TransactionRow(
                    key: ValueKey(tx.id),
                    tx: tx,
                    category: catMap[tx.categoryId],
                    amount: money(signed(tx)),
                    onTap: () => _openEditTransaction(tx),
                    onLongPress: () => _showTransactionActions(tx),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    ];
  }

  void _showTransactionActions(FinanceTransaction tx) {
    HapticFeedback.mediumImpact();
    final l10n = AppLocalizations.of(context);
    showNatureSheet<void>(
      context,
      title: tx.title,
      builder: (context, _) => Column(
        children: [
          SheetAction(
            icon: Icons.edit_outlined,
            label: l10n.edit,
            onTap: () => _openEditTransaction(tx),
          ),
          SheetAction(
            icon: Icons.delete_outline_rounded,
            label: l10n.delete,
            color: NaturePalette(context).text(NaturePalette(context).clay),
            onTap: () => _deleteTransaction(tx),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool isTr) {
    final p = NaturePalette(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            isTr ? 'Bu ay henüz kayıt yok' : 'Nothing recorded this month',
            style: FormText.heading(p).copyWith(fontSize: 22),
          ),
          const SizedBox(height: 8),
          Text(
            isTr
                ? 'İlk gelirini ya da harcamanı ekle, göl hareketlensin.'
                : 'Add your first income or expense and the lake comes alive.',
            style: FormText.detail(p).copyWith(fontSize: 16, height: 1.4),
          ),
          const SizedBox(height: 24),
          OnboardingAction(
            label: isTr ? 'İlk kaydını ekle' : 'Add first record',
            onPressed: () => _openAddTransaction(TransactionType.expense),
          ),
        ],
      ),
    );
  }
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({
    super.key,
    required this.tx,
    required this.category,
    required this.amount,
    required this.onTap,
    required this.onLongPress,
  });
  final FinanceTransaction tx;
  final FinanceCategory? category;
  final String amount;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final income = tx.type == TransactionType.income;
    final color = income ? p.leaf : p.clay;
    final emoji = category?.emoji ?? '';
    final name = category?.label(context);
    final isTr = Localizations.localeOf(context).languageCode == 'tr';
    final detail = [
      if (name != null && name != tx.title) name,
      if (tx.isRecurring) isTr ? 'Her ay' : 'Every month',
    ].join(', ');
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: p.dark ? .24 : .16),
              ),
              child: emoji.isNotEmpty
                  ? Text(emoji,
                      textScaler: TextScaler.noScaling,
                      style: const TextStyle(fontSize: 22))
                  : Icon(
                      category?.icon ??
                          (income
                              ? Icons.south_west_rounded
                              : Icons.north_east_rounded),
                      size: 22,
                      color: p.text(color)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tx.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: FormText.option(p)),
                  if (detail.isNotEmpty)
                    Text(detail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: FormText.detail(p)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              amount,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                letterSpacing: -.3,
                color: income ? p.text(p.leaf) : p.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
