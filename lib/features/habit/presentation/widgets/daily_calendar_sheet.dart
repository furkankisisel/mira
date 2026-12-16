import 'package:flutter/material.dart';

import '../../../../design_system/components/nature_date_picker.dart';
import '../../../../design_system/theme/theme_variations.dart';

/// Lets the user pick a day to look at.
Future<DateTime?> showDailyCalendarSheet({
  required BuildContext context,
  required DateTime initialDate,
  ThemeVariant? variant,
}) {
  final now = DateTime.now();
  final isTr = Localizations.localeOf(context).languageCode == 'tr';
  return pickNatureDate(
    context: context,
    initialDate: initialDate,
    firstDate: DateTime(2020),
    lastDate: DateTime(now.year + 2, 12, 31),
    title: isTr ? 'Hangi güne bakalım?' : 'Which day to look at?',
  );
}
