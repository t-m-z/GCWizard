/// Ersetzen: Buchstaben und Gruppen durch andere: das Tool.
library;

import '../../../domain/substitution/substitution.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class SubstitutionTool extends CalcTool<SubstitutionModel> {
  const SubstitutionTool();

  @override
  ToolDefinition get definition => substitutionDefinition;

  @override
  SubstitutionModel create(FieldValues values) => (
    input: values.text('input'),
    rules: values.text('rules'),
    caseSensitive: values.flag('case_sensitive'),
  );

  @override
  Result<ToolOutput> run(SubstitutionModel model, RunContext ctx) {
    final rules = <String, String>{};
    for (final line in model.rules.split(RegExp(r'\r?\n'))) {
      if (line.trim().isEmpty) continue;
      // Ab dem zweiten Zeichen, damit sich auch `=` ersetzen lässt.
      final split = line.indexOf('=', 1);
      if (split < 0) {
        return Err(
          AppException(
            'error_substitution_rule',
            fields: {'field': 'rules', 'rule': line},
          ),
        );
      }
      // Die erste Regel für ein Zeichen gilt.
      rules.putIfAbsent(
        line.substring(0, split),
        () => line.substring(split + 1),
      );
    }
    return Ok(
      TextOutput(
        substitution(model.input, rules, caseSensitive: model.caseSensitive),
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(SubstitutionTool());
