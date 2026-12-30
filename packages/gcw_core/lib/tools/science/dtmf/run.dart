/// Mehrfrequenzwahl: Tasten und ihre zwei Töne: das Tool.
library;

import '../../../domain/sounds/tones.dart';
import '../../../src/fields.dart';
import '../../../src/key_pad.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'model.dart';

const _low = [697, 770, 852, 941];
const _high = [1209, 1336, 1477, 1633];
const _keys = '123A456B789C*0#D';

final class DtmfTool extends CodecTool<DtmfModel> implements HasKeyPad {
  const DtmfTool();

  @override
  KeyPad? keyPad(String field, Map<String, Object?> values) =>
      field == 'input' && values['mode'] == 'decode'
      ? KeyPad([
          for (final tones in [_low, _high])
            [for (final tone in tones) PadKey('$tone ', label: '$tone')],
        ])
      : null;

  /// Mehr Tasten bekommen keinen Ton; er dauerte länger als 48 Sekunden.
  static const maxPlayed = 200;

  @override
  ToolDefinition get definition => dtmfDefinition;

  @override
  DtmfModel create(FieldValues values) => (input: values.text('input'));

  @override
  Result<ToolOutput> encode(DtmfModel model, RunContext ctx) {
    final keys = [
      for (final key in model.input.toUpperCase().split(''))
        if (_keys.contains(key)) _keys.indexOf(key),
    ];
    return Ok(
      _output(
        keys,
        [for (final key in keys) '[${_low[key ~/ 4]}, ${_high[key % 4]}]']
            .join('\u2003'),
      ),
    );
  }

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
    final keys = <int>[];
    for (var i = 0; i + 1 < tones.length; i += 2) {
      final pair = [tones[i], tones[i + 1]]..sort();
      final row = _low.indexOf(pair[0]);
      final column = _high.indexOf(pair[1]);
      if (row >= 0 && column >= 0) keys.add(row * 4 + column);
    }
    return Ok(_output(keys, keys.map((key) => _keys[key]).join()));
  }

  /// Das Ergebnis und die Töne der [keys], wie ein Telefon sie wählt.
  ToolOutput _output(List<int> keys, String text) =>
      keys.isEmpty || keys.length > maxPlayed
      ? TextOutput(text)
      : SectionsOutput([
          (labelKey: 'dtmf.result', output: TextOutput(text)),
          (
            labelKey: 'dtmf.sound',
            output: BinaryOutput(
              tonesWav([
                for (final key in keys) ...[
                  (
                    frequencies: [
                      _low[key ~/ 4].toDouble(),
                      _high[key % 4].toDouble(),
                    ],
                    milliseconds: 160,
                  ),
                  (frequencies: const [], milliseconds: 80),
                ],
              ], rate: 8000),
              mime: 'audio/wav',
              name: 'dtmf.wav',
            ),
          ),
        ]);
}

ToolEntry createEntry() => const ToolEntry(DtmfTool());
