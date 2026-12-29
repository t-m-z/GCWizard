/// Schiefer Wurf: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const ballisticsDefinition = ToolDefinition(
  id: 'ballistics',
  aliases: [ToolAlias('Ballistics_ballistics')],
  titleKey: 'tool.ballistics',
  category: 'science',
  body: FormBody([
    FieldSpec(
      'given',
      'ballistics.given',
      ChoiceFieldKind([
        Choice('angle_velocity', 'ballistics.given_angle_velocity'),
        Choice('angle_duration', 'ballistics.given_angle_duration'),
        Choice('angle_distance', 'ballistics.given_angle_distance'),
        Choice('duration_distance', 'ballistics.given_duration_distance'),
        Choice('velocity_duration', 'ballistics.given_velocity_duration'),
        Choice('velocity_distance', 'ballistics.given_velocity_distance'),
      ]),
      defaultValue: 'angle_velocity',
    ),
    FieldSpec(
      'angle',
      'ballistics.angle',
      DecimalFieldKind(),
      defaultValue: 45.0,
    ),
    FieldSpec(
      'velocity',
      'ballistics.velocity',
      DecimalFieldKind(),
      defaultValue: 20.0,
    ),
    FieldSpec(
      'velocity_unit',
      'ballistics.velocity_unit',
      UnitFieldKind(category: 'velocity'),
      defaultValue: 'meters_per_second',
    ),
    FieldSpec(
      'duration',
      'ballistics.duration',
      DecimalFieldKind(),
      defaultValue: 3.0,
    ),
    FieldSpec(
      'duration_unit',
      'ballistics.duration_unit',
      UnitFieldKind(category: 'time'),
      defaultValue: 'second',
    ),
    FieldSpec(
      'distance',
      'ballistics.distance',
      DecimalFieldKind(),
      defaultValue: 40.0,
    ),
    FieldSpec(
      'distance_unit',
      'ballistics.distance_unit',
      UnitFieldKind(category: 'length'),
      defaultValue: 'meter',
    ),
    FieldSpec(
      'height',
      'ballistics.height',
      DecimalFieldKind(),
      defaultValue: 0.0,
    ),
    FieldSpec(
      'height_unit',
      'ballistics.height_unit',
      UnitFieldKind(category: 'length'),
      defaultValue: 'meter',
    ),
    FieldSpec(
      'acceleration',
      'ballistics.acceleration',
      DecimalFieldKind(),
      defaultValue: 9.81,
    ),
    FieldSpec(
      'acceleration_unit',
      'ballistics.acceleration_unit',
      UnitFieldKind(category: 'acceleration'),
      defaultValue: 'meters_per_square_second',
    ),
    FieldSpec(
      'drag',
      'ballistics.drag',
      ChoiceFieldKind([
        Choice('none', 'ballistics.drag_none'),
        Choice('newton', 'ballistics.drag_newton'),
        Choice('newton_separate', 'ballistics.drag_newton_separate'),
      ]),
      defaultValue: 'none',
    ),
    FieldSpec(
      'mass',
      'ballistics.mass',
      DecimalFieldKind(),
      defaultValue: 430.0,
    ),
    FieldSpec(
      'mass_unit',
      'ballistics.mass_unit',
      UnitFieldKind(category: 'mass'),
      defaultValue: 'gram',
    ),
    FieldSpec(
      'diameter',
      'ballistics.diameter',
      DecimalFieldKind(),
      defaultValue: 22.0,
    ),
    FieldSpec(
      'diameter_unit',
      'ballistics.diameter_unit',
      UnitFieldKind(category: 'length'),
      defaultValue: 'centimeter',
    ),
    FieldSpec(
      'coefficient',
      'ballistics.coefficient',
      DecimalFieldKind(),
      defaultValue: 0.47,
    ),
    FieldSpec(
      'density',
      'ballistics.density',
      DecimalFieldKind(),
      defaultValue: 1.2,
    ),
    FieldSpec(
      'density_unit',
      'ballistics.density_unit',
      UnitFieldKind(category: 'density'),
      defaultValue: 'kilogram_per_cubic_meter',
    ),
  ]),
  keywords: ['ballistics.keywords'],
  licenses: [
    ToolLicenseOnlineArticle(
      author: 'de.wikipedia.org and contributors',
      title: 'Wurfparabel',
      sourceUrl: 'https://de.wikipedia.org/wiki/Wurfparabel',
      licenseType: ToolLicenseType.ccBySa4,
    ),
  ],
);
