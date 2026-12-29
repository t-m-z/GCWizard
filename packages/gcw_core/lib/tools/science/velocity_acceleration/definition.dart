/// Geschwindigkeit und Beschleunigung: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const velocityAccelerationDefinition = ToolDefinition(
  id: 'velocity_acceleration',
  aliases: [ToolAlias('VelocityAcceleration_velocity_acceleration')],
  titleKey: 'tool.velocity_acceleration',
  category: 'science',
  body: FormBody([
    FieldSpec(
      'calculate',
      'velocity_acceleration.calculate',
      ChoiceFieldKind([
        Choice(
          'distance_velocity',
          'velocity_acceleration.calculate_distance_velocity',
        ),
        Choice(
          'distance_acceleration',
          'velocity_acceleration.calculate_distance_acceleration',
        ),
        Choice(
          'velocity_distance',
          'velocity_acceleration.calculate_velocity_distance',
        ),
        Choice(
          'velocity_acceleration',
          'velocity_acceleration.calculate_velocity_acceleration',
        ),
        Choice(
          'time_velocity',
          'velocity_acceleration.calculate_time_velocity',
        ),
        Choice(
          'time_acceleration',
          'velocity_acceleration.calculate_time_acceleration',
        ),
        Choice(
          'acceleration_velocity',
          'velocity_acceleration.calculate_acceleration_velocity',
        ),
        Choice(
          'acceleration_distance',
          'velocity_acceleration.calculate_acceleration_distance',
        ),
      ]),
      defaultValue: 'velocity_distance',
    ),
    FieldSpec(
      'distance',
      'velocity_acceleration.distance',
      DecimalFieldKind(),
      defaultValue: 100.0,
    ),
    FieldSpec(
      'distance_unit',
      'velocity_acceleration.distance_unit',
      UnitFieldKind(category: 'length'),
      defaultValue: 'meter',
    ),
    FieldSpec(
      'time',
      'velocity_acceleration.time',
      DecimalFieldKind(),
      defaultValue: 10.0,
    ),
    FieldSpec(
      'time_unit',
      'velocity_acceleration.time_unit',
      UnitFieldKind(category: 'time'),
      defaultValue: 'second',
    ),
    FieldSpec(
      'velocity',
      'velocity_acceleration.velocity',
      DecimalFieldKind(),
      defaultValue: 50.0,
    ),
    FieldSpec(
      'velocity_unit',
      'velocity_acceleration.velocity_unit',
      UnitFieldKind(category: 'velocity'),
      defaultValue: 'kilometers_per_hour',
    ),
    FieldSpec(
      'acceleration',
      'velocity_acceleration.acceleration',
      DecimalFieldKind(),
      defaultValue: 9.81,
    ),
    FieldSpec(
      'acceleration_unit',
      'velocity_acceleration.acceleration_unit',
      UnitFieldKind(category: 'acceleration'),
      defaultValue: 'meters_per_square_second',
    ),
  ]),
  keywords: ['velocity_acceleration.keywords'],
);
