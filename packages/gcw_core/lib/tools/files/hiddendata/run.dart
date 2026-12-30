/// Versteckte Daten: das Tool.
library;

import 'dart:convert';
import 'dart:typed_data';

import '../../../domain/files/file_type.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'logic/find_files.dart';
import 'model.dart';

/// Längere Texte stehen nur in der Datei.
const _maxText = 5000;

final class HiddenDataTool extends CodecTool<HiddenDataModel> {
  const HiddenDataTool();

  @override
  ToolDefinition get definition => hiddendataDefinition;

  @override
  HiddenDataModel create(FieldValues values) {
    final encode = values.mode == 'encode';
    return (
      file: values.file('file'),
      secret: encode ? values.optionalFile('secret') : null,
      text: encode ? values.text('text') : '',
    );
  }

  @override
  Result<ToolOutput> encode(HiddenDataModel model, RunContext ctx) {
    final secret = model.secret;
    if (secret == null && model.text.isEmpty) {
      return const Err(
        AppException(
          'error_hiddendata_nothing_to_hide',
          fields: {'field': 'text'},
        ),
      );
    }
    final bytes = BytesBuilder()..add(model.file.bytes);
    if (secret != null) bytes.add(secret.bytes);
    bytes.add(utf8.encode(model.text));
    return Ok(
      SectionsOutput([
        (
          labelKey: 'hiddendata.result',
          output: BinaryOutput(
            bytes.takeBytes(),
            mime: fileTypeOf(model.file.bytes).mime,
            name: model.file.name,
          ),
        ),
      ]),
    );
  }

  @override
  Future<Result<ToolOutput>> decode(
    HiddenDataModel model,
    RunContext ctx,
  ) async {
    ctx.progressIndeterminate();
    final found = await findFiles(model.file, ctx);
    if (found.isEmpty) return const Err(AppException('error_hiddendata_none'));
    return Ok(
      SectionsOutput([
        (
          labelKey: 'hiddendata.found',
          output: TableOutput(
            const ['hiddendata.name', 'hiddendata.type', 'hiddendata.size'],
            [
              for (final file in found)
                [
                  file.path,
                  if (file.bytes == null)
                    file.type.extension
                  else
                    file.type.extension.toUpperCase(),
                  '${file.size}',
                ],
            ],
            // Übersetzt wird nur „nicht lesbar“, alles andere bleibt stehen.
            translatedColumns: {if (found.any((file) => file.bytes == null)) 1},
            sortTranslated: false,
          ),
        ),
        for (final file in found)
          if (file.bytes case final bytes?) ...[
            (
              labelKey: 'hiddendata.found_file',
              output: BinaryOutput(
                bytes,
                mime: file.type.mime,
                name: file.path.split(RegExp(r'[/\\]')).last,
              ),
            ),
            if (bytes.isNotEmpty && bytes.length <= _maxText)
              if (textIn(bytes) case final text?)
                (labelKey: 'hiddendata.found_text', output: TextOutput(text)),
          ],
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(HiddenDataTool());
