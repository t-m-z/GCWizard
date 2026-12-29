/// Geschwindigkeit und Beschleunigung: das Tool.
library;

import 'dart:math';

import '../../../domain/measures/measures.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class VelocityAccelerationTool
    extends CalcTool<VelocityAccelerationModel> {
  const VelocityAccelerationTool();

  @override
  ToolDefinition get definition => velocityAccelerationDefinition;

  @override
  VelocityAccelerationModel create(FieldValues values) => (
    calculate: values.choice('calculate'),
    distance: values.decimal('distance'),
    distanceUnit: values.unit('distance_unit'),
    time: values.decimal('time'),
    timeUnit: values.unit('time_unit'),
    velocity: values.decimal('velocity'),
    velocityUnit: values.unit('velocity_unit'),
    acceleration: values.decimal('acceleration'),
    accelerationUnit: values.unit('acceleration_unit'),
  );

  @override
  Result<ToolOutput> run(VelocityAccelerationModel model, RunContext ctx) {
    final [wanted, given] = model.calculate.split('_');
    // Nur diese Felder zählen, vom gesuchten nur die Einheit.
    final used = {given, if (wanted != 'time') 'time' else 'distance'};
    final values = {
      'distance': model.distance,
      'time': model.time,
      'velocity': model.velocity,
      'acceleration': model.acceleration,
    };
    final error = negativeValue({for (final id in used) id: values[id]!});
    if (error != null) return Err(error);
    final units = {
      'distance': unitOf(ctx, 'length', model.distanceUnit),
      'time': unitOf(ctx, 'time', model.timeUnit),
      'velocity': unitOf(ctx, 'velocity', model.velocityUnit),
      'acceleration': unitOf(ctx, 'acceleration', model.accelerationUnit),
    };
    double base(String id) => toBaseUnit(values[id]!, units[id]!);
    final (s, t, v, a) = (
      base('distance'),
      base('time'),
      base('velocity'),
      base('acceleration'),
    );
    return definedValue(switch (model.calculate) {
      'distance_velocity' => v * t,
      'distance_acceleration' => a * t * t / 2,
      'velocity_distance' => s / t,
      'velocity_acceleration' => a * t,
      'time_velocity' => s / v,
      'time_acceleration' => sqrt(2 * s / a),
      'acceleration_velocity' => v / t,
      _ => 2 * s / t / t,
    }).map((value) => measureOutput(value, units[wanted]!));
  }
}

ToolEntry createEntry() => const ToolEntry(VelocityAccelerationTool());
