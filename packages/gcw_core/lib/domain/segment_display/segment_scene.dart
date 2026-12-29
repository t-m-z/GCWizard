/// Zeichnung einer Segmentanzeige (ADR-0015).
///
/// Die Umrisse stammen unverändert aus der alten App
/// (`segmentdisplay_painter.dart`).
library;

import '../../src/painter_scene.dart';
import '../../src/display_input.dart';
import 'segment_display.dart';

const _a = [(1.0, 0.0), (61.0, 0.0), (53.0, 8.0), (9.0, 8.0)];
const _a1 = [(1.0, 0.0), (30.0, 0.0), (30.0, 4.0), (26.0, 8.0), (9.0, 8.0)];
const _a2 = [(32.0, 0.0), (61.0, 0.0), (53.0, 8.0), (36.0, 8.0), (32.0, 4.0)];
const _b = [
  (62.0, 2.0),
  (62.0, 43.0),
  (58.0, 47.0),
  (54.0, 43.0),
  (54.0, 10.0),
];
const _c = [
  ...[(58.0, 51.0), (62.0, 55.0), (62.0, 96.0), (54.0, 88.0), (54.0, 55.0)],
];
const _d = [(9.0, 90.0), (53.0, 90.0), (61.0, 98.0), (1.0, 98.0)];
const _d1 = [
  (9.0, 90.0),
  (26.0, 90.0),
  (30.0, 94.0),
  (30.0, 98.0),
  (1.0, 98.0),
];
const _d2 = [
  ...[(36.0, 90.0), (53.0, 90.0), (61.0, 98.0), (32.0, 98.0), (32.0, 94.0)],
];
const _e = [(4.0, 51.0), (8.0, 55.0), (8.0, 88.0), (0.0, 96.0), (0.0, 55.0)];
const _f = [(0.0, 2.0), (8.0, 10.0), (8.0, 43.0), (4.0, 47.0), (0.0, 43.0)];
const _g = [
  ...[(9.0, 45.0), (53.0, 45.0), (57.0, 49.0)],
  ...[(53.0, 53.0), (9.0, 53.0), (5.0, 49.0)],
];
const _g1 = [
  ...[(9.0, 45.0), (26.0, 45.0), (30.0, 49.0)],
  ...[(26.0, 53.0), (9.0, 53.0), (5.0, 49.0)],
];
const _g2 = [
  ...[(36.0, 45.0), (53.0, 45.0), (57.0, 49.0)],
  ...[(53.0, 53.0), (36.0, 53.0), (32.0, 49.0)],
];
const _h = [
  ...[(10.0, 10.0), (15.0, 10.0), (25.0, 38.0)],
  ...[(25.0, 43.0), (20.0, 43.0), (10.0, 15.0)],
];
const _j = [
  ...[(47.0, 10.0), (52.0, 10.0), (52.0, 15.0)],
  ...[(42.0, 43.0), (37.0, 43.0), (37.0, 38.0)],
];
const _k = [
  ...[(20.0, 55.0), (25.0, 55.0), (25.0, 60.0)],
  ...[(15.0, 88.0), (10.0, 88.0), (10.0, 83.0)],
];
const _m = [
  ...[(37.0, 55.0), (42.0, 55.0), (52.0, 83.0)],
  ...[(52.0, 88.0), (47.0, 88.0), (37.0, 60.0)],
];

// Bei 14 Segmenten stoßen `i` und `l` flach an die durchgehenden Balken, bei
// 16 laufen sie in die Lücke zwischen den halben Balken hinein.
const _i14 = [
  ...[(35.0, 10.0), (35.0, 43.0), (31.0, 47.0), (27.0, 43.0), (27.0, 10.0)],
];
const _l14 = [
  ...[(31.0, 51.0), (35.0, 55.0), (35.0, 88.0), (27.0, 88.0), (27.0, 55.0)],
];
const _i16 = [(31.0, 6.0), ..._i14];
const _l16 = [
  ...[(31.0, 51.0), (35.0, 55.0), (35.0, 88.0)],
  ...[(31.0, 92.0), (27.0, 88.0), (27.0, 55.0)],
];

const _outlines7 = {
  ...{'a': _a, 'b': _b, 'c': _c, 'd': _d, 'e': _e, 'f': _f, 'g': _g},
};
const _outlines14 = {
  ...{'a': _a, 'b': _b, 'c': _c, 'd': _d, 'e': _e, 'f': _f},
  ...{'g1': _g1, 'g2': _g2, 'h': _h, 'i': _i14, 'j': _j},
  ...{'k': _k, 'l': _l14, 'm': _m},
};
const _outlines16 = {
  ...{'a1': _a1, 'a2': _a2, 'b': _b, 'c': _c, 'd1': _d1, 'd2': _d2},
  ...{'e': _e, 'f': _f, 'g1': _g1, 'g2': _g2, 'h': _h, 'i': _i16},
  ...{'j': _j, 'k': _k, 'l': _l16, 'm': _m},
};

/// Zeichnet eine Anzeige der Bauart [type]; [lit] nennt die leuchtenden
/// Segmente in Grundbeschriftung.
///
/// Jedes Segment ist eine Trefferzone mit seinem Namen, nach [names] in der
/// Beschriftung einer Variante; gezeichnet wird sie wie ihre Grundform.
PainterScene segmentDisplayScene(
  SegmentDisplayType type,
  Iterable<String> lit, {
  Map<String, String>? names,
}) {
  final on = lit.toSet();
  PainterTone tone(String segment) =>
      on.contains(segment) ? PainterTone.active : PainterTone.inactive;
  final outlines = switch (type.base) {
    SegmentDisplayType.seven => _outlines7,
    SegmentDisplayType.sixteen => _outlines16,
    _ => _outlines14,
  };
  return PainterScene(76.5, 99, [
    for (final MapEntry(key: segment, value: points) in outlines.entries)
      PainterPolygon(
        points,
        id: names?[segment] ?? segment,
        tone: tone(segment),
      ),
    PainterCircle(72, 94, 4.5, id: names?['dp'] ?? 'dp', tone: tone('dp')),
  ]);
}

/// Eingabe durch Antippen, in der Beschriftung von [type].
DisplayInput segmentDisplayInput(SegmentDisplayType type) {
  final names = segmentLabels(type);
  return DisplayInput(
    segments: names.values.toList(),
    scene: (lit) => segmentDisplayScene(type, [
      for (final MapEntry(key: segment, value: name) in names.entries)
        if (lit.contains(name)) segment,
    ], names: names),
  );
}
