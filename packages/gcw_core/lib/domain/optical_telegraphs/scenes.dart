/// Zeichnungen der Telegrafen. Die Umrisse stammen aus der alten App, in deren
/// Entwurfsmaßen.
///
/// Beim Eingeben sind alle Stellungen zu sehen und antippbar, im Ergebnis nur
/// die gesetzten.
library;

import '../../src/display_input.dart';
import '../../src/painter_scene.dart';

typedef _Outline = List<(double, double)>;

// Masten, Köpfe und Rahmen gehören zum Bild und leuchten nie.
const _mast = 0xFF9E9E9E;
const _frame = 0xFF000000;
const _invisible = 0x00000000;

PainterTone _tone(bool on) => on ? PainterTone.active : PainterTone.inactive;

/// Die Arme aus [arms]; ohne [all] nur die gesetzten.
List<PainterShape> _arms(
  Map<String, _Outline> arms,
  Set<String> lit, {
  required bool all,
}) => [
  for (final MapEntry(key: name, value: outline) in arms.entries)
    if (all || lit.contains(name))
      PainterPolygon(outline, id: name, tone: _tone(lit.contains(name))),
];

_Outline _rect(double x, double y, double width, double height) => [
  (x, y),
  (x + width, y),
  (x + width, y + height),
  (x, y + height),
];

// --- Pasley ---------------------------------------------------------------

const _pasleyArms = <String, _Outline>{
  '1': [(30, 88), (80, 88), (80, 102), (30, 102)],
  '2': [(50, 40), (90, 80), (80, 90), (40, 50)],
  '3': [(102, 30), (102, 80), (88, 80), (88, 30)],
  '4': [(100, 80), (140, 40), (150, 50), (110, 90)],
  '5': [(160, 88), (110, 88), (110, 102), (160, 102)],
  '6': [(100, 110), (110, 100), (150, 140), (140, 150)],
  '7': [(80, 100), (90, 110), (50, 150), (40, 140)],
};

PainterScene _pasley(Set<String> lit, {required bool all}) =>
    PainterScene(190, 230, [
      const PainterCircle(95, 95, 13, color: _mast),
      const PainterPolygon([
        ...[(20.0, 210.0), (90.0, 210.0), (90.0, 120.0), (100.0, 120.0)],
        ...[(100.0, 210.0), (170.0, 210.0), (170.0, 220.0), (20.0, 220.0)],
      ], color: _mast),
      ..._arms(_pasleyArms, lit, all: all),
    ]);

PainterScene pasleyScene(Set<String> lit) => _pasley(lit, all: false);

final pasleyInput = DisplayInput(
  segments: _pasleyArms.keys.toList(),
  scene: (lit) => _pasley(lit, all: true),
);

// --- Popham ---------------------------------------------------------------

const _pophamArms = <String, _Outline>{
  '1': [(40, 45), (45, 50), (20, 70), (10, 62)],
  '2': [(10, 35), (40, 35), (40, 45), (10, 45)],
  '3': [(45, 30), (20, 10), (10, 15), (40, 35)],
  '4': [(55, 30), (80, 10), (90, 15), (60, 35)],
  '5': [(60, 35), (90, 35), (90, 45), (60, 45)],
  '6': [(55, 50), (60, 45), (90, 60), (80, 70)],
  'a': [(40, 115), (45, 120), (20, 140), (10, 130)],
  'b': [(10, 105), (40, 105), (40, 115), (10, 115)],
  'c': [(45, 100), (20, 80), (10, 90), (40, 105)],
  'd': [(55, 100), (60, 105), (90, 90), (80, 80)],
  'e': [(60, 105), (90, 105), (90, 115), (60, 115)],
  'f': [(55, 120), (60, 115), (90, 130), (80, 140)],
};

PainterScene _popham(Set<String> lit, {required bool all}) =>
    PainterScene(100, 172, [
      const PainterPolygon([
        ...[(0.0, 160.0), (45.0, 160.0), (45.0, 120.0), (40.0, 115.0)],
        ...[(40.0, 105.0), (45.0, 100.0), (45.0, 50.0), (40.0, 45.0)],
        ...[(40.0, 35.0), (45.0, 30.0), (55.0, 30.0), (60.0, 35.0)],
        ...[(60.0, 45.0), (55.0, 50.0), (55.0, 100.0), (60.0, 105.0)],
        ...[(60.0, 115.0), (55.0, 120.0), (55.0, 160.0), (100.0, 160.0)],
        ...[(100.0, 170.0), (0.0, 170.0)],
      ], color: _mast),
      ..._arms(_pophamArms, lit, all: all),
    ]);

PainterScene pophamScene(Set<String> lit) => _popham(lit, all: false);

final pophamInput = DisplayInput(
  segments: _pophamArms.keys.toList(),
  scene: (lit) => _popham(lit, all: true),
);

// --- Murray ---------------------------------------------------------------

const _murrayShutters = {
  ...{'1': (5.0, 5.0), '2': (45.0, 5.0)},
  ...{'3': (5.0, 35.0), '4': (45.0, 35.0)},
  ...{'5': (5.0, 65.0), '6': (45.0, 65.0)},
};

PainterScene murrayScene(Set<String> lit) => PainterScene(80, 90, [
  for (final (x, y) in _murrayShutters.values)
    PainterPolygon(_rect(x - 1.5, y - 1.5, 33, 23), color: _frame),
  for (final MapEntry(key: name, value: (x, y)) in _murrayShutters.entries)
    PainterPolygon(
      _rect(x, y, 30, 20),
      id: name,
      tone: _tone(lit.contains(name)),
    ),
]);

final murrayInput = DisplayInput(
  segments: _murrayShutters.keys.toList(),
  scene: murrayScene,
);

// --- Steinheil ------------------------------------------------------------

const _steinheilPoints = {
  ...{'a': (15.0, 20.0), 'b': (40.0, 20.0), 'c': (65.0, 20.0)},
  ...{'d': (90.0, 20.0), 'e': (15.0, 60.0), 'f': (40.0, 60.0)},
  ...{'g': (65.0, 60.0), 'h': (90.0, 60.0)},
};

/// Punkte, die eine Linie verbindet, wenn beide gesetzt sind.
const _steinheilLines = [
  ...['ab', 'bc', 'cd', 'ef', 'fg', 'gh'],
  ...['af', 'be', 'bg', 'cf', 'ch', 'dg'],
];

PainterScene steinheilScene(Set<String> lit) => PainterScene(105, 80, [
  for (final MapEntry(key: name, value: (x, y)) in _steinheilPoints.entries)
    PainterCircle(x, y, 10, id: name, tone: _tone(lit.contains(name))),
  for (final line in _steinheilLines)
    if (lit.contains(line[0]) && lit.contains(line[1]))
      _line(_steinheilPoints[line[0]]!, _steinheilPoints[line[1]]!),
]);

/// Dünnes Rechteck; die Verbindungen sind waagerecht oder schräg.
PainterPolygon _line((double, double) from, (double, double) to) {
  final (x1, y1) = from;
  final (x2, y2) = to;
  return PainterPolygon([
    (x1, y1 - 1),
    (x2, y2 - 1),
    (x2, y2 + 1),
    (x1, y1 + 1),
  ]);
}

final steinheilInput = DisplayInput(
  segments: _steinheilPoints.keys.toList(),
  scene: steinheilScene,
);

// --- Winkeralphabet -------------------------------------------------------

/// Arm mit Flagge und dazu die größere Fläche, auf die man tippen kann.
const _flags = <String, ({_Outline flag, _Outline zone})>{
  'l1': (
    flag: [(90, 10), (140, 10), (140, 120), (130, 120), (130, 60), (90, 60)],
    zone: [(185, 120), (130, 120), (11, 0), (185, 0)],
  ),
  'l2': (
    flag: [(50, 40), (130, 120), (120, 130), (80, 90), (50, 120), (10, 80)],
    zone: [(130, 120), (11, 0), (0, 0), (0, 130), (120, 130)],
  ),
  'l3': (
    flag: [(10, 130), (120, 130), (120, 140), (60, 140), (60, 180), (10, 180)],
    zone: [(120, 120), (0, 120), (0, 247), (120, 140)],
  ),
  'l4': (
    flag: [(40, 220), (120, 140), (130, 150), (90, 190), (120, 220), (80, 260)],
    zone: [(120, 140), (0, 247), (0, 262), (115, 262), (130, 150)],
  ),
  'l5': (
    flag: [
      ...[(130, 150), (140, 150), (140, 210)],
      ...[(180, 210), (180, 260), (130, 260)],
    ],
    zone: [(185, 150), (130, 150), (115, 262), (185, 262)],
  ),
  'r1': (
    flag: [(280, 10), (230, 10), (230, 120), (240, 120), (240, 60), (280, 60)],
    zone: [(185, 120), (240, 120), (360, 0), (185, 0)],
  ),
  'r2': (
    flag: [(240, 120), (320, 40), (360, 80), (320, 120), (290, 90), (250, 130)],
    zone: [(240, 120), (360, 0), (360, 130), (250, 130)],
  ),
  'r3': (
    flag: [
      ...[(250, 130), (360, 130), (360, 180)],
      ...[(310, 180), (310, 140), (250, 140)],
    ],
    zone: [(250, 120), (360, 120), (360, 239), (250, 140)],
  ),
  'r4': (
    flag: [
      ...[(240, 150), (250, 140), (330, 220)],
      ...[(290, 260), (250, 220), (280, 190)],
    ],
    zone: [(250, 140), (360, 239), (360, 262), (255, 262), (240, 150)],
  ),
  'r5': (
    flag: [
      ...[(230, 150), (240, 150), (240, 260)],
      ...[(190, 260), (190, 210), (230, 210)],
    ],
    zone: [(185, 150), (240, 150), (255, 262), (185, 262)],
  ),
};

PainterScene _semaphore(Set<String> lit, {required bool all}) =>
    PainterScene(370, 262, [
      const PainterCircle(185, 55, 25, color: _mast),
      const PainterCircle(185, 120, 35, color: _mast),
      for (final MapEntry(key: name, value: (:flag, :zone)) in _flags.entries)
        if (all || lit.contains(name)) ...[
          PainterPolygon(flag, tone: _tone(lit.contains(name))),
          if (all)
            PainterPolygon(
              zone,
              id: name,
              tone: _tone(lit.contains(name)),
              color: _invisible,
            ),
        ],
    ]);

PainterScene semaphoreScene(Set<String> lit) => _semaphore(lit, all: false);

/// Ganz oben und ganz unten steht ein Arm allein auf seiner Seite; dazwischen
/// höchstens zwei. Nur so sind die Zeichen des Alphabets möglich.
Set<String> _tapFlag(Set<String> lit, String flag) {
  if (lit.contains(flag)) return lit.difference({flag});
  final side = flag[0];
  final alone = {'${side}1', '${side}5'};
  final others = {
    for (final name in lit)
      if (name.startsWith(side)) name,
  };
  final next = {...lit, flag};
  if (alone.contains(flag)) return next.difference(others);
  next.removeAll(alone);
  // Beim dritten Arm geht der untere der beiden anderen.
  final between = others.difference(alone).toList()..sort();
  if (between.length == 2) next.remove(between.last);
  return next;
}

final semaphoreInput = DisplayInput(
  segments: _flags.keys.toList(),
  scene: (lit) => _semaphore(lit, all: true),
  tap: _tapFlag,
);
