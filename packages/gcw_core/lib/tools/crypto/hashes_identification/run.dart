/// Welche Verfahren zu einem Hash passen: das Tool.
library;

import '../../../domain/hashes/hashes.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class HashesIdentificationTool
    extends CalcTool<HashesIdentificationModel> {
  const HashesIdentificationTool();

  @override
  ToolDefinition get definition => hashesIdentificationDefinition;

  @override
  HashesIdentificationModel create(FieldValues values) =>
      (hash: values.text('hash').replaceAll(RegExp(r'\s'), ''));

  @override
  Result<ToolOutput> run(HashesIdentificationModel model, RunContext ctx) {
    if (!RegExp(r'^[0-9A-Fa-f]+$').hasMatch(model.hash)) {
      return const Err(
        AppException(
          'error_hashes_identification_hex',
          fields: {'field': 'hash'},
        ),
      );
    }
    final hashes = [
      for (final name in hashNames)
        if (hashText(name, '').length == model.hash.length) name,
    ];
    if (hashes.isEmpty) {
      return Err(
        AppException(
          'error_hashes_identification_length',
          fields: {'field': 'hash', 'count': model.hash.length},
        ),
      );
    }
    return Ok(
      SectionsOutput([
        (
          labelKey: 'hashes_identification.hashes',
          output: _table([for (final name in hashes) 'member.hashes_$name']),
        ),
        if (hashes.any(hmacNames.contains))
          (
            labelKey: 'hashes_identification.hmac',
            output: _table([
              for (final name in hashes)
                if (hmacNames.contains(name)) 'member.hashes_hmac_$name',
            ]),
          ),
      ]),
    );
  }

  static ToolOutput _table(List<String> names) => TableOutput(
    const ['hashes_identification.algorithm'],
    [
      for (final name in names) [name],
    ],
    translatedColumns: const {0},
    sortTranslated: false,
  );
}

ToolEntry createEntry() => const ToolEntry(HashesIdentificationTool());
