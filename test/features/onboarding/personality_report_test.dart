import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mira/features/onboarding/domain/personality_report.dart';
import 'package:mira/features/onboarding/domain/starter_plan.dart';
import 'package:mira/features/onboarding/presentation/ai_character_result_screen.dart';
import 'package:mira/features/onboarding/presentation/personality_flower.dart';
import 'package:mira/features/vision/domain/ai_vision_dto.dart';
import 'package:mira/l10n/app_localizations.dart';

/// Set to a folder to save pictures of the result screen there.
const _preview = String.fromEnvironment('RESULT_PREVIEW');
const _sideOfQuestion = [0, 1, 2, 3, 4, 0, 1, 2, 3, 1, 0, 4];
final _boundary = GlobalKey();

Future<void> _mount(WidgetTester tester, List<int> answers,
    {String language = 'tr',
    bool dark = false,
    double textScale = 1,
    Size size = const Size(390, 844)}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  if (_preview.isNotEmpty) {
    for (final (family, file) in [
      ('PreviewSans', 'C:/Windows/Fonts/segoeui.ttf'),
      ('MaterialIcons',
          '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf'),
    ]) {
      final bytes = File(file).readAsBytesSync();
      await (FontLoader(family)
            ..addFont(Future.value(ByteData.sublistView(bytes))))
          .load();
    }
  }
  await tester.pumpWidget(MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: Locale(language),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: ThemeData(
        brightness: dark ? Brightness.dark : Brightness.light,
        fontFamily: _preview.isNotEmpty ? 'PreviewSans' : null),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
          disableAnimations: true, textScaler: TextScaler.linear(textScale)),
      child: RepaintBoundary(key: _boundary, child: child!),
    ),
    home: AiCharacterResultScreen(
      result: AiVisionDto.tryFromJson(
          StarterPlan.build(answers, languageCode: language))!,
      report: PersonalityReport.of(answers, languageCode: language),
    ),
  ));
  await tester.pumpAndSettle();
}

Future<void> _capture(WidgetTester tester, String name) async {
  if (_preview.isEmpty) return;
  final render =
      _boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await render.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    await File('$_preview/$name.png').writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  test('every mix of sides gives complete texts in both languages', () {
    for (var mix = 0; mix < 243; mix++) {
      final levels = [
        for (var i = 0, rest = mix; i < 5; i++, rest ~/= 3) (rest % 3) * 2
      ];
      final answers = [for (final side in _sideOfQuestion) levels[side]];
      final tr = PersonalityReport.of(answers, languageCode: 'tr');
      final en = PersonalityReport.of(answers, languageCode: 'de');
      for (final report in [tr, en]) {
        expect(report.sides, hasLength(5));
        for (final text in [
          report.title,
          report.summary,
          report.together,
          for (final s in report.sides) ...[s.name, s.text, s.tip],
        ]) {
          expect(text.trim(), isNotEmpty);
        }
      }
      expect(tr.title, isNot(en.title));
      expect(tr.together, isNot(en.together));
      for (final s in tr.sides) {
        expect(s.mean, levels[s.side.index]);
      }
      expect(
          StarterPlan.isUsable(StarterPlan.build(answers, languageCode: 'tr')),
          isTrue);
    }
  });

  test('the strongest sides lead, and neutral answers lead nowhere', () {
    final planner = PersonalityReport.of([1, 4, 1, 1, 3, 1, 4, 1, 1, 4, 1, 3],
        languageCode: 'tr');
    expect(
        planner.leading, [PersonalitySide.structure, PersonalitySide.calm]);
    expect(planner.sides.first.side, PersonalitySide.structure);
    expect(planner.title, 'Sakin planlayıcı');
    expect(
        PersonalityReport.of(List.filled(12, 2), languageCode: 'tr').leading,
        isEmpty);
  });

  Future<void> next(WidgetTester tester) async {
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
  }

  Future<void> pick(WidgetTester tester, String name) async {
    await tester.tap(find
        .descendant(
            of: find.byType(PersonalityFlower), matching: find.text(name))
        .first);
    await tester.pumpAndSettle();
  }

  testWidgets('the result shows one thought per scene', (tester) async {
    const answers = [4, 1, 3, 3, 1, 4, 1, 2, 3, 0, 4, 1];
    final report = PersonalityReport.of(answers, languageCode: 'tr');
    final plan = AiVisionDto.tryFromJson(
        StarterPlan.build(answers, languageCode: 'tr'))!;
    await _mount(tester, answers);
    expect(find.text(report.title), findsOneWidget);
    expect(find.text(report.together), findsNothing);
    await _capture(tester, 'tr-light-1');

    await next(tester);
    expect(find.text(report.together), findsOneWidget);
    await _capture(tester, 'tr-light-2');
    for (final side in [report.sides[0], report.sides[4]]) {
      await pick(tester, side.name);
      expect(find.text(side.text), findsOneWidget);
      expect(find.text(report.together), findsNothing);
      await _capture(tester, 'tr-light-2-${side.side.name}');
    }
    expect(find.text(report.sides[0].text), findsNothing);
    await pick(tester, report.sides[4].name);
    expect(find.text(report.together), findsOneWidget);

    await next(tester);
    final habit = plan.habits.first;
    expect(find.text(habit.description), findsOneWidget);
    expect(find.text(habit.rationale!), findsNothing);
    await _capture(tester, 'tr-light-3');
    await tester.tap(find.text('Neden sana öneriliyor?'));
    await tester.pumpAndSettle();
    expect(find.text(habit.rationale!), findsOneWidget);
    await tester.ensureVisible(find.text('İlk haftan için yol haritası'));
    await tester.pumpAndSettle();
    await _capture(tester, 'tr-light-3-scrolled');
    await tester.tap(find.text('İlk haftan için yol haritası'));
    await tester.pumpAndSettle();
    expect(find.text('Bugün'), findsOneWidget);
    await _capture(tester, 'tr-light-4');
    expect(tester.takeException(), isNull);
  });

  testWidgets('back returns to the scene before', (tester) async {
    await _mount(tester, List.filled(12, 2));
    await next(tester);
    await next(tester);
    expect(find.text('İlk alışkanlığını seç'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Bunlar bir araya gelince').hitTestable(), findsOneWidget);
  });

  testWidgets('dark, English, small and large text fit', (tester) async {
    Future<void> walk(String name) async {
      for (var scene = 1; scene <= 3; scene++) {
        if (scene > 1) await next(tester);
        expect(tester.takeException(), isNull);
        await _capture(tester, '$name-$scene');
      }
    }

    await _mount(tester, const [1, 4, 1, 4, 1, 0, 4, 1, 3, 4, 2, 0],
        language: 'en', dark: true);
    await walk('en-dark');
    await tester.pumpWidget(const SizedBox());
    await _mount(tester, const [1, 1, 4, 1, 4, 0, 1, 4, 1, 0, 2, 4],
        textScale: 1.6, size: const Size(320, 568));
    await walk('tr-small');
    await tester.pumpWidget(const SizedBox());
    await _mount(tester, List.filled(12, 2), size: const Size(1024, 768));
    await walk('tr-tablet');
  });
}
