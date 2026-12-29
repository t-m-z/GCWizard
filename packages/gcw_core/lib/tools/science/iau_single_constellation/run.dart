/// Ein Sternbild mit Karte: das Tool.
library;

import 'dart:typed_data';

import '../../../domain/astronomy/constellations.dart';
import '../../../src/symbol_table.dart' show readSymbolImages;
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

const _chartsPath =
    'lib/tools/science/iau_single_constellation/assets/constellations.zip';

final class IauSingleConstellationTool
    extends CalcTool<IauSingleConstellationModel> {
  const IauSingleConstellationTool();

  @override
  ToolDefinition get definition => iauSingleConstellationDefinition;

  @override
  IauSingleConstellationModel create(FieldValues values) => (
    constellation: constellations.firstWhere(
      (c) => c.id == values.choice('constellation'),
    ),
  );

  @override
  Future<Result<ToolOutput>> run(
    IauSingleConstellationModel model,
    RunContext ctx,
  ) async {
    final c = model.constellation;
    final Uint8List? chart;
    try {
      chart = readSymbolImages(
        await ctx.assets!.loadBytes(_chartsPath),
      )['${c.id}.png'];
    } on Object {
      // Bewusst breit: App und Dateisystem melden eine fehlende Datei mit
      // verschiedenen Klassen.
      return const Err(
        AppException('error_constellation_asset', kind: ErrorKind.io),
      );
    }
    return Ok(
      SectionsOutput([
        if (chart != null)
          (
            labelKey: 'iau_single_constellation.chart',
            output: BinaryOutput(
              chart,
              mime: 'image/png',
              name: '${c.id}.png',
              display: c.iauName,
            ),
          ),
        (
          labelKey: 'iau_single_constellation.data',
          output: TableOutput(
            const [
              'iau_single_constellation.property',
              'iau_single_constellation.text',
            ],
            [
              ['constellation.name', 'constellation.name_${c.id}'],
              ['constellation.iau_name', c.iauName],
              ['constellation.iau', c.iau],
              ['constellation.nasa', c.nasa],
              ['constellation.position', c.position],
              ['constellation.visibility', c.visibility],
              ['constellation.area', c.area],
              ['constellation.star', c.star],
              ['constellation.magnitude', c.magnitude],
            ],
            translatedColumns: const {0, 1},
            sortTranslated: false,
          ),
        ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(IauSingleConstellationTool());
