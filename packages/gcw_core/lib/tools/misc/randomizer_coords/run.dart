/// Zufällige Koordinaten: das Tool.
library;

import 'dart:math';

import '../../../domain/coordinates/geodesy.dart';
import '../../../domain/coordinates/input.dart';
import '../../../domain/coordinates/output.dart';
import '../../../domain/measures/measures.dart';
import '../../../src/map_scene.dart';
import '../../../domain/randomizer/seeded_random.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class RandomizerCoordsTool extends CalcTool<RandomizerCoordsModel> {
  const RandomizerCoordsTool();

  @override
  ToolDefinition get definition => randomizerCoordsDefinition;

  @override
  RandomizerCoordsModel create(FieldValues values) => (
    count: values.integer('count'),
    circle: values.choice('area') == 'circle',
    first: values.coordinate('first'),
    second: values.coordinate('second'),
    distance: values.decimal('distance'),
    unit: values.unit('unit'),
    seed: values.integer('seed'),
  );

  @override
  Result<ToolOutput> run(RandomizerCoordsModel model, RunContext ctx) {
    if (negativeValue({if (model.circle) 'distance': model.distance})
        case final error?)
      return Err(error);
    final random = SeededRandom(model.seed);
    final read = readCoordinates([
      model.first,
      if (!model.circle) model.second,
    ]);
    return read.map((given) {
      final ellipsoid = model.first.ellipsoid;
      final radius = model.distance * lengthUnit(model.unit, ctx).factor;
      final Coordinate Function() next;
      final List<MapLine> lines;
      if (model.circle) {
        next = () => _inCircle(random, given.single, radius, ellipsoid);
        lines = [circleLine(given.single, radius, ellipsoid)];
      } else {
        final [northWest, southEast] = given;
        next = () => _inBounds(random, northWest, southEast);
        lines = const [];
      }
      return pointsOutput(
        [for (var i = 0; i < model.count; i++) next()],
        labelKey: 'randomizer.result',
        inputs: [
          for (final (i, point) in given.indexed)
            MapPoint(
              point,
              i == 0 ? 'randomizer_coords.first' : 'randomizer_coords.second',
            ),
        ],
        lines: lines,
      );
    });
  }

  /// Jede Fläche gleicher Größe wird gleich oft getroffen.
  static Coordinate _inBounds(
    SeededRandom random,
    Coordinate northWest,
    Coordinate southEast,
  ) {
    final south = sin(degToRadian(southEast.latitude));
    final north = sin(degToRadian(northWest.latitude));
    // Liegt die Ostkante westlich, geht der Bereich über den 180. Längengrad.
    final difference = southEast.longitude - northWest.longitude;
    // Von -180° bis 180° ist es die ganze Erde; beide Werte meinen denselben
    // Längengrad und kommen hier gleich an.
    final around = difference == 0 && northWest.longitude.abs() == 180;
    final width = around || difference < 0 ? difference + 360 : difference;
    return normalizeCoordinate(
      radianToDeg(asin(south + (north - south) * random.nextDouble())),
      northWest.longitude + width * random.nextDouble(),
    );
  }

  static Coordinate _inCircle(
    SeededRandom random,
    Coordinate center,
    double radius,
    Ellipsoid ellipsoid,
  ) {
    const earthRadius = 6371008.8;
    final half = min(radius / earthRadius, pi) / 2;
    final distance =
        2 * earthRadius * asin(sqrt(random.nextDouble()) * sin(half));
    return projection(center, random.nextDouble() * 360, distance, ellipsoid);
  }
}

ToolEntry createEntry() => const ToolEntry(RandomizerCoordsTool());
