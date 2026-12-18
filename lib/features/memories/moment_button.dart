import 'package:flutter/material.dart';

import '../../design_system/nature/nature.dart';
import '../../design_system/nature/nature_sheet.dart';
import '../habit/domain/habit_model.dart';
import 'memory_repository.dart';
import 'memory_widgets.dart';

bool _tr(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'tr';

/// Asks for a photo of [habit] done on [day] and keeps it.
Future<MemoryPhoto?> addMoment(
  BuildContext context,
  Habit habit,
  DateTime day, {
  String? title,
  String? detail,
}) async {
  final isTr = _tr(context);
  final source = await askPictureSource(
    context,
    title: title ?? (isTr ? 'Bu anı sakla' : 'Keep this moment'),
    detail: detail ??
        (isTr
            ? '“${habit.title}” bugün nasıl görünüyordu? Bu fotoğraflar ay sonunda kolajına girer.'
            : 'What did “${habit.title}” look like today? These photos go into your monthly collage.'),
  );
  if (source == null) return null;
  final path = await pickMemoryPicture(source);
  if (path == null) return null;
  final now = DateTime.now();
  return MemoryRepository.instance.add(
    path: path,
    kind: MemoryKind.moment,
    habitId: habit.id,
    takenAt: DateTime(day.year, day.month, day.day, now.hour, now.minute),
  );
}

/// Shows the moment kept for [habit] on [day], with ways to change it.
Future<void> showMoment(BuildContext context, Habit habit, MemoryPhoto photo) {
  final isTr = _tr(context);
  final words = MaterialLocalizations.of(context);
  return showNatureSheet<void>(
    context,
    title: habit.title,
    detail: words.formatMediumDate(photo.takenAt),
    builder: (sheet, setState) {
      final p = NaturePalette(context);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: AspectRatio(aspectRatio: 1, child: memoryImage(photo)),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    shape: const StadiumBorder(),
                    foregroundColor: p.ink,
                    side: BorderSide(color: p.line),
                  ),
                  onPressed: () async {
                    Navigator.pop(sheet);
                    await addMoment(context, habit, photo.takenAt);
                  },
                  icon: const Icon(Icons.autorenew_rounded, size: 20),
                  label: Text(isTr ? 'Değiştir' : 'Replace'),
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                tooltip: isTr ? 'Sil' : 'Remove',
                onPressed: () async {
                  Navigator.pop(sheet);
                  await MemoryRepository.instance.remove(photo.id);
                },
                icon: Icon(Icons.delete_outline_rounded, color: p.clay),
              ),
            ],
          ),
        ],
      );
    },
  );
}

/// A small camera on a done habit; once a photo is kept, its thumbnail.
class MomentButton extends StatelessWidget {
  const MomentButton({
    super.key,
    required this.habit,
    required this.day,
    required this.color,
  });

  final Habit habit;
  final DateTime day;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final isTr = _tr(context);
    final repo = MemoryRepository.instance..load();
    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final photo = repo.momentOn(habit.id, day);
        return Semantics(
          button: true,
          label: photo == null
              ? (isTr ? 'Bu anın fotoğrafını ekle' : 'Add a photo of this')
              : (isTr ? 'Bugünün fotoğrafını gör' : 'See today’s photo'),
          excludeSemantics: true,
          child: InkResponse(
            radius: 24,
            onTap: () => photo == null
                ? addMoment(context, habit, day)
                : showMoment(context, habit, photo),
            child: SizedBox.square(
              dimension: 40,
              child: Center(
                child: photo == null
                    ? Icon(Icons.photo_camera_outlined,
                        size: 20, color: color.withValues(alpha: .85))
                    : Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: color, width: 1.5),
                        ),
                        child: ClipOval(child: memoryImage(photo)),
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}
