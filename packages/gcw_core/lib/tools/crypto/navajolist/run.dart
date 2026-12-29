/// Navajo-Liste: das Tool.
library;

import '../../../domain/navajo/navajo_dictionary.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class NavajoListTool extends CalcTool<NavajoListModel> {
  const NavajoListTool();

  @override
  ToolDefinition get definition => navajolistDefinition;

  @override
  NavajoListModel create(FieldValues values) =>
      (words: values.choice('source') == 'dictionary');

  @override
  Result<ToolOutput> run(NavajoListModel model, RunContext ctx) => Ok(
    TableOutput(
      const ['navajolist.english', 'navajolist.navajo'],
      model.words
          ? [
              for (final (term, code) in navajoDictionary) [term, code],
            ]
          : [
              for (final MapEntry(:key, :value) in navajoAlphabet.entries)
                for (final code in value) [key, code],
            ],
    ),
  );
}

ToolEntry createEntry() => const ToolEntry(NavajoListTool());
