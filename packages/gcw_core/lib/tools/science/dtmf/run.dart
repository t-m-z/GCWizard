/// Mehrfrequenzwahl: Tasten und ihre zwei Töne: das Tool.
library;

import '../../../src/fields.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

const _low = [697, 770, 852, 941];
const _high = [1209, 1336, 1477, 1633];
const _keys = '123A456B789C*0#D';

final class DtmfTool extends CodecTool<DtmfModel> {
  const DtmfTool();

  @override
  ToolDefinition get definition => dtmfDefinition;

  @override
  DtmfModel create(FieldValues values) => (input: values.text('input'));

  @override
  Result<ToolOutput> encode(DtmfModel model, RunContext ctx) => Ok(
    TextOutput(
      [
        for (final key in model.input.toUpperCase().split(''))
          if (_keys.indexOf(key) case final index when index >= 0)
            '[${_low[index ~/ 4]}, ${_high[index % 4]}]',
      ].join('\u2003'),
    ),
  );

  /// Andere Zahlen als die acht Frequenzen fallen weg, die übrigen gehören
  /// paarweise zusammen, in beliebiger Reihenfolge.
  @override
  Result<ToolOutput> decode(DtmfModel model, RunContext ctx) {
    final tones = [
      for (final match in RegExp(r'\d+').allMatches(model.input))
        if (int.tryParse(match[0]!) case final tone?
            when _low.contains(tone) || _high.contains(tone))
          tone,
    ];
    final keys = StringBuffer();
    for (var i = 0; i + 1 < tones.length; i += 2) {
      final pair = [tones[i], tones[i + 1]]..sort();
      final row = _low.indexOf(pair[0]);
      final column = _high.indexOf(pair[1]);
      if (row >= 0 && column >= 0) keys.write(_keys[row * 4 + column]);
    }
    return Ok(TextOutput('$keys'));
  }
}

ToolEntry createEntry() => const ToolEntry(DtmfTool());
