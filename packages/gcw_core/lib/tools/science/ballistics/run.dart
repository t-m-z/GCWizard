/// Schiefer Wurf: das Tool.
library;

import '../../../domain/measures/measures.dart';
import 'logic/flight.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

/// Felder mit Einheit und ihre Kategorie.
const _categories = {
  'velocity': 'velocity',
  'duration': 'time',
  'distance': 'length',
  'height': 'length',
  'acceleration': 'acceleration',
  'mass': 'mass',
  'diameter': 'length',
  'density': 'density',
};

final class BallisticsTool extends CalcTool<BallisticsModel> {
  const BallisticsTool();

  @override
  ToolDefinition get definition => ballisticsDefinition;

  @override
  BallisticsModel create(FieldValues values) => (
    given: values.choice('given'),
    drag: values.choice('drag'),
    angle: values.decimal('angle'),
    coefficient: values.decimal('coefficient'),
    measures: {
      for (final id in _categories.keys)
        id: (value: values.decimal(id), unit: values.unit('${id}_unit')),
    },
  );

  @override
  Result<ToolOutput> run(BallisticsModel model, RunContext ctx) {
    final given = model.given.split('_');
    final drag = model.drag != 'none';
    if (drag && model.given != 'angle_velocity') {
      return const Err(AppException('error_ballistics_drag'));
    }
    if (model.angle.abs() > 90)
      return const Err(AppException('error_ballistics_angle'));
    final used = {
      ...given.where((id) => id != 'angle'),
      'height',
      'acceleration',
      if (drag) ...['mass', 'diameter', 'density'],
    };
    final error = negativeValue({
      for (final id in used) id: model.measures[id]!.value,
      if (drag) 'coefficient': model.coefficient,
    });
    if (error != null) return Err(error);
    final units = {
      for (final MapEntry(key: id, value: category) in _categories.entries)
        id: unitOf(ctx, category, model.measures[id]!.unit),
    };
    double si(String id) => toBaseUnit(model.measures[id]!.value, units[id]!);
    double? ifGiven(String id) => given.contains(id) ? si(id) : null;
    final (gravity, height) = (si('acceleration'), si('height'));
    final launch = launches(
      angle: given.contains('angle') ? model.angle : null,
      velocity: ifGiven('velocity'),
      duration: ifGiven('duration'),
      distance: ifGiven('distance'),
      gravity: gravity,
      height: height,
    );
    // Gramm und g/m³ sind die Basis der Einheiten, hier zählt nur ihr Verhältnis.
    final factor = drag
        ? dragFactor(
            mass: si('mass'),
            diameter: si('diameter'),
            coefficient: model.coefficient,
            density: si('density'),
          )
        : 0.0;
    final flights = <Flight>[];
    for (final (angle, velocity) in launch) {
      final result = factor == 0
          ? flight(angle, velocity, gravity, height)
          : model.drag == 'newton'
          ? flightWithDrag(angle, velocity, gravity, height, factor)
          : flightWithSeparateDrag(angle, velocity, gravity, height, factor);
      if (result == null)
        return const Err(AppException('error_ballistics_duration'));
      if (![
        result.duration,
        result.distance,
        result.maxHeight,
        result.maxVelocity,
      ].every((value) => value.isFinite)) {
        return const Err(AppException('error_measures_undefined'));
      }
      flights.add(result);
    }
    if (flights.isEmpty)
      return const Err(AppException('error_ballistics_impossible'));
    return Ok(
      SectionsOutput([
        for (final (i, flight) in flights.indexed)
          (
            labelKey: flights.length == 1
                ? 'result'
                : i == 0
                ? 'ballistics.flat'
                : 'ballistics.steep',
            output: TableOutput(
              const ['ballistics.quantity', 'ballistics.value'],
              [
                ['ballistics.angle', '${roundedText(flight.angle)}°'],
                for (final (label, value, unit) in [
                  ('velocity', flight.velocity, 'velocity'),
                  ('duration', flight.duration, 'duration'),
                  ('distance', flight.distance, 'distance'),
                  ('max_height', flight.maxHeight, 'height'),
                  ('max_velocity', flight.maxVelocity, 'velocity'),
                ])
                  [
                    'ballistics.$label',
                    measureOutput(value, units[unit]!).display,
                  ],
              ],
              translatedColumns: const {0},
              sortTranslated: false,
            ),
          ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(BallisticsTool());
