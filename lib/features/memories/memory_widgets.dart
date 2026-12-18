import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../design_system/nature/nature.dart';
import '../../design_system/nature/nature_form.dart';
import '../../design_system/nature/nature_sheet.dart';
import 'memory_repository.dart';

bool _tr(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'tr';

/// The picture of [photo], or a soft square when its file is gone.
Widget memoryImage(MemoryPhoto photo, {BoxFit fit = BoxFit.cover}) => Image(
      image: memoryProvider(photo),
      fit: fit,
      errorBuilder: (_, __, ___) =>
          ColoredBox(color: Colors.black.withValues(alpha: .08)),
    );

/// The image of [photo], read at a size fit for the screen and for posters.
ImageProvider memoryProvider(MemoryPhoto photo) =>
    photo.path.startsWith('assets/')
        ? AssetImage(photo.path)
        : ResizeImage(FileImage(File(photo.path)), width: 720);

/// Asks where the picture comes from: the camera or the gallery.
Future<ImageSource?> askPictureSource(
  BuildContext context, {
  required String title,
  String? detail,
}) {
  final isTr = _tr(context);
  return showNatureSheet<ImageSource>(
    context,
    title: title,
    detail: detail,
    builder: (sheet, setState) {
      final p = NaturePalette(context);
      Widget option(IconData icon, String label, ImageSource source) => InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => Navigator.of(sheet).pop(source),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Row(
                children: [
                  Icon(icon, color: p.ink),
                  const SizedBox(width: 16),
                  Expanded(child: Text(label, style: FormText.option(p))),
                ],
              ),
            ),
          );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          option(Icons.photo_camera_outlined,
              isTr ? 'Fotoğraf çek' : 'Take a photo', ImageSource.camera),
          option(
              Icons.photo_library_outlined,
              isTr ? 'Galeriden seç' : 'Choose from gallery',
              ImageSource.gallery),
        ],
      );
    },
  );
}

/// A row of pictures with a square to add one more. A long press on a
/// picture offers to remove it.
class MemoryStrip extends StatelessWidget {
  const MemoryStrip({
    super.key,
    required this.photos,
    required this.onAdd,
    required this.color,
    this.size = 92,
    this.addLabel,
  });

  final List<MemoryPhoto> photos;
  final VoidCallback onAdd;
  final Color color;
  final double size;
  final String? addLabel;

  Future<void> _remove(BuildContext context, MemoryPhoto photo) async {
    final isTr = _tr(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isTr ? 'Fotoğraf silinsin mi?' : 'Remove this photo?'),
        content: Text(isTr
            ? 'Fotoğraf Mira’dan silinir. Galerindeki kopyası kalır.'
            : 'It is removed from Mira. The copy in your gallery stays.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(MaterialLocalizations.of(ctx).cancelButtonLabel)),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(isTr ? 'Sil' : 'Remove')),
        ],
      ),
    );
    if (ok == true) await MemoryRepository.instance.remove(photo.id);
  }

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final isTr = _tr(context);
    return SizedBox(
      height: size,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          Semantics(
            button: true,
            label: addLabel ?? (isTr ? 'Fotoğraf ekle' : 'Add a photo'),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: onAdd,
              child: Container(
                width: size,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: color.withValues(alpha: .45)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_a_photo_outlined, color: p.text(color)),
                    const SizedBox(height: 6),
                    Text(addLabel ?? (isTr ? 'Ekle' : 'Add'),
                        textAlign: TextAlign.center,
                        style: FormText.detail(p)
                            .copyWith(color: p.text(color), fontSize: 12)),
                  ],
                ),
              ),
            ),
          ),
          for (final photo in photos)
            Padding(
              padding: const EdgeInsets.only(left: 10),
              child: GestureDetector(
                onLongPress: () => _remove(context, photo),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox.square(
                      dimension: size, child: memoryImage(photo)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
