import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mira/design_system/theme/app_theme.dart';
import 'package:mira/design_system/theme/theme_variations.dart';
import 'package:mira/features/habit/domain/daily_task_model.dart';
import 'package:mira/features/habit/domain/daily_task_repository.dart';
import 'package:mira/features/habit/presentation/widgets/today_more.dart';
import 'package:mira/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('editing a task keeps the page under it', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final tasks = DailyTaskRepository.instance;
    await tasks.reload();
    await tasks.addTask(DailyTask(
        id: 't1', title: 'Proje', description: '', dateKey: '2026-12-16'));
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(ThemeVariant.cotton),
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SingleChildScrollView(
          child: TodayMore(date: DateTime(2026, 12, 16), onAddTask: () {}),
        ),
      ),
    ));
    await tester.pump();
    await tester.longPress(find.text('Proje'));
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Düzenle'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Görevi düzenle'), findsOneWidget);
    expect(find.byType(TodayMore), findsOneWidget,
        reason: 'the Today page must not be closed with the sheet');

    await tester.enterText(find.byType(TextField).first, 'Proje 2');
    await tester.tap(find.text('Kaydet'));
    await tester.pump(const Duration(seconds: 1));
    expect(tasks.allTasks.single.title, 'Proje 2');
    expect(find.text('Proje 2'), findsOneWidget);
  });
}
