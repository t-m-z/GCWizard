/// Enigma: Verschlüsselungsmaschine mit Walzen: das Tool.
library;

import '../../../domain/enigma/enigma.dart';
import '../../../domain/enigma/wheels.dart';
import '../../../domain/text/text.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class EnigmaTool extends CalcTool<EnigmaModel> {
  const EnigmaTool();

  @override
  ToolDefinition get definition => enigmaDefinition;

  @override
  EnigmaModel create(FieldValues values) => (
    input: values.text('input'),
    rotors: [
      for (final id in ['rotor1', 'rotor2', 'rotor3', 'rotor4'])
        if (values.choice(id) != 'none') values.choice(id),
    ],
    rings: _letters(values.text('rings')),
    positions: _letters(values.text('positions')),
    reflector: values.choice('reflector'),
    reflectorPosition: _letters(values.text('reflector_position')),
    entry: values.choice('entry'),
    plugboard: _letters(values.text('plugboard')),
  );

  @override
  Result<ToolOutput> run(EnigmaModel model, RunContext ctx) {
    AppException? error;
    if (model.rotors.isEmpty) {
      error = const AppException(
        'error_enigma_no_rotor',
        fields: {'field': 'rotor4'},
      );
    }
    for (final (field, text) in [
      ('rings', model.rings),
      ('positions', model.positions),
    ]) {
      if (text.length != model.rotors.length) {
        error ??= AppException(
          'error_enigma_setting',
          fields: {'field': field, 'count': model.rotors.length},
        );
      }
    }
    if (model.reflectorPosition.length != 1) {
      error ??= const AppException(
        'error_enigma_setting',
        fields: {'field': 'reflector_position', 'count': 1},
      );
    }
    final plugs = model.plugboard;
    if (plugs.length.isOdd || plugs.split('').toSet().length != plugs.length) {
      error ??= const AppException(
        'error_enigma_plugboard',
        fields: {'field': 'plugboard'},
      );
    }
    if (error != null) return Err(error);

    EnigmaMachine machine(String positions) => EnigmaMachine(
      rotors: [for (final id in model.rotors) enigmaRotors[id]!],
      rings: model.rings,
      positions: positions,
      entryWheel: enigmaEntryWheels[model.entry],
      reflector: enigmaReflectors[model.reflector],
      reflectorPosition: model.reflectorPosition,
      plugboard: {
        for (var i = 0; i < plugs.length; i += 2) ...{
          plugs[i]: plugs[i + 1],
          plugs[i + 1]: plugs[i],
        },
      },
    );
    List<({String labelKey, ToolOutput output})> result(
      String label,
      String text,
      EnigmaMachine machine,
    ) => [
      (labelKey: label, output: TextOutput(text)),
      (labelKey: 'enigma.after', output: TextOutput(machine.positions)),
      if (machine.reflectorPosition != model.reflectorPosition &&
          model.reflector != 'none')
        (
          labelKey: 'enigma.reflector_after',
          output: TextOutput(machine.reflectorPosition),
        ),
    ];

    final input = _letters(model.input);
    final first = machine(model.positions);
    final text = first.run(input);
    final sections = result('enigma.result', text, first);

    // Früher stand der Spruchschlüssel doppelt am Anfang, zum Beispiel
    // ABCABC. Er ist die Walzenstellung für den Rest.
    final count = model.rotors.length;
    if (text.length > 2 * count &&
        text.substring(0, count) == text.substring(count, 2 * count)) {
      final key = text.substring(0, count);
      final second = machine(key);
      sections.addAll([
        (labelKey: 'enigma.message_key', output: TextOutput(key)),
        ...result(
          'enigma.message',
          second.run(input.substring(2 * count)),
          second,
        ),
      ]);
    }
    return Ok(
      SectionsOutput([
        ...sections,
        (
          labelKey: 'enigma.wheels',
          output: TextOutput(
            [
              for (final id in model.rotors)
                [
                  enigmaRotors[id]!.wiring,
                  if (enigmaRotors[id]!.turnovers.isNotEmpty)
                    '→ ${enigmaRotors[id]!.turnovers}',
                ].join('\n'),
            ].join('\n'),
          ),
        ),
      ]),
    );
  }

  static String _letters(String text) =>
      removeAccents(text).toUpperCase().replaceAll(RegExp('[^A-Z]'), '');
}

ToolEntry createEntry() => const ToolEntry(EnigmaTool());
