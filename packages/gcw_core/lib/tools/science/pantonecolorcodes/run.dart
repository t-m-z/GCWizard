/// Farben nach Pantone: das Tool.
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
  for (final MapEntry(:key, :value) in pantoneColors.entries)
    (code: key, color: value, nameKey: null, search: ''),
];

final class PantonecolorcodesTool extends CalcTool<PantonecolorcodesModel> {
  const PantonecolorcodesTool();

  @override
  ToolDefinition get definition => pantonecolorcodesDefinition;

  @override
  PantonecolorcodesModel create(FieldValues values) =>
      (search: values.text('search'));

  @override
  Result<ToolOutput> run(PantonecolorcodesModel model, RunContext ctx) =>
      searchColors(model.search, _colors);
}

ToolEntry createEntry() => const ToolEntry(PantonecolorcodesTool());
