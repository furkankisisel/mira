import 'package:flutter/material.dart';

import '../../../../design_system/nature/landscape.dart';
import '../../../../design_system/nature/nature.dart';
import '../../../../design_system/nature/nature_form.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../rhythm/presentation/widgets/sky_painter.dart';

/// Writes down a task for today or tomorrow. A small plant on top grows as
/// the task is written.
///
/// Returns `title`, `description`, `dayOffset` (0 for today, 1 for tomorrow)
/// and `date`, or nothing when it is left.
class DailyTaskDialog extends StatefulWidget {
  final String? initialTitle;
  final String? initialDescription;
  final bool isEditing;

  const DailyTaskDialog({
    super.key,
    this.initialTitle,
    this.initialDescription,
    this.isEditing = false,
  });

  @override
  State<DailyTaskDialog> createState() => _DailyTaskDialogState();
}

class _DailyTaskDialogState extends State<DailyTaskDialog> {
  late final _title = TextEditingController(text: widget.initialTitle ?? '');
  late final _note =
      TextEditingController(text: widget.initialDescription ?? '');
  late bool _withNote = (widget.initialDescription ?? '').trim().isNotEmpty;
  var _tomorrow = false;

  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  bool get _ready => _title.text.trim().isNotEmpty;

  void _done() {
    if (!_ready) return;
    final offset = _tomorrow ? 1 : 0;
    Navigator.of(context).pop({
      'title': _title.text.trim(),
      'description': _withNote ? _note.text.trim() : '',
      'dayOffset': offset,
      'date': DateUtils.dateOnly(DateTime.now()).add(Duration(days: offset)),
      'completed': false,
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = NaturePalette(context);
    final isTr = AppLocalizations.of(context).localeName.startsWith('tr');
    final now = DateTime.now();
    final hour = now.hour + now.minute / 60;
    final sky = SkyTone.of(context, hour);
    // The plant grows with the words, and is full grown at about four.
    final grown = (_title.text.trim().length / 24).clamp(0.0, 1.0);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      backgroundColor: p.card,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 118,
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: grown),
                duration: growTime(context, 500),
                curve: Curves.easeOutCubic,
                builder: (context, grown, child) => CustomPaint(
                  painter: _PlantPainter(hour, p.seed, grown),
                  child: child,
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 22, 24, 0),
                  child: Text(
                    widget.isEditing
                        ? (isTr ? 'Görevi düzenle' : 'Edit task')
                        : (isTr ? 'Yeni görev' : 'New task'),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -.5,
                      color: sky.ink,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
              child: TextField(
                controller: _title,
                autofocus: true,
                maxLines: 3,
                minLines: 1,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _done(),
                style: TextStyle(
                    fontSize: 22, fontWeight: FontWeight.w600, color: p.ink),
                cursorColor: p.accent,
                decoration: InputDecoration(
                  hintText: isTr ? 'Ne yapacaksın?' : 'What will you do?',
                  hintStyle: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w500,
                      color: p.muted.withValues(alpha: .7)),
                  border: InputBorder.none,
                  isCollapsed: true,
                ),
              ),
            ),
            if (!widget.isEditing)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: Row(
                  children: [
                    for (final (later, label) in [
                      (false, isTr ? 'Bugün' : 'Today'),
                      (true, isTr ? 'Yarın' : 'Tomorrow'),
                    ]) ...[
                      _Pill(
                        label: label,
                        selected: _tomorrow == later,
                        onTap: () => setState(() => _tomorrow = later),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 24, 0),
              child: AnimatedSize(
                duration: growTime(context, 220),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topLeft,
                child: _withNote
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 0, 0),
                        child: TextField(
                          controller: _note,
                          autofocus: (widget.initialDescription ?? '').isEmpty,
                          minLines: 2,
                          maxLines: 5,
                          textCapitalization: TextCapitalization.sentences,
                          style: TextStyle(fontSize: 16, color: p.ink),
                          cursorColor: p.accent,
                          decoration: InputDecoration(
                            hintText: isTr ? 'Not' : 'Note',
                            hintStyle: TextStyle(fontSize: 16, color: p.muted),
                            filled: true,
                            fillColor: p.background,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      )
                    : Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: () => setState(() => _withNote = true),
                          icon: Icon(Icons.notes_rounded, color: p.muted),
                          label: Text(isTr ? 'Not ekle' : 'Add a note',
                              style: TextStyle(fontSize: 16, color: p.muted)),
                        ),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 20, 20),
              child: Row(
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(AppLocalizations.of(context).cancel,
                        style: TextStyle(fontSize: 16, color: p.muted)),
                  ),
                  const Spacer(),
                  AnimatedOpacity(
                    duration: growTime(context, 180),
                    opacity: _ready ? 1 : .45,
                    child: FilledButton(
                      onPressed: _ready ? _done : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: p.accent,
                        disabledBackgroundColor: p.accent,
                        foregroundColor: inkOn(p.accent),
                        disabledForegroundColor: inkOn(p.accent),
                        minimumSize: const Size(120, 52),
                        shape: const StadiumBorder(),
                        textStyle: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w600),
                      ),
                      child: Text(widget.isEditing
                          ? (isTr ? 'Kaydet' : 'Save')
                          : (isTr ? 'Ekle' : 'Add')),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(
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
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: growTime(context, 200),
          constraints: const BoxConstraints(minHeight: 46),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? p.accent : p.background,
            borderRadius: BorderRadius.circular(23),
          ),
          child: Text(label,
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: selected ? inkOn(p.accent) : p.ink)),
        ),
      ),
    );
  }
}

class _PlantPainter extends CustomPainter {
  _PlantPainter(this.hour, this.seed, this.grown);
  final double hour;
  final Color seed;
  final double grown;

  @override
  void paint(Canvas canvas, Size size) => paintLandscape(
        canvas,
        Offset.zero & size,
        hour: hour,
        seed: seed,
        sun: .55,
        grown: grown,
        wind: 0,
        treeAt: .84,
        treeSize: 1.25,
        horizonAt: .7,
        arch: .6,
      );

  @override
  bool shouldRepaint(_PlantPainter old) =>
      old.grown != grown || old.hour != hour || old.seed != seed;
}
