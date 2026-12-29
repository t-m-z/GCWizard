/// Alle Hashes eines Textes: das Tool.
library;

import '../../../domain/hashes/hashes.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class HashesOverviewTool extends CalcTool<HashesOverviewModel> {
  const HashesOverviewTool();

  @override
  ToolDefinition get definition => hashesOverviewDefinition;

  @override
  HashesOverviewModel create(FieldValues values) =>
      (input: values.text('input'), key: values.text('key'));

  @override
  Result<ToolOutput> run(HashesOverviewModel model, RunContext ctx) => Ok(
    SectionsOutput([
      if (model.key.isEmpty)
        (
          labelKey: 'hashes_overview.hashes',
          output: _table({
            for (final name in hashNames)
              'member.hashes_$name': hashText(name, model.input),
          }),
        ),
      (
        labelKey: 'hashes_overview.hmac',
        output: _table({
          for (final name in hmacNames)
            'member.hashes_hmac_$name': hmacText(name, model.input, model.key),
        }),
      ),
    ]),
  );

  static ToolOutput _table(Map<String, String> hashes) => TableOutput(
    const ['hashes_overview.algorithm', 'hashes_overview.hash'],
    [
      for (final MapEntry(key: name, value: hash) in hashes.entries)
        [name, hash],
    ],
    translatedColumns: const {0},
    sortTranslated: false,
  );
}

ToolEntry createEntry() => const ToolEntry(HashesOverviewTool());
