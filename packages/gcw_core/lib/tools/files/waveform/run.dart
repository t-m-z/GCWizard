/// Wellenform einer Tondatei: das Tool.
library;

import '../../../domain/measures/measures.dart';
import '../../../domain/morse/morse.dart';
import '../../../src/fields.dart';
import '../../../src/navigation.dart';
import '../../../src/output.dart';
import '../../../src/result.dart';
import '../../../src/run_contract.dart';
import '../../../src/tool.dart';
import 'definition.dart';
import 'logic/drawing.dart';
import 'logic/morse_sound.dart';
import 'logic/wav.dart';
import 'model.dart';

final class WaveformTool extends CalcTool<WaveformModel> {
  const WaveformTool();

  @override
  ToolDefinition get definition => waveformDefinition;

  @override
  WaveformModel create(FieldValues values) => (
    file: values.file('file'),
    threshold: values.integer('threshold'),
    dot: values.integer('dot'),
  );

  @override
  Future<Result<ToolOutput>> run(WaveformModel model, RunContext ctx) async {
    final Wav wav;
    switch (readWav(model.file.wav ?? model.file.bytes)) {
      case Ok(:final value):
        wav = value;
      case Err(:final error):
        return Err(error);
    }
    // Entpackter Ton: Rate und Kodierung sind die des Geräts, nicht der Datei.
    final decoded = model.file.wav != null;
    final morse = findMorse(
      await loudness(wav, ctx),
      threshold: model.threshold,
      dot: model.dot,
    );
    return Ok(
      SectionsOutput([
        (
          labelKey: 'waveform.drawing',
          output: SceneOutput(
            await drawWaveform(wav, ctx),
            name: definition.id,
            display: '',
            large: true,
          ),
        ),
        if (morse != null) ...[
          (
            labelKey: 'waveform.text',
            output: TextOutput(decodeMorse(morse.code, MorseCode.itu).text),
          ),
          (labelKey: 'waveform.morse', output: TextOutput(morse.code)),
        ],
        (
          labelKey: 'waveform.details',
          output: TableOutput(
            const ['waveform.property', 'waveform.value'],
            [
              ['waveform.duration', '${decimalText(wav.seconds, 3)} s'],
              if (morse != null) ['waveform.found_dot', '${morse.dot} ms'],
              ['waveform.channels', '${wav.channels}'],
              if (!decoded) ...[
                ['waveform.sample_rate', '${wav.sampleRate} Hz'],
                ['waveform.bits', '${wav.bits}'],
                ['waveform.coding', wav.float ? 'IEEE 754' : 'PCM'],
                [
                  'waveform.bit_rate',
                  '${decimalText(wav.sampleRate * wav.channels * wav.bits / 1000, 3)} kbit/s',
                ],
              ],
            ],
            translatedColumns: const {0},
            sortTranslated: false,
          ),
        ),
      ]),
    );
  }

  /// Die gewählte Datei anders ansehen, wie in der bisherigen App.
  @override
  List<OpenToolAction> openActions(WaveformModel model, ToolOutput output) => [
    OpenToolAction('hex_dump', {'file': model.file}),
  ];
}

ToolEntry createEntry() => const ToolEntry(WaveformTool());
