import 'package:flutter/material.dart';

/// The backgrounds a board can have: one colour, or colours that run from
/// the top to the foot.
abstract final class DreamBackgrounds {
  static const solids = <Color>[
    Color(0xFFFFFFFF),
    Color(0xFFF4F1EA),
    Color(0xFFF3E9D2),
    Color(0xFFFFF4D6),
    Color(0xFFFFE9A8),
    Color(0xFFFFD23F),
    Color(0xFFF2A65A),
    Color(0xFFFFD3A5),
    Color(0xFFFBE3E8),
    Color(0xFFF6C9D0),
    Color(0xFFFF8FB8),
    Color(0xFFFF4FA3),
    Color(0xFFEE4266),
    Color(0xFFC8553D),
    Color(0xFF8C2F39),
    Color(0xFFC9A57F),
    Color(0xFF8B6B4A),
    Color(0xFFE5EFD9),
    Color(0xFFB8D8BA),
    Color(0xFF5F7F5A),
    Color(0xFF2F4A35),
    Color(0xFF3BCEAC),
    Color(0xFFCFF4EC),
    Color(0xFFCFE3F0),
    Color(0xFF9FC5E8),
    Color(0xFF4F86C6),
    Color(0xFF2F4858),
    Color(0xFF1B2A4A),
    Color(0xFFE8DDF7),
    Color(0xFFC3A6E8),
    Color(0xFF7B4FBF),
    Color(0xFF540D6E),
    Color(0xFFD8D2C4),
    Color(0xFF8A8580),
    Color(0xFF3A3632),
    Color(0xFF111111),
  ];

  static const gradients = <List<Color>>[
    [Color(0xFFFBE3E8), Color(0xFFF7CAD3)],
    [Color(0xFF9FC5E8), Color(0xFFF6D6E3)],
    [Color(0xFFFFD3A5), Color(0xFFFD6585)],
    [Color(0xFFE9F0E1), Color(0xFFD3E0C6)],
    [Color(0xFFFFF4D6), Color(0xFFFFD23F)],
    [Color(0xFF141428), Color(0xFF2B2350)],
    [Color(0xFF0F2027), Color(0xFF2C5364)],
    [Color(0xFFFFE29F), Color(0xFFFFA99F), Color(0xFFFF719A)],
    [Color(0xFFA1C4FD), Color(0xFFC2E9FB)],
    [Color(0xFFD4FC79), Color(0xFF96E6A1)],
    [Color(0xFFFBC2EB), Color(0xFFA6C1EE)],
    [Color(0xFFFDCBF1), Color(0xFFE6DEE9)],
    [Color(0xFF84FAB0), Color(0xFF8FD3F4)],
    [Color(0xFFF6D365), Color(0xFFFDA085)],
    [Color(0xFFFF9A9E), Color(0xFFFECFEF)],
    [Color(0xFF667EEA), Color(0xFF764BA2)],
    [Color(0xFF30CFD0), Color(0xFF330867)],
    [Color(0xFFFFECD2), Color(0xFFFCB69F)],
    [Color(0xFFE0C3FC), Color(0xFF8EC5FC)],
    [Color(0xFF43E97B), Color(0xFF38F9D7)],
    [Color(0xFFFA709A), Color(0xFFFEE140)],
    [Color(0xFF2B5876), Color(0xFF4E4376)],
    [Color(0xFF232526), Color(0xFF414345)],
    [Color(0xFF000000), Color(0xFF434343)],
    [Color(0xFFFFFFFF), Color(0xFFECE9E6)],
    [Color(0xFFF3E9D2), Color(0xFFC9A57F)],
    [Color(0xFF5F7F5A), Color(0xFF2F4A35)],
    [Color(0xFF1B2A4A), Color(0xFF4F86C6), Color(0xFFF6D6E3)],
    [Color(0xFF540D6E), Color(0xFFEE4266), Color(0xFFFFD23F)],
    [Color(0xFF0F0C29), Color(0xFF302B63), Color(0xFF24243E)],
    [Color(0xFFFDFCFB), Color(0xFFE2D1C3)],
    [Color(0xFFFF5F6D), Color(0xFFFFC371)],
  ];
}

/// Picks a background: one of the ready ones, or a colour of one's own,
/// with a second colour to run into.
class BackgroundSheet extends StatefulWidget {
  const BackgroundSheet({super.key, required this.current, required this.tr});
  final List<Color> current;
  final bool tr;

  @override
  State<BackgroundSheet> createState() => _BackgroundSheetState();
}

class _BackgroundSheetState extends State<BackgroundSheet> {
  var _tab = 0;
  late HSVColor _top = HSVColor.fromColor(widget.current.first);
  late HSVColor? _foot = widget.current.length > 1
      ? HSVColor.fromColor(widget.current.last)
      : null;

  /// Which of the two own colours the sliders change.
  var _editingFoot = false;

  static const _ink = Color(0xFFF4F1EA);

  List<Color> get _own =>
      [_top.toColor(), if (_foot case final f?) f.toColor()];

  Widget _swatch(List<Color> bg, {double w = 52, double h = 76}) =>
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.pop(context, bg),
        child: Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
            color: bg.first,
            gradient: bg.length > 1
                ? LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: bg)
                : null,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white24),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final tr = widget.tr;
    final labels = tr
        ? const ['Düz', 'Geçişli', 'Kendi rengin']
        : const ['Solid', 'Gradient', 'Your own'];
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * .55,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final (i, l) in labels.indexed)
                    ChoiceChip(
                      label: Text(l),
                      selected: _tab == i,
                      onSelected: (_) => setState(() => _tab = i),
                    ),
                ],
              ),
            ),
            Expanded(
              child: switch (_tab) {
                0 => GridView.count(
                    crossAxisCount: 6,
                    padding: const EdgeInsets.all(16),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: .7,
                    children: [
                      for (final c in DreamBackgrounds.solids) _swatch([c]),
                    ],
                  ),
                1 => GridView.count(
                    crossAxisCount: 6,
                    padding: const EdgeInsets.all(16),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: .7,
                    children: [
                      for (final g in DreamBackgrounds.gradients) _swatch(g),
                    ],
                  ),
                _ => _ownPicker(tr),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _ownPicker(bool tr) {
    final editing = _editingFoot ? (_foot ?? _top) : _top;
    void set(HSVColor c) => setState(() {
          if (_editingFoot) {
            _foot = c;
          } else {
            _top = c;
          }
        });
    Widget slider(String label, double value, double max,
            ValueChanged<double> onChanged, List<Color> track) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              SizedBox(
                width: 74,
                child: Text(label,
                    style: const TextStyle(color: _ink, fontSize: 13)),
              ),
              Expanded(
                child: Container(
                  height: 28,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: LinearGradient(colors: track),
                  ),
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      trackHeight: 0,
                      activeTrackColor: Colors.transparent,
                      inactiveTrackColor: Colors.transparent,
                      thumbColor: Colors.white,
                      overlayShape: SliderComponentShape.noOverlay,
                    ),
                    child: Slider(value: value, max: max, onChanged: onChanged),
                  ),
                ),
              ),
            ],
          ),
        );
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        Row(
          children: [
            Container(
              width: 70,
              height: 110,
              decoration: BoxDecoration(
                color: _own.first,
                gradient: _own.length > 1
                    ? LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: _own)
                    : null,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white24),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: Text(tr ? 'Üst renk' : 'Top colour'),
                        selected: !_editingFoot,
                        onSelected: (_) => setState(() => _editingFoot = false),
                      ),
                      ChoiceChip(
                        label: Text(tr ? 'Alt renk' : 'Foot colour'),
                        selected: _editingFoot,
                        onSelected: (_) => setState(() {
                          _editingFoot = true;
                          _foot ??= _top.withHue((_top.hue + 40) % 360);
                        }),
                      ),
                    ],
                  ),
                  if (_foot != null)
                    TextButton(
                      onPressed: () => setState(() {
                        _foot = null;
                        _editingFoot = false;
                      }),
                      child: Text(tr ? 'Tek renk yap' : 'Make it one colour'),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        slider(
          tr ? 'Renk' : 'Hue',
          editing.hue,
          360,
          (v) => set(editing.withHue(v)),
          [
            for (var h = 0; h <= 360; h += 60)
              HSVColor.fromAHSV(1, h.toDouble(), 1, 1).toColor(),
          ],
        ),
        slider(
          tr ? 'Doygunluk' : 'Saturation',
          editing.saturation,
          1,
          (v) => set(editing.withSaturation(v)),
          [
            editing.withSaturation(0).toColor(),
            editing.withSaturation(1).toColor(),
          ],
        ),
        slider(
          tr ? 'Parlaklık' : 'Brightness',
          editing.value,
          1,
          (v) => set(editing.withValue(v)),
          [Colors.black, editing.withValue(1).toColor()],
        ),
        const SizedBox(height: 12),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: _ink,
            foregroundColor: Colors.black,
            minimumSize: const Size.fromHeight(48),
          ),
          onPressed: () => Navigator.pop(context, _own),
          child: Text(tr ? 'Bu rengi kullan' : 'Use this colour'),
        ),
      ],
    );
  }
}
