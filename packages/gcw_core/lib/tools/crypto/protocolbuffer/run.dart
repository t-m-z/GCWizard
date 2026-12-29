/// Protocol Buffers lesen und schreiben: das Tool.
library;

import 'dart:convert';

import 'logic/wire_format.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class ProtocolbufferTool extends CodecTool<ProtocolbufferModel> {
  const ProtocolbufferTool();

  @override
  ToolDefinition get definition => protocolbufferDefinition;

  @override
  ProtocolbufferModel create(FieldValues values) => (
    texts: values.mode == 'encode' ? values.text('texts') : '',
    input: values.mode == 'decode' ? values.text('input') : '',
  );

  @override
  Result<ToolOutput> encode(ProtocolbufferModel model, RunContext ctx) {
    final bytes = encodeTexts(const LineSplitter().convert(model.texts));
    return Ok(
      SectionsOutput([
        (labelKey: 'protocolbuffer.hex', output: TextOutput(toHex(bytes))),
        (
          labelKey: 'protocolbuffer.base64',
          output: TextOutput(base64.encode(bytes)),
        ),
      ]),
    );
  }

  @override
  Result<ToolOutput> decode(ProtocolbufferModel model, RunContext ctx) {
    final bytes = readProtoInput(model.input);
    if (bytes == null) {
      return const Err(
        AppException('error_protocolbuffer_input', fields: {'field': 'input'}),
      );
    }
    final fields = decodeMessage(bytes);
    if (fields == null) {
      return const Err(
        AppException(
          'error_protocolbuffer_message',
          fields: {'field': 'input'},
        ),
      );
    }
    return Ok(
      SectionsOutput([
        (
          labelKey: 'protocolbuffer.content',
          output: TextOutput(describeMessage(fields)),
        ),
        (
          labelKey: 'protocolbuffer.details',
          output: TableOutput(
            const [
              'protocolbuffer.field',
              'protocolbuffer.type',
              'protocolbuffer.value',
            ],
            _rows(fields, '').toList(),
            translatedColumns: const {1},
            sortTranslated: false,
          ),
        ),
      ]),
    );
  }

  /// Je Deutung eine Zeile; `1.2` ist Feld 2 in der Nachricht aus Feld 1.
  static Iterable<List<String>> _rows(
    List<ProtoField> fields,
    String path,
  ) sync* {
    for (final field in fields) {
      final name = '$path${field.number}';
      if (field.value case final value?) {
        yield [name, 'protocolbuffer.type_${field.type.name}', '$value'];
        if (floatValue(field) case final float?) {
          yield [name, 'protocolbuffer.type_float', '$float'];
        }
        continue;
      }
      if (field.bytes case final bytes?) {
        yield [name, 'protocolbuffer.type_bytes', toHex(bytes)];
        if (field.text case final text?) {
          yield [name, 'protocolbuffer.type_text', text];
        }
      }
      if (field.message case final message?) {
        yield [
          name,
          field.type == FieldType.group
              ? 'protocolbuffer.type_group'
              : 'protocolbuffer.type_message',
          '',
        ];
        yield* _rows(message, '$name.');
      }
    }
  }
}

ToolEntry createEntry() => const ToolEntry(ProtocolbufferTool());
