/// Farben nach RAL Classic: das Tool.
library;

import '../../../domain/colors/color_lists.dart';
import 'logic/colors.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final List<NamedColor> _colors = [
  for (final MapEntry(:key, value: (color, german, english))
      in ralColors.entries)
    (
      code: key,
      color: color,
      nameKey: 'ralcolorcodes.name_$key',
      search: '$german $english RAL $key',
    ),
];

final class RalcolorcodesTool extends CalcTool<RalcolorcodesModel> {
  const RalcolorcodesTool();

  @override
  ToolDefinition get definition => ralcolorcodesDefinition;

  @override
  RalcolorcodesModel create(FieldValues values) =>
      (search: values.text('search'));

  @override
  Result<ToolOutput> run(RalcolorcodesModel model, RunContext ctx) =>
      searchColors(model.search, _colors);
}

ToolEntry createEntry() => const ToolEntry(RalcolorcodesTool());
