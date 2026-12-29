/// Rechenstelle für alle Mitglieder (TOOL-013).
library;

import '../../../domain/irrational_numbers/decimals.dart';
import '../../../domain/irrational_numbers/members.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

/// So viele Funde zeigt die Tabelle auf einmal.
const _shownHits = 100;

final class IrrationalNumbersSearchTool
    extends CalcTool<IrrationalNumbersSearchModel> {
  const IrrationalNumbersSearchTool();

  @override
  ToolDefinition get definition => irrationalNumbersSearchDefinition;

  @override
  IrrationalNumbersSearchModel create(FieldValues values) =>
      IrrationalNumbersSearchModel(
        member: values.member,
        digits: values.text('digits'),
        first: values.integer('first'),
      );

  @override
  Future<Result<ToolOutput>> run(
    IrrationalNumbersSearchModel model,
    RunContext ctx,
  ) async {
    final RegExp pattern;
    switch (decimalsPattern(model.digits, 'digits')) {
      case Ok(:final value):
        pattern = value;
      case Err(:final error):
        return Err(error);
    }
    switch (await loadDecimals(irrationalNumbers[model.member]!, ctx)) {
      case Ok(value: final decimals):
        return _search(decimals, pattern, model.first, ctx);
      case Err(:final error):
        return Err(error);
    }
  }

  Future<Result<ToolOutput>> _search(
    String decimals,
    RegExp pattern,
    int first,
    RunContext ctx,
  ) async {
    final (:count, :hits) = await searchDecimals(
      decimals,
      pattern,
      ctx,
      first: first,
      limit: _shownHits,
    );
    if (count == 0) {
      return Err(
        AppException(
          'error_irrational_not_found',
          fields: {'field': 'digits', 'max': decimals.length},
        ),
      );
    }
    if (hits.isEmpty) {
      return Err(
        AppException(
          'error_irrational_hit',
          fields: {'field': 'first', 'max': count},
        ),
      );
    }
    // Ohne Platzhalter ist jeder Fund gleich der Eingabe.
    final wildcards = !RegExp(r'^[0-9]+$').hasMatch(pattern.pattern);
    return Ok(
      SectionsOutput([
        (labelKey: 'irrationalnumbers.hits', output: NumberOutput(count)),
        (
          labelKey: 'irrationalnumbers.positions',
          output: TableOutput(
            [
              'irrationalnumbers.start',
              'irrationalnumbers.end',
              if (wildcards) 'irrationalnumbers.value',
            ],
            [
              for (final hit in hits)
                ['${hit.start}', '${hit.end}', if (wildcards) hit.value],
            ],
          ),
        ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(IrrationalNumbersSearchTool());
