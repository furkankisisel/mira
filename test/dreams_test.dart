import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mira/l10n/app_localizations.dart';
import 'package:mira/features/dreams/dreams_screen.dart';
import 'package:mira/features/dreams/dream_create.dart';
import 'package:mira/core/media/media_store.dart';
import 'package:mira/features/dreams/dream_album.dart';
import 'package:mira/features/dreams/dream_canvas.dart';
import 'package:mira/features/dreams/dream_compare.dart';
import 'package:mira/features/dreams/dream_editor_screen.dart';
import 'package:mira/features/dreams/dream_migration.dart';
import 'package:mira/features/dreams/dream_model.dart';
import 'package:mira/features/dreams/dream_repository.dart';
import 'package:mira/features/dreams/dream_templates.dart';
import 'package:mira/features/dreams/dream_widget_data.dart';
import 'package:mira/features/notifications/services/notification_service.dart';
import 'package:mira/features/vision/data/vision_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The picture of a template in the picker: people tap the picture, not
/// the name under it.
Finder preview(String name) => find.descendant(
      of: find
          .ancestor(of: find.text(name), matching: find.byType(GestureDetector))
          .first,
      matching: find.byType(DreamCanvas),
    );

void main() {
  late Directory base;

  setUp(() {
    DreamFonts.online = false;
    base = Directory.systemTemp.createTempSync('dreams');
    MediaStore.instance.debugDirectory =
        Directory('${base.path}/${MediaStore.folderName}')..createSync();
  });

  tearDown(() {
    MediaStore.instance.debugDirectory = null;
    try {
      base.deleteSync(recursive: true);
    } catch (_) {}
  });

  TemplateInput input(DreamSpace space, int photos) => TemplateInput(
        space: space,
        title: '2027 hayalim',
        subtitle: 'hayal et, başla, sürdür',
        photos: [
          for (var i = 0; i < photos; i++)
            (path: null, aspect: [1.33, .75, 1.0][i % 3]),
        ],
        seed: 7,
      );

  test('a board keeps every layer through JSON', () {
    final board = DreamTemplate.all.first.build(input(DreamSpace.sky, 3))
      ..period = const DreamPeriod.month(2027, 1)
      ..layers.add(BoardLayer(
        id: 'note',
        type: LayerType.text,
        x: .3,
        y: .7,
        width: .5,
        rotation: .2,
        text: 'bir gün…',
        font: 3,
        color: const Color(0xFFFF4FA3),
        paper: const Color(0xFFFFF4D6),
        align: TextAlign.left,
      ));
    final again = DreamBoard.fromJson(jsonDecode(jsonEncode(board.toJson())))!;
    expect(again.layers.length, board.layers.length);
    expect(again.period.same(board.period), isTrue);
    final note = again.layers.last;
    expect(note.text, 'bir gün…');
    expect(note.font, 3);
    expect(note.paper, const Color(0xFFFFF4D6));
    expect(note.align, TextAlign.left);
    expect(note.rotation, closeTo(.2, 1e-9));
  });

  test('every template is made for both spaces, with any photo count', () {
    final count = DreamTemplate.all.length;
    expect(count, greaterThanOrEqualTo(50));
    expect({for (final t in DreamTemplate.all) t.id}, hasLength(count));
    for (final space in DreamSpace.values) {
      expect(DreamTemplate.forSpace(space), hasLength(count));
      for (final t in DreamTemplate.all) {
        for (final n in [0, 1, 4, 9]) {
          final b = t.build(input(space, n));
          expect(b.space, space);
          expect(b.layers, isNotEmpty, reason: t.id);
          for (final l in b.layers) {
            expect(l.x, inInclusiveRange(-.2, 1.2), reason: '${t.id} ${l.id}');
            expect(l.y, inInclusiveRange(-.2, 1.2), reason: '${t.id} ${l.id}');
            expect(l.width, greaterThan(0), reason: '${t.id} ${l.id}');
          }
        }
      }
    }
  });

  test('a sky board and a garden board of the same span are partners',
      () async {
    SharedPreferences.setMockInitialValues({DreamMigration.doneKey: true});
    final repo = DreamRepository.instance;
    await repo.reload();
    final sky = DreamTemplate.all.first
        .build(input(DreamSpace.sky, 0), id: 'sky')
      ..period = const DreamPeriod.year(2027);
    final garden = DreamTemplate.all.last
        .build(input(DreamSpace.garden, 0), id: 'garden')
      ..period = const DreamPeriod.year(2027);
    final other = DreamTemplate.all[3]
        .build(input(DreamSpace.garden, 0), id: 'other')
      ..period = const DreamPeriod.month(2027, 3);
    await repo.save(sky);
    await repo.save(garden);
    await repo.save(other);
    expect(repo.partnerOf(sky)?.id, 'garden');
    expect(repo.partnerOf(garden)?.id, 'sky');
    expect(repo.partnerOf(other), isNull);

    await repo.reload();
    expect(repo.of(DreamSpace.garden).map((b) => b.id), ['other', 'garden']);
    await repo.remove('garden');
    expect(repo.partnerOf(sky), isNull);
  });

  test('the old goals become one sky board, once', () async {
    final cover = File('${base.path}/cover.png')
      ..writeAsBytesSync(base64Decode(
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg=='));
    Vision goal(String id, String title, {String? image}) => Vision(
          id: id,
          title: title,
          coverImage: image,
          colorValue: 0xFF5F7F5A,
          linkedHabitIds: const [],
          createdAt: DateTime(2026, 1, 1),
        );
    SharedPreferences.setMockInitialValues({
      'visions_v1': jsonEncode([
        goal('a', 'Maraton koş', image: cover.path).toJson(),
        goal('b', 'İspanyolca', image: 'assets/x.png').toJson(),
      ]),
    });
    final board = await DreamMigration.run(now: DateTime(2027, 2, 3));
    expect(board, isNotNull);
    expect(board!.space, DreamSpace.sky);
    expect(board.title, '2027 hayalim');
    expect(board.period.same(const DreamPeriod.year(2027)), isTrue);
    // Only the photo that is on the phone goes on the board.
    expect(board.photos, hasLength(1));
    expect(File(board.photos.single).existsSync(), isTrue);
    final words = [
      for (final l in board.layers)
        if (l.type == LayerType.text) l.text ?? '',
    ].join(' ');
    expect(words, contains('Maraton koş'));
    expect(words, contains('İspanyolca'));

    expect(await DreamMigration.run(), isNull);
  });

  test('the album keeps one picture per board, in the backed-up folder',
      () async {
    SharedPreferences.setMockInitialValues({});
    final album = DreamAlbum.instance;
    await album.reload();
    File png(String name) =>
        File('${base.path}/$name.png')..writeAsBytesSync([1, 2, 3]);

    final first = await album.keep(png('a').path,
        kind: AlbumKind.board, source: 'b1', title: 'Gök', space: 'sky');
    expect(first, isNotNull);
    expect(first!.path, contains(MediaStore.folderName));
    await album.keep(png('c').path,
        kind: AlbumKind.compare, source: 'b1|g1', title: 'Gök');
    // Saving the same board again takes the old picture's place.
    final again = await album.keep(png('b').path,
        kind: AlbumKind.board, source: 'b1', title: 'Gök 2', space: 'sky');
    expect(album.entries, hasLength(2));
    expect(File(first.path).existsSync(), isFalse);
    expect(album.entries.first.title, 'Gök 2');

    // The list is in a versioned key, so the backup carries it and its files.
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(DreamAlbum.key)!;
    expect(DreamAlbum.key, matches(RegExp(r'_v\d+$')));
    expect(MediaStore.namesIn(raw), hasLength(2));

    await album.reload();
    expect(album.entries.map((e) => e.kind),
        containsAll([AlbumKind.board, AlbumKind.compare]));
    await album.remove(again!.id);
    expect(album.entries, hasLength(1));
    expect(File(again.path).existsSync(), isFalse);
  });

  test('the end-of-span note comes on the last day, and 28 December', () {
    expect(NotificationService.nextDreamNote(DateTime(2027, 2, 10)),
        (DateTime(2027, 2, 28, 19), false));
    expect(NotificationService.nextDreamNote(DateTime(2027, 2, 28, 20)),
        (DateTime(2027, 3, 31, 19), false));
    expect(NotificationService.nextDreamNote(DateTime(2026, 12, 17)),
        (DateTime(2026, 12, 28, 19), true));
    expect(NotificationService.nextDreamNote(DateTime(2026, 12, 29)),
        (DateTime(2027, 1, 31, 19), false));
  });

  testWidgets('the editor picks a layer, then deletes it', (tester) async {
    SharedPreferences.setMockInitialValues({DreamMigration.doneKey: true});
    await tester.binding.setSurfaceSize(const Size(420, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final board =
        DreamTemplate.byId('magazine-cream').build(input(DreamSpace.sky, 0));
    final count = board.layers.length;
    await tester.pumpWidget(MaterialApp(home: DreamEditorScreen(board: board)));
    await tester.pump();
    expect(find.text('Template'), findsOneWidget);

    final state = tester.state(find.byType(DreamEditorScreen));
    // Touches the middle of the top layer.
    final top = find.byType(LayerView).last;
    await tester.tap(top, warnIfMissed: false);
    await tester.pump();
    expect(find.text('Delete'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pump();
    expect(find.text('Delete'), findsNothing);
    expect(find.byType(LayerView), findsNWidgets(count - 1));
    expect(state.mounted, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the template can be changed while a layer is picked',
      (tester) async {
    SharedPreferences.setMockInitialValues({DreamMigration.doneKey: true});
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(420, 900);
    addTearDown(tester.view.reset);
    final board =
        DreamTemplate.byId('collage-mono').build(input(DreamSpace.sky, 0));
    await tester.pumpWidget(MaterialApp(home: DreamEditorScreen(board: board)));
    await tester.pump();
    // Anywhere on a full board is a layer.
    await tester.tap(find.byType(LayerView).first, warnIfMissed: false);
    await tester.pump();
    expect(find.text('Delete'), findsOneWidget);
    expect(find.text('Template'), findsOneWidget);

    await tester.tap(find.text('Template'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Magazine'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Magazine'));
    await tester.pumpAndSettle();
    final pick = DreamTemplate.forSpace(DreamSpace.sky)
        .lastWhere((t) => t.layout == 'magazine');
    await tester.ensureVisible(preview(pick.name(false)));
    await tester.pumpAndSettle();
    await tester.tap(preview(pick.name(false)));
    await tester.pumpAndSettle();
    final shown = tester.widget<DreamCanvas>(find.byType(DreamCanvas).first);
    expect(shown.board.template, pick.id);
    // Tapping the picked layer again puts it down.
    expect(find.text('Delete'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  Widget trApp(Widget home) => MaterialApp(
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      );

  testWidgets('on a small phone, Edit then Template changes a saved board',
      (tester) async {
    final b = DreamTemplate.byId('stars-night')
        .build(input(DreamSpace.sky, 0), id: 'b1')
      ..period = const DreamPeriod.year(2027);
    SharedPreferences.setMockInitialValues({
      DreamMigration.doneKey: true,
      DreamRepository.key: jsonEncode([b.toJson()]),
    });
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 740);
    addTearDown(tester.view.reset);
    await tester.runAsync(() => DreamRepository.instance.reload());
    await tester.pumpWidget(trApp(const DreamViewer(boardId: 'b1')));
    await tester.pump();
    await tester.tap(find.text('Düzenle'));
    await tester.pumpAndSettle();
    // Every tool of the board is on screen, without scrolling.
    await tester.tap(find.text('Şablon'));
    await tester.pumpAndSettle();
    final pick = DreamTemplate.forSpace(DreamSpace.sky)[1];
    await tester.tap(preview(pick.name(true)));
    await tester.pumpAndSettle();
    final shown = tester.widget<DreamCanvas>(find
        .descendant(
            of: find.byType(DreamEditorScreen),
            matching: find.byType(DreamCanvas))
        .first);
    expect(shown.board.template, pick.id);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a new board starts from the template picked', (tester) async {
    SharedPreferences.setMockInitialValues({DreamMigration.doneKey: true});
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 740);
    addTearDown(tester.view.reset);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('plugins.flutter.io/image_picker'),
        (call) async => <String>[]);
    await tester.pumpWidget(trApp(Builder(
      builder: (context) => Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => startDreamBoard(context, DreamSpace.sky),
            child: const Text('go'),
          ),
        ),
      ),
    )));
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fotoğrafları seç'));
    await tester.pump();
    await tester
        .runAsync(() => Future.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
    final pick = DreamTemplate.forSpace(DreamSpace.sky).first;
    await tester.tap(preview(pick.name(true)));
    await tester.pumpAndSettle();
    final shown = tester.widget<DreamCanvas>(find
        .descendant(
            of: find.byType(DreamEditorScreen),
            matching: find.byType(DreamCanvas))
        .first);
    expect(shown.board.template, pick.id);
    expect(find.text('Şablon'), findsOneWidget);
  });

  testWidgets('the comparison poster draws both boards', (tester) async {
    final sky = DreamTemplate.all.first.build(input(DreamSpace.sky, 0))
      ..period = const DreamPeriod.year(2027);
    final garden = DreamTemplate.all[5].build(input(DreamSpace.garden, 0))
      ..period = const DreamPeriod.year(2027);
    for (var look = 0; look < ComparePoster.looks; look++) {
      await tester.pumpWidget(MaterialApp(
        home: Material(
          child: Center(
            child:
                ComparePoster(sky: sky, garden: garden, look: look, tr: true),
          ),
        ),
      ));
      expect(find.byType(DreamCanvas), findsNWidgets(2));
      expect(find.text('2027'), findsWidgets);
      expect(tester.takeException(), isNull);
    }
  });

  test('the home screen widget gets each board with a picture, sky first', () {
    final at = DateTime(2027, 1, 5);
    DreamBoard board(String id, DreamSpace space) => DreamBoard(
          id: id,
          space: space,
          title: 'Board $id',
          period: const DreamPeriod.free(),
          background: const [Colors.white],
          layers: [],
          createdAt: at,
        );
    AlbumEntry picture(String source, String path, int day,
            {AlbumKind kind = AlbumKind.board}) =>
        AlbumEntry(
          id: '$source$day',
          path: path,
          kind: kind,
          source: source,
          title: source,
          createdAt: DateTime(2027, 1, day),
        );
    final boards = DreamWidgetData.boards(
      [board('s1', DreamSpace.sky), board('s2', DreamSpace.sky)],
      [board('g1', DreamSpace.garden)],
      [
        picture('g1', '/g1.png', 1),
        picture('s1', '/s1-old.png', 1),
        picture('s1', '/s1-new.png', 2),
        // A comparison and a missing file are no board pictures.
        picture('s2', '/s2.png', 3, kind: AlbumKind.compare),
        picture('s2', '/gone.png', 4),
      ],
      exists: (path) => path != '/gone.png',
    );
    expect(boards.map((b) => b['id']), ['s1', 'g1']);
    expect(boards.first['path'], '/s1-new.png');
    expect(boards.last['space'], 'garden');
    expect(jsonDecode(DreamWidgetData.encode(boards)), boards);
  });

  test('a widget pick follows its picture in the album', () {
    AlbumEntry entry(String id, AlbumKind kind, String source, int day) =>
        AlbumEntry(
          id: id,
          path: '/$id.png',
          kind: kind,
          source: source,
          title: source,
          space: 'sky',
          createdAt: DateTime(2027, 1, day),
        );
    expect(DreamWidgetData.pickKey(7), 'dream_widget_pick_7');
    expect(DreamWidgetData.pickKey(null), 'dream_widget_pick');
    final old = entry('a1', AlbumKind.board, 's1', 1);
    final pick = DreamWidgetData.pick(old, '/shared/a1.png');
    expect(pick['path'], '/shared/a1.png');
    final album = [
      old,
      entry('a2', AlbumKind.board, 's1', 3),
      entry('c1', AlbumKind.compare, 's1', 4),
    ];
    // A board saved again: the newer picture of the same board.
    expect(DreamWidgetData.current(pick, album)?.id, 'a2');
    // Gone from the album: nothing.
    expect(DreamWidgetData.current(pick, [album[2]]), isNull);
    expect(DreamWidgetData.current('nonsense', album), isNull);
  });
}
