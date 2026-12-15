import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../design_system/nature/nature.dart';
import '../../../design_system/nature/nature_form.dart';
import '../../../design_system/nature/nature_sheet.dart';
import '../../../l10n/app_localizations.dart';

bool _isTr(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'tr';

/// How much may be spent in a month.
Future<double?> showBudgetSheet(BuildContext context, double? initial) {
  final isTr = _isTr(context);
  final locale = Localizations.localeOf(context).toString();
  final symbol = NumberFormat.simpleCurrency(locale: locale).currencySymbol;
  final amount = TextEditingController(
      text: initial == null || initial <= 0 ? '' : '${initial.round()}');
  int value() => int.tryParse(amount.text) ?? 0;

  return showNatureSheet<double>(
    context,
    title: isTr ? 'Aylık bütçen ne kadar?' : 'What is your monthly budget?',
    detail: isTr
        ? 'Her gün ne kadar harcayabileceğini bununla hesaplarım.'
        : 'It tells you how much you can spend each day.',
    action: AppLocalizations.of(context).save,
    enabled: () => value() > 0,
    onAction: () => value().toDouble(),
    builder: (context, setState) {
      final p = NaturePalette(context);
      final number = TextStyle(
        fontSize: 52,
        height: 1.1,
        fontWeight: FontWeight.w600,
        letterSpacing: -2.2,
        color: p.ink,
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: amount,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(9),
            ],
            style: number,
            cursorColor: p.text(p.accent),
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
                child: Text(symbol,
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
              for (final step in const [1000, 5000, 10000])
                ChoicePill(
                  label: '+${NumberFormat('#,##0', locale).format(step)}',
                  color: p.accent,
                  onTap: () =>
                      setState(() => amount.text = '${value() + step}'),
                ),
            ],
          ),
        ],
      );
    },
  );
}

class _PeriodCell extends StatelessWidget {
  const _PeriodCell(
      {required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? p.ink : Colors.transparent,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? p.background : p.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _grid(BuildContext context, List<Widget> cells) => GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 6,
      crossAxisSpacing: 6,
      childAspectRatio: 2.1,
      children: cells,
    );

Future<DateTime?> showMonthSheet(BuildContext context, DateTime initial) {
  final locale = Localizations.localeOf(context).toString();
  final now = DateTime.now();
  var year = initial.year;
  return showNatureSheet<DateTime>(
    context,
    title: _isTr(context) ? 'Hangi ay?' : 'Which month?',
    action: AppLocalizations.of(context).thisMonth,
    onAction: () => DateTime(now.year, now.month),
    builder: (context, setState) {
      final p = NaturePalette(context);
      return Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => setState(() => year--),
                icon: Icon(Icons.chevron_left_rounded, size: 28, color: p.ink),
              ),
              Expanded(
                child: Text('$year',
                    textAlign: TextAlign.center,
                    style: FormText.heading(p).copyWith(fontSize: 20)),
              ),
              IconButton(
                onPressed: () => setState(() => year++),
                icon: Icon(Icons.chevron_right_rounded, size: 28, color: p.ink),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _grid(context, [
            for (var month = 1; month <= 12; month++)
              _PeriodCell(
                label: DateFormat('LLLL', locale).format(DateTime(year, month)),
                selected: year == initial.year && month == initial.month,
                onTap: () => Navigator.pop(context, DateTime(year, month)),
              ),
          ]),
        ],
      );
    },
  );
}

Future<int?> showYearSheet(BuildContext context, int initial) {
  final last = DateTime.now().year + 1;
  return showNatureSheet<int>(
    context,
    title: _isTr(context) ? 'Hangi yıl?' : 'Which year?',
    builder: (context, _) => _grid(context, [
      for (var year = last - 8; year <= last; year++)
        _PeriodCell(
          label: '$year',
          selected: year == initial,
          onTap: () => Navigator.pop(context, year),
        ),
    ]),
  );
}
