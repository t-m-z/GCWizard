/// Zahlen und Zahlwörter umrechnen: das Tool.
library;

import '../../../domain/numeral_words/compound_words.dart';
import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

final class NumeralWordsConverterTool
    extends CodecTool<NumeralWordsConverterModel> {
  const NumeralWordsConverterTool();

  @override
  ToolDefinition get definition => numeralWordsConverterDefinition;

  @override
  NumeralWordsConverterModel create(FieldValues values) => (
    number: values.mode == 'encode' ? values.integer('number') : null,
    word: values.mode == 'encode' ? null : values.text('word'),
    language: values.choice('language'),
  );

  @override
  Result<ToolOutput> encode(NumeralWordsConverterModel model, RunContext ctx) {
    final number = model.number!;
    final (min, max) = numeralWordRanges[model.language]!;
    if (number < min || number > max) {
      return Err(
        AppException(
          'error_numeralwords_range',
          fields: {'field': 'number', 'min': min, 'max': max},
        ),
      );
    }
    return Ok(
      _output(
        TextOutput(writeNumeralWord(number, model.language)),
        BigInt.from(number),
        model.language,
      ),
    );
  }

  @override
  Result<ToolOutput> decode(NumeralWordsConverterModel model, RunContext ctx) {
    if (model.word!.trim().isEmpty) return const Ok(TextOutput(''));
    final number = readNumeralWord(model.word!, model.language);
    if (number == null) {
      return const Err(
        AppException('error_numeralwords_word', fields: {'field': 'word'}),
      );
    }
    return Ok(_output(TextOutput('$number'), number, model.language));
  }

  /// Na'vi zählt im Achter-, Shadok im Vierersystem.
  static ToolOutput _output(ToolOutput result, BigInt number, String language) {
    final base = switch (language) {
      'navi' => 8,
      'shadok' => 4,
      _ => null,
    };
    if (base == null) return result;
    return SectionsOutput([
      (labelKey: 'numeral_words.result', output: result),
      (
        labelKey: 'numeralwords_converter.base_$base',
        output: TextOutput(number.toRadixString(base)),
      ),
    ]);
  }
}

ToolEntry createEntry() => const ToolEntry(NumeralWordsConverterTool());
