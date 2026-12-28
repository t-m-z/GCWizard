/// Burrows-Wheeler-Transformation: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'codec.dart';
import 'definition.dart';
import 'model.dart';

final class BurrowsWheelerTool extends CodecTool<BurrowsWheelerModel> {
  const BurrowsWheelerTool();

  @override
  ToolDefinition get definition => burrowsWheelerDefinition;

  @override
  BurrowsWheelerModel create(FieldValues values) => BurrowsWheelerModel(
    values.text('input'),
    symbol: values.choice('index_type') == burrowsWheelerSymbol
        ? values.text('symbol')
        : null,
    index: values.integer('index'),
  );

  @override
  Result<ToolOutput> encode(BurrowsWheelerModel model, RunContext ctx) {
    final symbol = model.symbol;
    if (symbol != null && symbol.length != 1) return _symbolLength;
    if (model.input.isEmpty) return const Ok(TextOutput(''));
    if (symbol != null && model.input.contains(symbol)) {
      return _error('error_burrowswheeler_symbol_in_text', 'symbol');
    }
    final (:text, :index) = burrowsWheelerTransform(model.input);
    if (symbol != null) {
      final at = index - 1;
      return Ok(
        TextOutput(text.substring(0, at) + symbol + text.substring(at)),
      );
    }
    return Ok(
      SectionsOutput([
        (labelKey: 'result', output: TextOutput(text)),
        (labelKey: 'burrowswheeler.index_result', output: NumberOutput(index)),
      ]),
    );
  }

  @override
  Result<ToolOutput> decode(BurrowsWheelerModel model, RunContext ctx) {
    final symbol = model.symbol;
    if (symbol != null && symbol.length != 1) return _symbolLength;
    if (model.input.isEmpty) return const Ok(TextOutput(''));
    if (symbol == null) {
      if (model.index > model.input.length) {
        return _error('error_burrowswheeler_index', 'index');
      }
      return Ok(TextOutput(burrowsWheelerInverse(model.input, model.index)));
    }
    final parts = model.input.split(symbol);
    // Ohne Text vor und nach dem Zeichen bleibt nichts zu dekodieren.
    if (parts.length != 2) {
      return _error('error_burrowswheeler_symbol_count', 'symbol');
    }
    final text = parts.join();
    if (text.isEmpty) return const Ok(TextOutput(''));
    if (parts.first.length >= text.length) {
      return _error('error_burrowswheeler_symbol_last', 'input');
    }
    return Ok(TextOutput(burrowsWheelerInverse(text, parts.first.length + 1)));
  }

  static final _symbolLength = _error(
    'error_burrowswheeler_symbol_length',
    'symbol',
  );

  static Err<ToolOutput> _error(String code, String field) =>
      Err(AppException(code, fields: {'field': field}));
}

ToolEntry createEntry() => const ToolEntry(BurrowsWheelerTool());
