import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mira/core/media/media_store.dart';
import 'package:mira/features/dreams/dream_album.dart';
import 'package:mira/features/dreams/dream_canvas.dart';
import 'package:mira/features/dreams/dream_migration.dart';
import 'package:mira/features/dreams/dream_model.dart';
import 'package:mira/features/dreams/dream_repository.dart';
import 'package:mira/features/dreams/dream_templates.dart';
import 'package:mira/features/dreams/dream_widget_data.dart';
import 'package:mira/features/dreams/dreams_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter/material.dart';
import 'package:mira/l10n/app_localizations.dart';

Widget trApp(Widget home) => MaterialApp(
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    );

void main() {
  testWidgets('a tapped board goes on the widget that asked for it',
      (tester) async {
    DreamFonts.online = false;
    final base = Directory.systemTemp.createTempSync('pick');
    MediaStore.instance.debugDirectory =
        Directory('${base.path}/${MediaStore.folderName}')..createSync();
    final png = File('${base.path}/b1.png')..writeAsBytesSync([1, 2, 3]);
    final b = DreamTemplate.byId('stars-night').build(
        TemplateInput(
            space: DreamSpace.sky,
            title: 'Hayal',
            subtitle: '',
            photos: const [],
            seed: 1),
        id: 'b1');
    SharedPreferences.setMockInitialValues({
      DreamMigration.doneKey: true,
      DreamRepository.key: jsonEncode([b.toJson()]),
      DreamAlbum.key: jsonEncode([
        AlbumEntry(
                id: 'a1',
                path: png.path,
                kind: AlbumKind.board,
                source: 'b1',
                title: 'Hayal',
                space: 'sky',
                createdAt: DateTime(2027))
            .toJson()
      ]),
    });
    final calls = <String>[];
    for (final name in ['home_widget', 'com.koralabs.mira/home_widgets']) {
      tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannel(name), (call) async {
        calls.add('$name ${call.method}');
        return null;
      });
    }
    await tester.runAsync(() async {
      await DreamRepository.instance.reload();
      await DreamAlbum.instance.reload();
    });
    await tester
        .pumpWidget(trApp(const DreamsScreen(pick: DreamWidgetPick(3))));
    await tester.pump(const Duration(milliseconds: 100));
    final tile = find.byType(DreamCanvas).first;
    await tester.ensureVisible(tile);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.runAsync(() async {
      await tester.tap(tile);
      await Future<void>.delayed(const Duration(seconds: 2));
    });
    await tester.pump(const Duration(milliseconds: 500));
    final prefs = await SharedPreferences.getInstance();
    // The board went to widget 3, which was told to draw again, and Mira
    // stepped back to the home screen.
    expect(
        prefs.getString(DreamWidgetData.pickKey(3)), contains('"source":"b1"'));
    expect(calls, contains('home_widget updateWidget'));
    expect(calls, contains('com.koralabs.mira/home_widgets moveToBack'));
    MediaStore.instance.debugDirectory = null;
    try {
      base.deleteSync(recursive: true);
    } catch (_) {}
  });
}
