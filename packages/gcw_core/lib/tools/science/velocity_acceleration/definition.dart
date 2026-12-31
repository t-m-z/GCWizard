/// Geschwindigkeit und Beschleunigung: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const velocityAccelerationDefinition = ToolDefinition(
  id: 'velocity_acceleration',
  aliases: [ToolAlias('VelocityAcceleration_velocity_acceleration')],
  titleKey: 'tool.velocity_acceleration',
  descriptionKey: 'velocity_acceleration.description',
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
      when: ShowWhen('calculate', {
        'velocity_distance',
        'time_velocity',
        'time_acceleration',
        'acceleration_distance',
      }),
    ),
    FieldSpec(
      'distance_unit',
      'velocity_acceleration.distance_unit',
      UnitFieldKind(category: 'length'),
      defaultValue: 'meter',
      when: ShowWhen('calculate', {
        'distance_velocity',
        'distance_acceleration',
        'velocity_distance',
        'time_velocity',
        'time_acceleration',
        'acceleration_distance',
      }),
    ),
    FieldSpec(
      'time',
      'velocity_acceleration.time',
      DecimalFieldKind(),
      defaultValue: 10.0,
      when: ShowWhen('calculate', {
        'distance_velocity',
        'distance_acceleration',
        'velocity_distance',
        'velocity_acceleration',
        'acceleration_velocity',
        'acceleration_distance',
      }),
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
      when: ShowWhen('calculate', {
        'distance_velocity',
        'time_velocity',
        'acceleration_velocity',
      }),
    ),
    FieldSpec(
      'velocity_unit',
      'velocity_acceleration.velocity_unit',
      UnitFieldKind(category: 'velocity'),
      defaultValue: 'kilometers_per_hour',
      when: ShowWhen('calculate', {
        'distance_velocity',
        'velocity_distance',
        'velocity_acceleration',
        'time_velocity',
        'acceleration_velocity',
      }),
    ),
    FieldSpec(
      'acceleration',
      'velocity_acceleration.acceleration',
      DecimalFieldKind(),
      defaultValue: 9.81,
      when: ShowWhen('calculate', {
        'distance_acceleration',
        'velocity_acceleration',
        'time_acceleration',
      }),
    ),
    FieldSpec(
      'acceleration_unit',
      'velocity_acceleration.acceleration_unit',
      UnitFieldKind(category: 'acceleration'),
      defaultValue: 'meters_per_square_second',
      when: ShowWhen('calculate', {
        'distance_acceleration',
        'velocity_acceleration',
        'time_acceleration',
        'acceleration_velocity',
        'acceleration_distance',
      }),
    ),
  ]),
  keywords: ['velocity_acceleration.keywords'],
);
