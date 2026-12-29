/// Projektile und Geschosse: das Tool.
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

final class ProjectilesTool extends CalcTool<ProjectilesModel> {
  const ProjectilesTool();

  @override
  ToolDefinition get definition => projectilesDefinition;

  @override
  ProjectilesModel create(FieldValues values) => (
    calculate: values.choice('calculate'),
    mass: values.decimal('mass'),
    massUnit: values.unit('mass_unit'),
    velocity: values.decimal('velocity'),
    velocityUnit: values.unit('velocity_unit'),
    energy: values.decimal('energy'),
    energyUnit: values.unit('energy_unit'),
  );

  @override
  Result<ToolOutput> run(ProjectilesModel model, RunContext ctx) {
    final error = negativeValue({
      if (model.calculate != 'mass') 'mass': model.mass,
      if (model.calculate != 'velocity') 'velocity': model.velocity,
      if (model.calculate != 'energy') 'energy': model.energy,
    });
    if (error != null) return Err(error);
    final massUnit = unitOf(ctx, 'mass', model.massUnit);
    final velocityUnit = unitOf(ctx, 'velocity', model.velocityUnit);
    final energyUnit = unitOf(ctx, 'energy', model.energyUnit);
    // Masse in kg, Geschwindigkeit in m/s, Energie in J.
    final m = toBaseUnit(model.mass, massUnit) / 1000;
    final v = toBaseUnit(model.velocity, velocityUnit);
    final e = toBaseUnit(model.energy, energyUnit);
    final (value, unit) = switch (model.calculate) {
      'energy' => (m * v * v / 2, energyUnit),
      'mass' => (2 * e / v / v * 1000, massUnit),
      _ => (sqrt(2 * e / m), velocityUnit),
    };
    return definedValue(value).map((value) => measureOutput(value, unit));
  }
}

ToolEntry createEntry() => const ToolEntry(ProjectilesTool());
