/// Daten der „Elements of Geocaching“: das Tool.
library;

import '../../../domain/periodic_table/elements_of_geocaching.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import '../_common/element_details.dart';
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
    if (element != null) return Ok(geocachingDetails(element));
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
        links: TableLinks('elementsofgeocaching', 'element', {
          for (final element in geocachingElements)
            element.nameKey: element.symbol,
        }, column: 1),
        translatedColumns: const {1},
        sortTranslated: false,
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(ElementsofgeocachingDataviewTool());
