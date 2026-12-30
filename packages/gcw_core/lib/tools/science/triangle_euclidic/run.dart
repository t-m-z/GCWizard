/// Dreiecksgeometrie in der Ebene: das Tool.
library;

import '../../../domain/measures/measures.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'logic/given_values.dart';
import 'logic/triangle.dart';
import 'logic/triangle_scene.dart';
import 'model.dart';

const _pointFields = ['point_a', 'point_b', 'point_c'];
const _valueFields = ['side_a', 'side_b', 'side_c', 'alpha', 'beta', 'gamma'];

/// Größere Zahlen verlieren beim Rechnen zu viele Stellen.
const _limit = 1e12;

double? _number(String text) {
  final value = double.tryParse(
    text.trim().replaceFirst(',', '.').replaceAll('−', '-'),
  );
  return value == null || !value.isFinite || value.abs() > _limit
      ? null
      : value;
}

/// `3 4`, `3; 4`, `3,5 4,5`, `3.5, 4.5` oder `3,4`.
Point? _point(String text) {
  final wide = text.trim().split(RegExp(r'\s*;\s*|,?\s+'));
  final parts = wide.length == 1 ? wide.single.split(',') : wide;
  if (parts.length != 2) return null;
  final x = _number(parts[0]), y = _number(parts[1]);
  return x == null || y == null ? null : (x, y);
}

final class TriangleEuclidicTool extends CalcTool<TriangleEuclidicModel> {
  const TriangleEuclidicTool();

  @override
  ToolDefinition get definition => triangleEuclidicDefinition;

  @override
  TriangleEuclidicModel create(FieldValues values) {
    final points = values.choice('given') == 'points';
    return (
      points: points,
      texts: {
        for (final id in points ? _pointFields : _valueFields)
          id: values.text(id),
      },
    );
  }

  @override
  Result<ToolOutput> run(TriangleEuclidicModel model, RunContext ctx) =>
      (model.points ? _fromPoints(model.texts) : _fromValues(model.texts)).map(
        _output,
      );

  static Result<List<Triangle>> _fromPoints(Map<String, String> texts) {
    final points = <Point>[];
    for (final MapEntry(key: field, value: text) in texts.entries) {
      final point = _point(text);
      if (point == null) {
        return Err(
          AppException('error_triangle_point', fields: {'field': field}),
        );
      }
      points.add(point);
    }
    final triangle = Triangle.of(points[0], points[1], points[2]);
    return triangle == null
        ? const Err(
            AppException(
              'error_triangle_invalid',
              fields: {'field': 'point_a'},
            ),
          )
        : Ok([triangle]);
  }

  static Result<List<Triangle>> _fromValues(Map<String, String> texts) {
    final values = <String, double>{};
    for (final MapEntry(key: field, value: text) in texts.entries) {
      if (text.trim().isEmpty) continue;
      final value = _number(text);
      if (value == null || value <= 0) {
        return Err(
          AppException('error_triangle_number', fields: {'field': field}),
        );
      }
      values[field] = value;
    }
    if (values.length != 3 || !values.keys.any((id) => id.startsWith('side'))) {
      return Err(
        AppException(
          'error_triangle_values',
          fields: {'field': 'given', 'count': values.length},
        ),
      );
    }
    final found = trianglesOf(
      a: values['side_a'],
      b: values['side_b'],
      c: values['side_c'],
      alpha: values['alpha'],
      beta: values['beta'],
      gamma: values['gamma'],
    );
    return found.isEmpty
        ? const Err(
            AppException(
              'error_triangle_impossible',
              fields: {'field': 'given'},
            ),
          )
        : Ok(found);
  }

  static String _key(String name) => 'triangle_euclidic.$name';

  static ToolOutput _output(List<Triangle> found) {
    final triangle = found.first;
    final (exA, exB, exC) = triangle.excircles;
    return SectionsOutput([
      (labelKey: _key('triangle'), output: _values(triangle)),
      if (found.length > 1)
        (labelKey: _key('second'), output: _values(found[1])),
      (
        labelKey: _key('points'),
        output: _points([
          ..._named('', triangle.corners, 'ABC'),
          ..._named('midpoint', triangle.midpoints),
          ..._named('altitude_foot', triangle.altitudeFeet),
          ..._named('incircle_touch', triangle.incircleTouches),
          ..._named('excircle_touch', triangle.excircleTouches),
          ..._named('nine_point_touch', triangle.ninePointTouches),
        ]),
      ),
      (
        labelKey: _key('centers'),
        output: _points([
          for (final (i, center) in triangle.centers.indexed)
            (_key('x${i + 1}'), center),
        ]),
      ),
      (
        labelKey: _key('circles'),
        output: TableOutput(
          [_key('circle'), _key('center'), _key('radius')],
          [
            for (final (name, circle) in [
              ('incircle', triangle.incircle),
              ('circumcircle', triangle.circumcircle),
              ('nine_point_circle', triangle.ninePointCircle),
              ('excircle_a', exA),
              ('excircle_b', exB),
              ('excircle_c', exC),
            ])
              [
                _key(name),
                '${_text(circle.center.$1)} ${_text(circle.center.$2)}',
                _text(circle.radius),
              ],
          ],
          translatedColumns: const {0},
          sortTranslated: false,
        ),
      ),
      (
        labelKey: _key('drawing'),
        output: SceneOutput(
          [triangleScene(triangle)],
          name: 'triangle',
          display: '',
          large: true,
        ),
      ),
      (
        labelKey: _key('drawing_excircles'),
        output: SceneOutput(
          [triangleScene(triangle, excircles: true)],
          name: 'triangle_excircles',
          display: '',
          large: true,
        ),
      ),
      (
        labelKey: _key('legend'),
        output: TableOutput(
          [_key('color')],
          [
            for (final name in const [
              'sides',
              'circles',
              'nine_point',
              'medians',
              'altitudes',
              'centers',
            ])
              [_key('legend_$name')],
          ],
          translatedColumns: const {0},
          sortTranslated: false,
        ),
      ),
    ]);
  }

  static Iterable<(String, Point)> _named(
    String name,
    Triple<Point> points, [
    String letters = 'abc',
  ]) => [
    for (final (i, point) in [points.$1, points.$2, points.$3].indexed)
      (name.isEmpty ? letters[i] : _key('${name}_${letters[i]}'), point),
  ];

  static ToolOutput _points(List<(String, Point?)> points) => TableOutput(
    [_key('point'), _key('x'), _key('y')],
    [
      for (final (name, point) in points)
        point == null
            ? [name, '–', '–']
            : [name, _text(point.$1), _text(point.$2)],
    ],
    translatedColumns: const {0},
    sortTranslated: false,
  );

  static ToolOutput _values(Triangle triangle) {
    final (alpha, beta, gamma) = triangle.angles;
    Iterable<(String, String)> each(String name, Triple<double> lengths) => [
      for (final (letter, length) in [
        ('a', lengths.$1),
        ('b', lengths.$2),
        ('c', lengths.$3),
      ])
        ('${name}_$letter', _text(length)),
    ];
    return TableOutput(
      [_key('quantity'), _key('value')],
      [
        for (final (name, value) in [
          ('side_a', _text(triangle.a)),
          ('side_b', _text(triangle.b)),
          ('side_c', _text(triangle.c)),
          ('alpha', _text(alpha)),
          ('beta', _text(beta)),
          ('gamma', _text(gamma)),
          (
            'kind',
            _key(
              triangle.equilateral
                  ? 'kind_equilateral'
                  : triangle.isosceles
                  ? 'kind_isosceles'
                  : 'kind_scalene',
            ),
          ),
          (
            'kind_of_angles',
            _key(
              const [
                'kind_acute',
                'kind_right',
                'kind_obtuse',
              ][triangle.widest + 1],
            ),
          ),
          ('perimeter', _text(triangle.perimeter)),
          ('area', _text(triangle.area)),
          ...each('altitude', triangle.altitudes),
          ...each('median', triangle.medians),
          ...each('bisector', triangle.bisectors),
        ])
          [_key(name), value],
      ],
      translatedColumns: const {0, 1},
      sortTranslated: false,
    );
  }

  static String _text(double value) => decimalText(value, 3);
}

ToolEntry createEntry() => const ToolEntry(TriangleEuclidicTool());
