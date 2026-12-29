/// Elementsymbole und Ordnungszahlen: das Tool.
library;

import '../../../domain/periodic_table/elements_of_geocaching.dart';
import '../../../domain/periodic_table/periodic_table.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class AtomicnumberstotextTool
    extends CodecTool<AtomicnumberstotextModel> {
  const AtomicnumberstotextTool();

  @override
  ToolDefinition get definition => atomicnumberstotextDefinition;

  @override
  AtomicnumberstotextModel create(FieldValues values) => (
    symbols: values.choice('table') == 'geocaching'
        ? [for (final element in geocachingElements) element.symbol]
        : [for (final element in periodicElements) element.symbol],
    input: values.text(values.mode == 'encode' ? 'text' : 'numbers'),
  );

  @override
  Result<ToolOutput> encode(AtomicnumberstotextModel model, RunContext ctx) =>
      Ok(TextOutput(numbersOfSymbols(model.input, model.symbols)));

  @override
  Result<ToolOutput> decode(AtomicnumberstotextModel model, RunContext ctx) =>
      Ok(TextOutput(symbolsOfNumbers(model.input, model.symbols)));
}

ToolEntry createEntry() => const ToolEntry(AtomicnumberstotextTool());
