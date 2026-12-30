/// Liste der Sternbilder: das Tool.
library;

import '../../../domain/astronomy/constellations.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class IauConstellationTool extends CalcTool<IauConstellationModel> {
  const IauConstellationTool();

  @override
  ToolDefinition get definition => iauConstellationDefinition;

  @override
  IauConstellationModel create(FieldValues values) =>
      (show: values.choice('show'));

  @override
  Result<ToolOutput> run(IauConstellationModel model, RunContext ctx) => Ok(
    TableOutput(
      ['constellation.name', 'constellation.${model.show}'],
      [
        for (final c in constellations)
          [
            'constellation.name_${c.id}',
            switch (model.show) {
              'iau_name' => c.iauName,
              'magnitude' => c.magnitude,
              'area' => c.area,
              'visibility' => c.visibility,
              'position' => c.position,
              'iau' => c.iau,
              'nasa' => c.nasa,
              _ => c.star,
            },
          ],
      ],
      links: TableLinks('iau_single_constellation', 'constellation', {
        for (final c in constellations) 'constellation.name_${c.id}': c.id,
      }),
      translatedColumns: {0, if (model.show == 'position') 1},
    ),
  );
}

ToolEntry createEntry() => const ToolEntry(IauConstellationTool());
