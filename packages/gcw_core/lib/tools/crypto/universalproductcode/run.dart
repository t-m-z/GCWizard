/// UPC-A: Ziffern als Balkenbreiten: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/navigation.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class UniversalProductCodeTool
    extends CodecTool<UniversalProductCodeModel> {
  const UniversalProductCodeTool();

  @override
  ToolDefinition get definition => universalProductCodeDefinition;

  @override
  UniversalProductCodeModel create(FieldValues values) =>
      (input: values.text('input'));

  @override
  Result<ToolOutput> encode(UniversalProductCodeModel model, RunContext ctx) =>
      _run(model, decrypt: false);

  @override
  Result<ToolOutput> decode(UniversalProductCodeModel model, RunContext ctx) =>
      _run(model, decrypt: true);

  static Result<ToolOutput> _run(
    UniversalProductCodeModel model, {
    required bool decrypt,
  }) {
    final digits = model.input.replaceAll(RegExp('[^0-9]'), '');
    if (digits.isEmpty) return const Ok(TextOutput(''));
    if (decrypt) {
      final text = _decode(digits);
      return text == null
          ? const Err(
              AppException('error_upc_invalid', fields: {'field': 'input'}),
            )
          : Ok(TextOutput(text));
    }
    String widths(String digits) =>
        [for (final d in digits.split('')) _widths[int.parse(d)]].join();
    if (digits.length != 12) {
      return Ok(
        SectionsOutput([
          (
            labelKey: 'universalproductcode.digits',
            output: TextOutput(widths(digits)),
          ),
        ]),
      );
    }
    final code =
        '9111${widths(digits.substring(0, 6))}11111'
        '${widths(digits.substring(6))}1119';
    return Ok(
      SectionsOutput([
        (
          labelKey: 'universalproductcode.digits',
          output: TextOutput(widths(digits)),
        ),
        (labelKey: 'universalproductcode.code', output: TextOutput(code)),
        (
          labelKey: 'universalproductcode.bars',
          output: TextOutput(
            [
              for (final (i, width) in code.split('').indexed)
                (i.isOdd ? '1' : '0') * int.parse(width),
            ].join(),
          ),
        ),
      ]),
    );
  }

  /// Breiten der vier Balken und Lücken je Ziffer.
  static const _widths = [
    '3211', '2221', '2122', '1411', '1132', //
    '1231', '1114', '1312', '1213', '3112',
  ];

  /// Liest Breiten, das ganze UPC-A mit Rand oder schwarze (1) und weiße (0)
  /// Streifen. `null`, wenn nichts davon passt.
  static String? _decode(String digits) {
    var widths = digits;
    final bars = RegExp(r'^0*(101[01]{89}101)0*$').firstMatch(digits);
    if (bars != null && !RegExp(r'^1+$').hasMatch(digits)) {
      widths =
          '9${RegExp('1+|0+').allMatches(bars[1]!).map((m) => m[0]!.length).join()}9';
    }
    if (widths.length == 61 &&
        widths.startsWith('9111') &&
        widths.endsWith('1119') &&
        widths.startsWith('11111', 28)) {
      widths = widths.substring(4, 28) + widths.substring(33, 57);
    }
    final text = StringBuffer();
    for (var i = 0; i + 4 <= widths.length; i += 4) {
      final digit = _widths.indexOf(widths.substring(i, i + 4));
      if (digit < 0) return null;
      text.write(digit);
    }
    return '$text';
  }

  /// Die Balken als Bild.
  @override
  List<OpenToolAction> openActions(
    UniversalProductCodeModel model,
    ToolOutput output,
  ) => [
    if (output.section('universalproductcode.bars') case final bars?)
      OpenToolAction('binary2image', {'input': bars}),
  ];
}

ToolEntry createEntry() => const ToolEntry(UniversalProductCodeTool());
