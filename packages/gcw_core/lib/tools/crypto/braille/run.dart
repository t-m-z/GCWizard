/// Braille und Fakoo: das Tool.
library;

import '../../../domain/braille/braille_language.dart';
import '../../../domain/braille/euro_braille.dart';
import '../../../domain/braille/fakoo.dart';
import '../../../domain/braille/six_dots.dart';
import '../../../domain/optical_telegraphs/display_code.dart';
import '../../../domain/segment_display/display_output.dart';
import '../../../src/display_input.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'logic/braille_dots.dart';
import 'model.dart';

const _languages = {
  'german': germanBraille,
  'english': englishBraille,
  'french': frenchBraille,
};

final class BrailleTool extends CodecTool<BrailleModel>
    implements HasDisplayInput {
  const BrailleTool();

  @override
  ToolDefinition get definition => brailleDefinition;

  @override
  BrailleModel create(FieldValues values) => (
    language: values.choice('language'),
    input: values.text(values.mode == 'encode' ? 'input' : 'segments'),
  );

  @override
  DisplayInput displayInput(Map<String, Object?> values) =>
      brailleInput(values['language']);

  @override
  Result<ToolOutput> encode(BrailleModel model, RunContext ctx) {
    final dots = brailleInput(model.language);
    final displays = switch (model.language) {
      'euro' => _encodeSigns(euroBraille, model.input),
      'fakoo' => _encodeSigns(fakoo, model.input),
      _ => [
        for (final cell in switch (_languages[model.language]) {
          final language? => encodeBraille(model.input, language),
          null => encodeSimpleBraille(model.input),
        })
          cell.split(''),
      ],
    };
    return Ok(
      displayOutput(
        displays,
        scene: brailleScene(model.language),
        name: definition.id,
        codes: dots.write(displays),
        codesKey: 'braille.dots',
      ),
    );
  }

  @override
  Result<ToolOutput> decode(BrailleModel model, RunContext ctx) {
    final dots = brailleInput(model.language);
    return readDisplays(dots, model.input).map((displays) {
      final cells = [
        for (final display in displays) (display.toList()..sort()).join(),
      ];
      final also = <String, String>{};
      var readings = const <(String, String)>[];
      final String text;
      switch (model.language) {
        case 'euro' || 'fakoo':
          final code = model.language == 'euro' ? euroBraille : fakoo;
          text = _decodeSigns(code, displays, dots, also);
        case 'simple':
          text = decodeMixedBraille(cells).toUpperCase();
          readings = [
            (
              'braille.only_letters',
              decodeSimpleBraille(cells, digits: false).toUpperCase(),
            ),
            ('braille.only_digits', decodeSimpleBraille(cells, digits: true)),
          ];
        default:
          text = decodeBraille(cells, _languages[model.language]!);
      }
      return displayOutput(
        displays,
        scene: brailleScene(model.language),
        name: definition.id,
        text: text,
        readings: [
          for (final reading in readings)
            if (reading.$2 != text) reading,
        ],
        also: [for (final MapEntry(:key, :value) in also.entries) (key, value)],
      );
    });
  }

  static List<List<String>> _encodeSigns(DisplayCode code, String text) => [
    for (final rune in text.replaceAll(RegExp(r'\s'), ' ').runes)
      ?code.segmentsOf(String.fromCharCode(rune)),
  ];

  static String _decodeSigns(
    DisplayCode code,
    List<Set<String>> displays,
    DisplayInput dots,
    Map<String, String> also,
  ) => [
    for (final display in displays)
      switch (code.textsOf(display)) {
        [] => unknownDisplay,
        [final char] => char,
        final chars => () {
          also[dots.writeDisplay(display)] = chars.reversed.join(', ');
          return chars.last;
        }(),
      },
  ].join();
}

ToolEntry createEntry() => const ToolEntry(BrailleTool());
