import 'package:gcw_core/gcw_core.dart';
import 'package:gcw_core/tool_entries.g.dart';
import 'package:test/test.dart';

void main() {
  test('32 Richtungen, je 11,25° weiter', () {
    expect(compassRose, hasLength(32));
    for (final (i, point) in compassRose.indexed) {
      expect(point.degrees, i * 11.25);
      expect(compassPointAt(point.degrees), same(point));
    }
  });

  test('ganze Umdrehungen zählen nicht, Werte dazwischen haben keine', () {
    for (final degrees in [45.0, 405.0, -315.0]) {
      expect(compassPointAt(degrees)?.symbolKey, 'compass.ne');
    }
    expect(compassPointAt(360)?.symbolKey, 'compass.n');
    for (final degrees in [44.9, 11.0, double.nan, double.infinity]) {
      expect(compassPointAt(degrees), isNull);
    }
  });

  test('die Peilungen der Tools, die sie in der alten App hatten', () {
    final fields = {
      for (final entry in toolEntries)
        for (final field in entry.tool.definition.body.fields)
          if (field.kind case DecimalFieldKind(compass: true))
            '${entry.tool.definition.id}.${field.id}',
    };
    expect(fields, {
      'waypoint_projection.bearing',
      'coords_crossbearing.bearing_a',
      'coords_crossbearing.bearing_b',
      'coords_intersectbearings.bearing_a',
      'coords_intersectbearings.bearing_b',
      'coords_intersectbearingcircle.bearing',
      'coords_orthogonalprojection_bearing.bearing',
    });
  });
}
