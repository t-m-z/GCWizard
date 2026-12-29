/// Namen der Hochzeitstage: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'anniversaries.dart';
import 'definition.dart';
import 'model.dart';

final class WeddingAnniversariesTool
    extends CalcTool<WeddingAnniversariesModel> {
  const WeddingAnniversariesTool();

  @override
  ToolDefinition get definition => weddingAnniversariesDefinition;

  @override
  WeddingAnniversariesModel create(FieldValues values) =>
      (country: values.choice('country'));

  @override
  Result<ToolOutput> run(WeddingAnniversariesModel model, RunContext ctx) => Ok(
    TableOutput(
      const ['wedding_anniversaries.years', 'wedding_anniversaries.name'],
      [
        for (final MapEntry(key: years, value: names)
            in anniversaries[model.country]!.entries)
          for (final name in names.split(' '))
            [years, 'wedding_anniversaries.$name'],
      ],
      translatedColumns: const {1},
      sortTranslated: false,
    ),
  );
}

ToolEntry createEntry() => const ToolEntry(WeddingAnniversariesTool());
