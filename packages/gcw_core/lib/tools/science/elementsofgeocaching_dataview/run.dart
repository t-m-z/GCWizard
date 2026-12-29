/// Daten der „Elements of Geocaching“: das Tool.
library;

import '../../../domain/periodic_table/elements_of_geocaching.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class ElementsofgeocachingDataviewTool
    extends CalcTool<ElementsofgeocachingDataviewModel> {
  const ElementsofgeocachingDataviewTool();

  @override
  ToolDefinition get definition => elementsofgeocachingDataviewDefinition;

  @override
  ElementsofgeocachingDataviewModel create(FieldValues values) => (
    element: values.choice('element'),
    filter: values.choice('filter'),
    descending: values.flag('descending'),
  );

  @override
  Result<ToolOutput> run(
    ElementsofgeocachingDataviewModel model,
    RunContext ctx,
  ) {
    final element = geocachingElements
        .where((element) => element.symbol.toLowerCase() == model.element)
        .firstOrNull;
    if (element != null) return Ok(_details(element));
    final found = [
      for (final (i, element) in geocachingElements.indexed)
        if (model.filter == 'all' ||
            model.filter == 'group_${element.group}' ||
            model.filter == 'period_${element.period}' ||
            model.filter == element.type)
          ['${i + 1}', element.nameKey],
    ];
    return Ok(
      TableOutput(
        const [
          'elementsofgeocaching_dataview.number',
          'elementsofgeocaching_dataview.element',
        ],
        model.descending ? found.reversed.toList() : found,
        translatedColumns: const {1},
        sortTranslated: false,
      ),
    );
  }

  static ToolOutput _details(GeocachingElement element) => SectionsOutput([
    (
      labelKey: element.nameKey,
      output: TableOutput(
        const [
          'elementsofgeocaching_dataview.property',
          'elementsofgeocaching_dataview.value',
        ],
        [
          ['elementsofgeocaching_dataview.group', '${element.group}'],
          ['elementsofgeocaching_dataview.period', '${element.period}'],
          [
            'elementsofgeocaching_dataview.type',
            'elementsofgeocaching_dataview.filter_${element.type}',
          ],
          [
            'elementsofgeocaching_dataview.color',
            'periodic_table.color_${geocachingTypeColors[element.type]}',
          ],
        ],
        translatedColumns: const {0, 1},
        sortTranslated: false,
      ),
    ),
  ]);
}

ToolEntry createEntry() => const ToolEntry(ElementsofgeocachingDataviewTool());
