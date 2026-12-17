import 'dart:ui';

/// Where a board hangs.
enum DreamSpace {
  /// What the user dreams of: boards that hang in the sky.
  sky,

  /// What came true: boards that bloom in the garden.
  garden,
}

/// The two spaces' names, kept in one place so they are easy to change.
abstract final class DreamNames {
  static String of(DreamSpace space, bool tr) => switch (space) {
        DreamSpace.sky => tr ? 'Gök' : 'Sky',
        DreamSpace.garden => tr ? 'Bahçe' : 'Garden',
      };

  static String tagline(DreamSpace space, bool tr) => switch (space) {
        DreamSpace.sky =>
          tr ? 'Hayallerin burada asılı durur.' : 'Your dreams hang here.',
        DreamSpace.garden =>
          tr ? 'Gerçekleşenler burada açar.' : 'What came true blooms here.',
      };
}

/// The span a board is about.
enum PeriodKind { year, month, free }

class DreamPeriod {
  const DreamPeriod.year(this.year)
      : kind = PeriodKind.year,
        month = null;
  const DreamPeriod.month(this.year, int this.month) : kind = PeriodKind.month;
  const DreamPeriod.free()
      : kind = PeriodKind.free,
        year = 0,
        month = null;

  final PeriodKind kind;
  final int year;
  final int? month;

  /// Two boards are about the same span.
  bool same(DreamPeriod other) =>
      kind == other.kind && year == other.year && month == other.month;

  Map<String, dynamic> toJson() => {
        'kind': kind.name,
        'year': year,
        if (month != null) 'month': month,
      };

  static DreamPeriod fromJson(Object? json) {
    if (json is! Map) return const DreamPeriod.free();
    final year = (json['year'] as num?)?.toInt() ?? 0;
    return switch (json['kind']) {
      'year' => DreamPeriod.year(year),
      'month' => DreamPeriod.month(year, (json['month'] as num?)?.toInt() ?? 1),
      _ => const DreamPeriod.free(),
    };
  }
}

enum LayerType { photo, text, sticker }

/// How a photo is framed.
enum PhotoFrame { none, white, polaroid, rounded, circle }

/// One thing laid on a board. Its place is the centre, as a share of the
/// board's width and height, so a board looks the same at every size.
class BoardLayer {
  BoardLayer({
    required this.id,
    required this.type,
    this.x = .5,
    this.y = .5,
    this.width = .5,
    this.rotation = 0,
    this.path,
    this.aspect = 1,
    this.frame = PhotoFrame.none,
    this.filter = 0,
    this.text,
    this.font = 0,
    this.color = const Color(0xFF222222),
    this.paper,
    this.align = TextAlign.center,
    this.sticker,
  });

  final String id;
  final LayerType type;
  double x, y;

  /// As a share of the board's width.
  double width;
  double rotation;

  // Photos.
  String? path;

  /// Height over width.
  double aspect;
  PhotoFrame frame;
  int filter;

  // Words.
  String? text;
  int font;
  Color color;

  /// A strip of paper behind the words.
  Color? paper;
  TextAlign align;

  // Stickers: an emoji, or the name of a drawn sticker.
  String? sticker;

  BoardLayer copy({String? id}) => BoardLayer.fromJson({
        ...toJson(),
        if (id != null) 'id': id,
      })!;

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'x': x,
        'y': y,
        'width': width,
        'rotation': rotation,
        if (path != null) 'path': path,
        'aspect': aspect,
        if (frame != PhotoFrame.none) 'frame': frame.name,
        if (filter != 0) 'filter': filter,
        if (text != null) 'text': text,
        if (font != 0) 'font': font,
        'color': color.toARGB32(),
        if (paper != null) 'paper': paper!.toARGB32(),
        if (align != TextAlign.center) 'align': align.name,
        if (sticker != null) 'sticker': sticker,
      };

  static BoardLayer? fromJson(Object? json) {
    if (json is! Map) return null;
    final type = LayerType.values.asNameMap()['${json['type']}'];
    final id = json['id'];
    if (type == null || id is! String) return null;
    double d(String k, double fallback) =>
        (json[k] as num?)?.toDouble() ?? fallback;
    return BoardLayer(
      id: id,
      type: type,
      x: d('x', .5),
      y: d('y', .5),
      width: d('width', .5),
      rotation: d('rotation', 0),
      path: json['path'] as String?,
      aspect: d('aspect', 1),
      frame:
          PhotoFrame.values.asNameMap()['${json['frame']}'] ?? PhotoFrame.none,
      filter: (json['filter'] as num?)?.toInt() ?? 0,
      text: json['text'] as String?,
      font: (json['font'] as num?)?.toInt() ?? 0,
      color: Color((json['color'] as num?)?.toInt() ?? 0xFF222222),
      paper:
          json['paper'] == null ? null : Color((json['paper'] as num).toInt()),
      align:
          TextAlign.values.asNameMap()['${json['align']}'] ?? TextAlign.center,
      sticker: json['sticker'] as String?,
    );
  }
}

/// One board: a background with layers, kept as layers so it can be
/// changed again any time.
class DreamBoard {
  DreamBoard({
    required this.id,
    required this.space,
    required this.title,
    required this.period,
    required this.background,
    required this.layers,
    required this.createdAt,
    DateTime? updatedAt,
    this.template,
  }) : updatedAt = updatedAt ?? createdAt;

  final String id;
  final DreamSpace space;
  String title;
  DreamPeriod period;

  /// One colour, or two for a gradient from top to bottom.
  List<Color> background;
  List<BoardLayer> layers;
  final DateTime createdAt;
  DateTime updatedAt;
  String? template;

  /// Logical size every board is laid out in: a 9:16 story.
  static const width = 360.0;
  static const height = 640.0;

  /// Every picture the board shows.
  Iterable<String> get photos => [
        for (final l in layers)
          if (l.type == LayerType.photo && l.path != null) l.path!,
      ];

  DreamBoard copy() => DreamBoard.fromJson(toJson())!;

  Map<String, dynamic> toJson() => {
        'id': id,
        'space': space.name,
        'title': title,
        'period': period.toJson(),
        'background': [for (final c in background) c.toARGB32()],
        'layers': [for (final l in layers) l.toJson()],
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        if (template != null) 'template': template,
      };

  static DreamBoard? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final space = DreamSpace.values.asNameMap()['${json['space']}'];
    final created = DateTime.tryParse('${json['createdAt']}');
    if (id is! String || space == null || created == null) return null;
    final bg = [
      for (final c in (json['background'] as List?) ?? const [])
        if (c is num) Color(c.toInt()),
    ];
    return DreamBoard(
      id: id,
      space: space,
      title: '${json['title'] ?? ''}',
      period: DreamPeriod.fromJson(json['period']),
      background: bg.isEmpty ? const [Color(0xFFF3E9D2)] : bg,
      layers: [
        for (final l in (json['layers'] as List?) ?? const [])
          if (BoardLayer.fromJson(l) case final layer?) layer,
      ],
      createdAt: created,
      updatedAt: DateTime.tryParse('${json['updatedAt']}'),
      template: json['template'] as String?,
    );
  }
}
