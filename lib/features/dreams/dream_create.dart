import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../design_system/nature/nature.dart';
import '../../design_system/nature/nature_form.dart';
import '../../design_system/nature/nature_sheet.dart';
import '../memories/memory_repository.dart';
import 'dream_editor_screen.dart';
import 'dream_model.dart';
import 'dream_repository.dart';
import 'dream_templates.dart';

bool _tr(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'tr';

String monthName(int month, bool tr) =>
    DateFormat.MMMM(tr ? 'tr' : 'en').format(DateTime(2000, month));

/// The year a new dream is for: at the end of a year, the next one.
int dreamYear([DateTime? now]) {
  final d = now ?? DateTime.now();
  return d.month == 12 ? d.year + 1 : d.year;
}

/// The title a board about [period] starts with.
String titleFor(DreamSpace space, DreamPeriod period, bool tr) {
  final sky = space == DreamSpace.sky;
  return switch (period.kind) {
    PeriodKind.year => sky
        ? (tr ? '${period.year} hayalim' : 'My ${period.year} dream')
        : (tr
            ? '${period.year}\'de yaşadıklarım'
            : 'What I lived in ${period.year}'),
    PeriodKind.month => sky
        ? (tr
            ? '${monthName(period.month!, tr)} hedefim'
            : 'My ${monthName(period.month!, tr)} goal')
        : (tr
            ? '${monthName(period.month!, tr)}\'da yaptıklarım'
            : 'What I did in ${monthName(period.month!, tr)}'),
    PeriodKind.free =>
      sky ? (tr ? 'Hayalim' : 'My dream') : (tr ? 'Yaptım' : 'I did it'),
  };
}

/// Makes a new board in [space]: what it is about, its photos, then a
/// template; then the editor. Returns the saved board, or null.
Future<DreamBoard?> startDreamBoard(BuildContext context, DreamSpace space,
    {DreamPeriod? period}) async {
  final isTr = _tr(context);
  final now = DateTime.now();
  final options = <DreamPeriod>[
    DreamPeriod.year(space == DreamSpace.sky ? dreamYear(now) : now.year),
    space == DreamSpace.sky && now.day > 20
        ? DreamPeriod.month(
            now.month == 12 ? now.year + 1 : now.year, now.month % 12 + 1)
        : DreamPeriod.month(now.year, now.month),
    const DreamPeriod.free(),
  ];
  var chosen = period ?? options.first;
  final title = TextEditingController(text: titleFor(space, chosen, isTr));
  final ok = await showNatureSheet<bool>(
    context,
    title: space == DreamSpace.sky
        ? (isTr ? 'Neyin hayalini kuruyorsun?' : 'What are you dreaming of?')
        : (isTr ? 'Ne gerçek oldu?' : 'What came true?'),
    detail: DreamNames.tagline(space, isTr),
    builder: (sheet, setState) {
      final p = NaturePalette(context);
      String label(DreamPeriod o) => switch (o.kind) {
            PeriodKind.year => '${o.year}',
            PeriodKind.month => '${monthName(o.month!, isTr)} ${o.year}',
            PeriodKind.free => isTr ? 'Serbest' : 'Any time',
          };
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final o in options)
                ChoicePill(
                  label: label(o),
                  color: p.accent,
                  selected: chosen.same(o),
                  onTap: () => setState(() {
                    final wasDefault =
                        title.text == titleFor(space, chosen, isTr);
                    chosen = o;
                    if (wasDefault) title.text = titleFor(space, o, isTr);
                  }),
                ),
            ],
          ),
          const SizedBox(height: 16),
          LineField(
            controller: title,
            hint: isTr ? 'Panonun adı' : 'Name of the board',
            color: p.accent,
          ),
          const SizedBox(height: 20),
        ],
      );
    },
    action: isTr ? 'Fotoğrafları seç' : 'Choose photos',
    onAction: () => true,
  );
  if (ok != true || !context.mounted) return null;

  // Photos: any number, or none to fill later.
  final paths = <String>[];
  try {
    final files = await ImagePicker().pickMultiImage(
        maxWidth: 1440, maxHeight: 1440, imageQuality: 85, limit: 12);
    paths.addAll(files.map((f) => f.path));
  } catch (_) {}
  if (paths.isEmpty && space == DreamSpace.garden) {
    // A garden can grow from the moments already kept.
    await MemoryRepository.instance.load();
    paths.addAll(MemoryRepository.instance
        .between(
          chosen.kind == PeriodKind.month
              ? DateTime(chosen.year, chosen.month!)
              : DateTime(
                  chosen.kind == PeriodKind.year ? chosen.year : now.year),
          chosen.kind == PeriodKind.month
              ? DateTime(chosen.year, chosen.month! + 1, 0)
              : DateTime(
                  chosen.kind == PeriodKind.year ? chosen.year : now.year,
                  12,
                  31),
        )
        .where((m) => m.kind == MemoryKind.moment)
        .take(8)
        .map((m) => m.path));
  }
  final repo = DreamRepository.instance;
  final kept = [for (final p in paths) await repo.keepPhoto(p)];
  final photos = <TemplatePhoto>[
    for (final p in kept) (path: p, aspect: await photoAspect(p)),
  ];
  if (!context.mounted) return null;
  final input = TemplateInput(
    space: space,
    title: title.text.trim().isEmpty
        ? titleFor(space, chosen, isTr)
        : title.text.trim(),
    subtitle: space == DreamSpace.sky
        ? (isTr ? 'hayal et, başla, sürdür' : 'dream it, start it, keep it')
        : (isTr ? 'birer birer gerçek oldu' : 'one by one, it came true'),
    photos: photos,
    tr: isTr,
    seed: now.millisecond + 1,
  );
  final template = await Navigator.of(context).push<DreamTemplate>(
    MaterialPageRoute(builder: (_) => _TemplatePage(input: input)),
  );
  if (template == null || !context.mounted) return null;
  final board = template.build(input)
    ..period = chosen
    ..title = input.title;
  return editDreamBoard(context, board);
}

class _TemplatePage extends StatelessWidget {
  const _TemplatePage({required this.input});
  final TemplateInput input;

  @override
  Widget build(BuildContext context) {
    final isTr = _tr(context);
    final p = NaturePalette(context);
    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        backgroundColor: p.background,
        surfaceTintColor: Colors.transparent,
        title: Text(isTr ? 'Bir şablonla başla' : 'Start from a template'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Text(
              isTr
                  ? 'Hepsi senin fotoğraflarınla. Seçtikten sonra her şeyi değiştirebilir, yazı ve çıkartma ekleyebilirsin.'
                  : 'All with your photos. Once picked, change anything and add words and stickers.',
              style: FormText.detail(p),
            ),
          ),
          Expanded(
            child: TemplateGrid(
              templates: DreamTemplate.forSpace(input.space),
              input: input,
              isTr: isTr,
              onPick: (t) => Navigator.pop(context, t),
            ),
          ),
        ],
      ),
    );
  }
}
