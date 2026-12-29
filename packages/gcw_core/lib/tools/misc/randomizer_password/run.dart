/// Passwörter erzeugen: das Tool.
library;

import '../../../domain/measures/measures.dart';
import '../../../domain/randomizer/password.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class RandomizerPasswordTool extends CalcTool<RandomizerPasswordModel> {
  const RandomizerPasswordTool();

  @override
  ToolDefinition get definition => randomizerPasswordDefinition;

  @override
  RandomizerPasswordModel create(FieldValues values) => (
    count: values.integer('count'),
    length: values.integer('length'),
    capitals: values.flag('capitals'),
    small: values.flag('small'),
    digits: values.flag('digits'),
    space: values.flag('space'),
    special: values.flag('special') ? values.text('special_characters') : '',
    seed: values.text('seed'),
  );

  @override
  Result<ToolOutput> run(RandomizerPasswordModel model, RunContext ctx) {
    // Jedes Zeichen einmal, auch wenn es doppelt eingegeben ist.
    final characters = {
      for (final rune in [
        if (model.capitals) 'ABCDEFGHIJKLMNOPQRSTUVWXYZ',
        if (model.small) 'abcdefghijklmnopqrstuvwxyz',
        if (model.digits) '0123456789',
        if (model.space) ' ',
        model.special,
      ].join().runes)
        String.fromCharCode(rune),
    }.toList();
    if (characters.isEmpty)
      return const Err(AppException('error_password_characters'));
    final passwords = randomPasswords(
      model.seed,
      characters,
      count: model.count,
      length: model.length,
    );
    return Ok(
      SectionsOutput([
        (
          labelKey: 'randomizer.result',
          output: TextOutput(passwords.join('\n')),
        ),
        (
          labelKey: 'randomizer_password.entropy',
          output: TextOutput(
            passwords
                .map((password) => decimalText(passwordEntropy(password), 1))
                .join('\n'),
          ),
        ),
      ]),
    );
  }
}

ToolEntry createEntry() => const ToolEntry(RandomizerPasswordTool());
