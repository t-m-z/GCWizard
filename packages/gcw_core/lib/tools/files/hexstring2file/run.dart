/// Hexadezimal- oder Binärzahlen in eine Datei: das Tool.
library;

import '../../../domain/files/file_type.dart';
import '../../../src/fields.dart';
import '../../../src/navigation.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'logic/parse_bytes.dart';
import 'model.dart';

/// So viel Text steht höchstens im Ergebnis; die Datei enthält alles.
const _maxText = 20000;

final class HexToFileTool extends CalcTool<HexToFileModel> {
  const HexToFileTool();

  @override
  ToolDefinition get definition => hexstring2fileDefinition;

  @override
  HexToFileModel create(FieldValues values) =>
      (input: values.text('input'), digits: values.choice('digits'));

  @override
  Result<ToolOutput> run(HexToFileModel model, RunContext ctx) =>
      parseBytes(model.input, model.digits).flatMap((bytes) {
        if (bytes.isEmpty) {
          return const Err(
            AppException(
              'error_hexstring2file_empty',
              fields: {'field': 'input'},
            ),
          );
        }
        final type = fileTypeOf(bytes);
        final text = type.extension == 'txt' ? readableText(bytes) : null;
        final content = archiveContent(bytes, type);
        return Ok(
          SectionsOutput([
            (
              labelKey: 'hexstring2file.file',
              output: BinaryOutput(
                bytes,
                mime: type.mime,
                name: 'hex.${type.extension}',
              ),
            ),
            if (text != null && text.length <= _maxText)
              (labelKey: 'hexstring2file.text', output: TextOutput(text)),
            if (content != null)
              (
                labelKey: 'hexstring2file.content',
                output: TableOutput(
                  const ['hexstring2file.name', 'hexstring2file.size'],
                  [
                    for (final file in content) [file.name, '${file.size}'],
                  ],
                ),
              ),
          ]),
        );
      });

  @override
  List<OpenToolAction> openActions(HexToFileModel model, ToolOutput output) => [
    if (output case SectionsOutput(:final sections))
      if (sections.first.output case final BinaryOutput file)
        OpenToolAction('hex_dump', {'file': file.toFile()}),
  ];
}

ToolEntry createEntry() => const ToolEntry(HexToFileTool());
