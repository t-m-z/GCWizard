// Exif und Waveform reichen die gewählte Datei weiter.
import 'dart:typed_data';

import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

void main() {
  for (final (from, name, to, values) in [
    ('exif', 'a.png', 'hiddendata', {'mode': 'decode'}),
    ('waveform', 'a.wav', 'hex_dump', <String, Object?>{}),
  ]) {
    test(from, () async {
      final file = FileValue(name, Uint8List(4));
      final [action] = (await loadTool(from))
          .openActionsFor({'file': file}, const TextOutput(''));
      expect(action.toolId, to);
      expect(action.values, {...values, 'file': file});
    });
  }
}
