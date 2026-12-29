/// Zielcode auf Briefen lesen und schreiben: das Tool.
library;

import 'logic/linear_code.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class PostcodeTool extends CodecTool<PostcodeModel> {
  const PostcodeTool();

  @override
  ToolDefinition get definition => postcodeDefinition;

  @override
  PostcodeModel create(FieldValues values) => (
    code: values.mode == 'decode' ? values.text('code') : '',
    length: values.mode == 'encode'
        ? int.parse(values.choice('length').substring(1))
        : 0,
    postal: values.mode == 'encode' ? values.text('postal').trim() : '',
    street: values.mode == 'encode' ? values.integer('street') : 0,
    house: values.mode == 'encode' ? values.integer('house') : 0,
    fee: values.mode == 'encode' ? values.integer('fee') : 0,
  );

  @override
  Result<ToolOutput> encode(PostcodeModel model, RunContext ctx) {
    final digits = postcodeFormats[model.length]![PostcodePart.postal]!;
    if (!RegExp('^[0-9]{$digits}\$').hasMatch(model.postal)) {
      return Err(
        AppException(
          'error_postcode_postal',
          fields: {'field': 'postal', 'count': digits},
        ),
      );
    }
    return Ok(
      TextOutput(
        encodePostcode(model.length, {
          PostcodePart.postal: model.postal,
          PostcodePart.check: '${postalCheckDigit(model.postal)}',
          PostcodePart.street: '${model.street}'.padLeft(3, '0'),
          PostcodePart.house: '${model.house}'.padLeft(3, '0'),
          PostcodePart.fee: '${model.fee}'.padLeft(2, '0'),
        }),
      ),
    );
  }

  @override
  Result<ToolOutput> decode(PostcodeModel model, RunContext ctx) {
    final (code, error) = decodePostcode(model.code);
    if (code == null) {
      return Err(
        AppException(
          'error_postcode_${error!.name}',
          fields: const {'field': 'code'},
        ),
      );
    }
    final postal = postcodeValue(code.digits, PostcodePart.postal)!;
    final check = postcodeValue(code.digits, PostcodePart.check)!;
    return Ok(
      SectionsOutput([
        (
          labelKey: 'postcode.values',
          output: TableOutput(
            const ['postcode.part', 'postcode.value'],
            [
              for (final part in _shown)
                if (postcodeValue(code.digits, part) case final value?)
                  ['postcode.${part.name}', value],
              [
                'postcode.check_result',
                postal.contains('?') || check == '?'
                    ? 'postcode.check_unknown'
                    : check == '${postalCheckDigit(postal)}'
                    ? 'postcode.check_ok'
                    : 'postcode.check_wrong',
              ],
              ['postcode.length', 'postcode.length_l${code.format}'],
            ],
            translatedColumns: const {0, 1},
            sortTranslated: false,
          ),
        ),
        (
          labelKey: 'postcode.digits',
          output: TableOutput(
            const ['postcode.part', 'postcode.bars', 'postcode.digit'],
            [
              for (final digit in code.digits)
                ['postcode.${digit.part.name}', digit.bars, digit.digit],
            ],
            translatedColumns: const {0},
            sortTranslated: false,
          ),
        ),
      ]),
    );
  }

  static const _shown = [
    PostcodePart.postal,
    PostcodePart.check,
    PostcodePart.street,
    PostcodePart.house,
    PostcodePart.fee,
  ];
}

ToolEntry createEntry() => const ToolEntry(PostcodeTool());
