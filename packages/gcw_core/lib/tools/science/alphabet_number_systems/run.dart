/// Hebräische und milesische Zahlen: das Tool, ein Lauf für alle Mitglieder.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'letters.dart';
import 'model.dart';

final class AlphabetNumberSystemsTool
    extends CodecTool<AlphabetNumberSystemsModel> {
  const AlphabetNumberSystemsTool();

  @override
  ToolDefinition get definition => alphabetNumberSystemsDefinition;

  @override
  AlphabetNumberSystemsModel create(FieldValues values) {
    final encode = values.mode == 'encode';
    return (
      member: values.member,
      number: encode ? values.integer('number') : null,
      letters: encode ? null : values.text('letters'),
    );
  }

  @override
  Result<ToolOutput> encode(AlphabetNumberSystemsModel model, RunContext ctx) =>
      Ok(TextOutput(letterNumbers[model.member]!.encode(model.number!)));

  @override
  Result<ToolOutput> decode(AlphabetNumberSystemsModel model, RunContext ctx) =>
      switch (letterNumbers[model.member]!.decode(model.letters!)) {
        Ok(:final value) => Ok(TextOutput('$value')),
        Err(:final error) => Err(error),
      };
}

ToolEntry createEntry() => const ToolEntry(AlphabetNumberSystemsTool());
