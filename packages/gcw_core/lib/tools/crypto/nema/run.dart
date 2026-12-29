/// NEMA: Schweizer Verschlüsselungsmaschine: das Tool.
library;

import '../../../domain/text/text.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'machine.dart';
import 'model.dart';

final class NemaTool extends CalcTool<NemaInput> {
  const NemaTool();

  @override
  ToolDefinition get definition => nemaDefinition;

  @override
  NemaInput create(FieldValues values) => (
    input: values.text('input'),
    model: values.choice('model'),
    wheels: values.text('wheels'),
    start: values.text('start').trim().toUpperCase(),
    toDigits: values.text('to_digits').toUpperCase(),
    toLetters: values.text('to_letters').toUpperCase(),
    space: values.text('space').toUpperCase(),
  );

  @override
  Result<ToolOutput> run(NemaInput model, RunContext ctx) {
    final machine = nemaModels[model.model]!;
    final wheels = parseNemaWheels(model.wheels, machine);
    if (wheels == null) {
      return Err(
        AppException(
          'error_nema_wheels',
          fields: {
            'field': 'wheels',
            'drives': machine.drives.keys.join(', '),
            'contacts': machine.contacts.keys.join(', '),
          },
        ),
      );
    }
    if (!RegExp(r'^[A-Z]{10}$').hasMatch(model.start)) {
      return const Err(
        AppException('error_nema_start', fields: {'field': 'start'}),
      );
    }
    final letters = removeAccents(model.input)
        .toUpperCase()
        .replaceAllMapped(
          RegExp('[0-9]'),
          (match) => _digitKeys[int.parse(match[0]!)],
        )
        .replaceAll(RegExp('[^A-Z]'), '');
    final result = runNema(letters, machine, wheels, model.start);
    return Ok(
      SectionsOutput([
        (
          labelKey: 'nema.result',
          output: TextOutput(insertEveryNthCharacter(result.text, 5, ' ')),
        ),
        (labelKey: 'nema.after', output: TextOutput(result.positions)),
        (labelKey: 'nema.read', output: TextOutput(_read(result.text, model))),
      ]),
    );
  }

  /// Taste jeder Ziffer, 0 bis 9.
  static const _digitKeys = 'PQWERTZUIO';

  /// Setzt Leerzeichen und Ziffern nach den vereinbarten Zeichen ein.
  static String _read(String text, NemaInput model) {
    if (model.space.isNotEmpty) text = text.replaceAll(model.space, ' ');
    final out = StringBuffer();
    var digits = false;
    for (final char in text.split('')) {
      final digit = _digitKeys.indexOf(char);
      if (char == (digits ? model.toLetters : model.toDigits)) {
        digits = !digits;
      } else {
        out.write(digits && char.isNotEmpty && digit >= 0 ? '$digit' : char);
      }
    }
    return '$out';
  }
}

ToolEntry createEntry() => const ToolEntry(NemaTool());
