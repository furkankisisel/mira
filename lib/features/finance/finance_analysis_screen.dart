import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../design_system/theme/theme_variations.dart';
import '../../l10n/app_localizations.dart';
import 'data/budget_repository.dart';
import 'data/finance_category_repository.dart';
import 'data/transaction_model.dart';
import 'data/transaction_repository.dart';
import '../../design_system/nature/nature.dart';
import '../../design_system/nature/nature_form.dart';
import '../../design_system/nature/nature_sheet.dart';
import 'widgets/finance_sheets.dart';
import 'widgets/finance_analysis_cards.dart';

// Mode for the analysis period selector
enum PeriodMode { month, year }

class FinanceAnalysisScreen extends StatefulWidget {
  const FinanceAnalysisScreen({super.key, required this.month, this.variant});

  final DateTime month;
  final ThemeVariant? variant;

  @override
  State<FinanceAnalysisScreen> createState() => _FinanceAnalysisScreenState();
}

class _FinanceAnalysisScreenState extends State<FinanceAnalysisScreen> {
  late PeriodMode _mode;
  late DateTime _selectedPeriod;
  late final TransactionRepository _repo;
  late final FinanceCategoryRepository _catRepo;
  late final BudgetRepository _budgetRepo;
  double? _plannedMonthlySpend;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _repo = TransactionRepository();
    _catRepo = FinanceCategoryRepository();
    _budgetRepo = BudgetRepository();
    _mode = PeriodMode.month;
    _selectedPeriod = widget.month;
    _loadData();
  }

  Future<void> _loadData() async {
    await Future.wait([
      _repo.initialize(),
      _catRepo.initialize(),
      _budgetRepo.initialize(),
    ]);
    if (!mounted) return;
    _plannedMonthlySpend = _budgetRepo.getBudgetForMonth(
      DateTime(_selectedPeriod.year, _selectedPeriod.month, 1),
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

  void _changePeriod(int delta) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_mode == PeriodMode.month) {
        _selectedPeriod =
            DateTime(_selectedPeriod.year, _selectedPeriod.month + delta, 1);
        _plannedMonthlySpend = _budgetRepo.getBudgetForMonth(
          DateTime(_selectedPeriod.year, _selectedPeriod.month, 1),
        );
      } else {
        _selectedPeriod = DateTime(_selectedPeriod.year + delta, 1, 1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final isTr = locale.startsWith('tr');
    final l10n = AppLocalizations.of(context);

    // Compute transactions according to selected mode (month vs year)
    final incomes = _loading
        ? const <FinanceTransaction>[]
        : (_mode == PeriodMode.month
            ? _repo.incomesForMonth(_selectedPeriod)
            : _aggregateIncomesForYear(_selectedPeriod.year));
    final expenses = _loading
        ? const <FinanceTransaction>[]
        : (_mode == PeriodMode.month
            ? _repo.expensesForMonth(_selectedPeriod)
            : _aggregateExpensesForYear(_selectedPeriod.year));
    final allTx = _loading
        ? const <FinanceTransaction>[]
        : (_mode == PeriodMode.month
            ? _repo.forMonth(_selectedPeriod)
            : _aggregateForYear(_selectedPeriod.year));

    final incomeTotal = incomes.fold<double>(0, (s, e) => s + e.amount);
    final expenseTotal = expenses.fold<double>(0, (s, e) => s + e.amount);

    final p = NaturePalette(context);
    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        backgroundColor: p.background,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        shape: const Border(),
        centerTitle: false,
        titleSpacing: 4,
        title: Text(
          isTr ? 'Finansal Analiz' : 'Finance Analytics',
          style: FormText.heading(p).copyWith(fontSize: 20),
        ),
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: p.leaf))
          : ListView(
              padding: const EdgeInsets.only(bottom: 48),
              children: [
                _buildPeriod(p, locale, isTr),
                SavingsTreeCard(income: incomeTotal, expense: expenseTotal),
                if (_mode == PeriodMode.month)
                  BudgetPlanCard(
                    month: _selectedPeriod,
                    budget: _plannedMonthlySpend,
                    expense: expenseTotal,
                    onEdit: _editBudget,
                  ),
                _buildSectionHeader(_mode == PeriodMode.month
                    ? (isTr ? 'Gün gün para akışı' : l10n.monthlyTrend)
                    : (isTr ? 'Aylara göre gelişim' : l10n.yearlyProgress)),
                CashFlowMeadow(
                  period: _selectedPeriod,
                  yearly: _mode == PeriodMode.year,
                  transactions: allTx,
                ),
                _buildSectionHeader(
                    isTr ? 'Para nereye gitti?' : l10n.expenseDistributionPie),
                CategoryWreath(
                  transactions: expenses,
                  categories: _catRepo.all(),
                  onSelect: (id, color) =>
                      _showCategoryDetails(context, id, color),
                ),
                if (incomes.isNotEmpty) ...[
                  _buildSectionHeader(
                      isTr ? 'Para nereden geldi?' : 'Income distribution'),
                  CategoryVines(
                    transactions: incomes,
                    categories: _catRepo.all(),
                  ),
                ],
              ],
            ),
    );
  }

  Widget _buildSectionHeader(String title) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 34, 24, 12),
        child: Text(
          title,
          style:
              FormText.heading(NaturePalette(context)).copyWith(fontSize: 21),
        ),
      );

  Future<void> _editBudget() async {
    final value = await showBudgetSheet(context, _plannedMonthlySpend);
    if (value == null) return;
    await _budgetRepo.setBudgetForMonth(
        DateTime(_selectedPeriod.year, _selectedPeriod.month, 1), value);
    if (mounted) setState(() => _plannedMonthlySpend = value);
  }

  Future<void> _pickPeriod() async {
    if (_mode == PeriodMode.year) {
      final year = await showYearSheet(context, _selectedPeriod.year);
      if (year != null && mounted) {
        setState(() => _selectedPeriod = DateTime(year));
      }
      return;
    }
    final month = await showMonthSheet(context, _selectedPeriod);
    if (month == null || !mounted) return;
    setState(() {
      _selectedPeriod = month;
      _plannedMonthlySpend = _budgetRepo.getBudgetForMonth(month);
    });
  }

  /// Month or year on the left, which one on the right.
  Widget _buildPeriod(NaturePalette p, String locale, bool isTr) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 8, 8),
        child: Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextTabs(
                  labels: [
                    isTr ? 'Aylık' : 'Monthly',
                    isTr ? 'Yıllık' : 'Yearly'
                  ],
                  selected: _mode.index,
                  onSelected: (i) =>
                      setState(() => _mode = PeriodMode.values[i]),
                ),
              ),
            ),
            IconButton(
              tooltip: isTr ? 'Önceki' : 'Previous',
              onPressed: () => _changePeriod(-1),
              icon: Icon(Icons.chevron_left_rounded, size: 26, color: p.ink),
            ),
            TextButton(
              onPressed: _pickPeriod,
              style: TextButton.styleFrom(
                  padding: EdgeInsets.zero, minimumSize: const Size(48, 48)),
              child: Text(
                (_mode == PeriodMode.month
                        ? DateFormat.yMMM(locale)
                        : DateFormat.y(locale))
                    .format(_selectedPeriod),
                style: FormText.option(p),
              ),
            ),
            IconButton(
              tooltip: isTr ? 'Sonraki' : 'Next',
              onPressed: () => _changePeriod(1),
              icon: Icon(Icons.chevron_right_rounded, size: 26, color: p.ink),
            ),
          ],
        ),
      );

  void _showCategoryDetails(
      BuildContext context, String? categoryId, Color color) {
    final locale = Localizations.localeOf(context).toString();
    final money = NumberFormat.simpleCurrency(locale: locale, decimalDigits: 0);
    final l10n = AppLocalizations.of(context);
    final p = NaturePalette(context);
    final cats = {for (final c in _catRepo.all()) c.id: c};
    final txs = (_mode == PeriodMode.month
            ? _repo.expensesForMonth(_selectedPeriod)
            : _aggregateExpensesForYear(_selectedPeriod.year))
        .where((e) => (e.categoryId ?? '_none') == (categoryId ?? '_none'))
        .toList();
    final total = txs.fold<double>(0, (sum, tx) => sum + tx.amount);

    showNatureSheet<void>(
      context,
      title: cats[categoryId]?.label(context) ?? l10n.other,
      trailing: Text(money.format(total),
          style:
              FormText.heading(p).copyWith(fontSize: 22, color: p.text(color))),
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (txs.isEmpty)
            Text(l10n.noExpenseInThisCategory, style: FormText.detail(p)),
          for (final (i, tx) in txs.indexed) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: p.line),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 13),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(tx.title, style: FormText.option(p)),
                        Text(DateFormat.yMMMMd(locale).format(tx.date),
                            style: FormText.detail(p)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(money.format(tx.amount), style: FormText.heading(p)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// Client-side yearly aggregation helper
extension on _FinanceAnalysisScreenState {
  List<FinanceTransaction> _aggregateForYear(int year) {
    final all = <FinanceTransaction>[];
    for (var m = 1; m <= 12; m++) {
      all.addAll(_repo.forMonth(DateTime(year, m, 1)));
    }
    all.sort((a, b) => b.date.compareTo(a.date));
    return all;
  }

  List<FinanceTransaction> _aggregateIncomesForYear(int year) =>
      _aggregateForYear(year)
          .where((e) => e.type == TransactionType.income)
          .toList();

  List<FinanceTransaction> _aggregateExpensesForYear(int year) =>
      _aggregateForYear(year)
          .where((e) => e.type == TransactionType.expense)
          .toList();
}
