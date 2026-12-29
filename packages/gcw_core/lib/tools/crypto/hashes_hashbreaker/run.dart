/// Den Text zu einem Hash suchen: das Tool.
library;

import '../../../domain/hashes/hashes.dart';
import '../../../domain/variables/variable_text.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

/// Auf einem PC dauert das eine halbe Minute (MD5) bis vier Minuten
/// (SHA-512), im Browser und auf dem Handy länger.
const _maxCombinations = 10000000;

final class HashesHashbreakerTool extends CalcTool<HashesHashbreakerModel> {
  const HashesHashbreakerTool();

  @override
  ToolDefinition get definition => hashesHashbreakerDefinition;

  @override
  HashesHashbreakerModel create(FieldValues values) => (
    hash: values.text('hash').replaceAll(RegExp(r'\s'), '').toLowerCase(),
    algorithm: values.choice('algorithm'),
    mask: values.text('mask'),
    variables: values.text('variables'),
  );

  @override
  Future<Result<ToolOutput>> run(
    HashesHashbreakerModel model,
    RunContext ctx,
  ) async {
    final length = hashText(model.algorithm, '').length;
    if (!RegExp('^[0-9a-f]{$length}\$').hasMatch(model.hash)) {
      return Err(
        AppException(
          'error_hashes_hashbreaker_hash',
          fields: {'field': 'hash', 'count': length},
        ),
      );
    }
    final Variables variables;
    switch (parseVariables(model.variables, 'variables')) {
      case Err(:final error):
        return Err(error);
      case Ok(:final value):
        variables = value;
    }
    if (countCombinations(variables) > BigInt.from(_maxCombinations)) {
      return const Err(
        AppException(
          'error_hashes_hashbreaker_many',
          fields: {'field': 'variables', 'max': _maxCombinations},
        ),
      );
    }
    var tried = 0;
    for (final text in expandVariables(model.mask, variables)) {
      if (tried++ % 500 == 0) await ctx.checkpoint();
      if (hashText(model.algorithm, text) == model.hash)
        return Ok(TextOutput(text));
    }
    return Err(
      AppException(
        'error_hashes_hashbreaker_nothing',
        fields: {'field': 'mask', 'count': tried},
      ),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(HashesHashbreakerTool());
