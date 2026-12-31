/// Projektile und Geschosse: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const projectilesDefinition = ToolDefinition(
  id: 'projectiles',
  aliases: [ToolAlias('Projectiles_projectiles')],
  titleKey: 'tool.projectiles',
  descriptionKey: 'projectiles.description',
  category: 'science',
  body: FormBody([
    FieldSpec(
      'calculate',
      'projectiles.calculate',
      ChoiceFieldKind([
        Choice('energy', 'projectiles.calculate_energy'),
        Choice('mass', 'projectiles.calculate_mass'),
        Choice('velocity', 'projectiles.calculate_velocity'),
      ]),
      defaultValue: 'energy',
    ),
    FieldSpec(
      'mass',
      'projectiles.mass',
      DecimalFieldKind(),
      defaultValue: 8.0,
      when: ShowWhen('calculate', {'energy', 'velocity'}),
    ),
    FieldSpec(
      'mass_unit',
      'projectiles.mass_unit',
      UnitFieldKind(category: 'mass'),
      defaultValue: 'gram',
    ),
    FieldSpec(
      'velocity',
      'projectiles.velocity',
      DecimalFieldKind(),
      defaultValue: 350.0,
      when: ShowWhen('calculate', {'energy', 'mass'}),
    ),
    FieldSpec(
      'velocity_unit',
      'projectiles.velocity_unit',
      UnitFieldKind(category: 'velocity'),
      defaultValue: 'meters_per_second',
    ),
    FieldSpec(
      'energy',
      'projectiles.energy',
      DecimalFieldKind(),
      defaultValue: 500.0,
      when: ShowWhen('calculate', {'mass', 'velocity'}),
    ),
    FieldSpec(
      'energy_unit',
      'projectiles.energy_unit',
      UnitFieldKind(category: 'energy'),
      defaultValue: 'joule',
    ),
  ]),
  keywords: ['projectiles.keywords'],
);
