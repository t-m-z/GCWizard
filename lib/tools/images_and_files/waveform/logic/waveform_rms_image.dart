import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:gc_wizard/common_widgets/async_executer/gcw_async_executer_parameters.dart';
import 'dart:ui' as ui;
import 'dart:async';

import 'package:gc_wizard/tools/images_and_files/waveform/logic/waveform.dart';

enum PARSE_STATUS { OK, ERROR }

class WavedataAndMorseResult {
  final WavData wavData;

  final String bits;
  final String morse;
  final String text;

  final PARSE_STATUS status;
  final String error;

  WavedataAndMorseResult({
    required this.wavData,
    required this.bits,
    required this.morse,
    required this.text,
    required this.status,
    required this.error,
  });
}

class WavData {
  final int sampleRate;
  final int numChannels;
  final List<List<double>> channels; // channels[c][i] in [-1, 1]
  final PARSE_STATUS status;
  final String error;

  WavData({
    required this.sampleRate,
    required this.numChannels,
    required this.channels,
    required this.status,
    required this.error,
  });

  int get length => channels.isEmpty ? 0 : channels[0].length;
}

class _SampleResult {
  final double sample;
  final PARSE_STATUS status;
  final String error;

  _SampleResult({
    required this.sample,
    required this.status,
    required this.error,
  });
}

// Parser to handle simple PCM/Float-WAV-Files
class WavParser {
  static Future<WavData> parse(Uint8List bytes) async {
    final bd = ByteData.sublistView(bytes);
    // simple RIFF/WAVE-Check
    if (bytes.length < 44) {
      return WavData(
        sampleRate: 0,
        numChannels: 0,
        channels: [],
        status: PARSE_STATUS.ERROR,
        error: 'waveform_error_parse_file_to_short',
      );
      // throw FormatException('File to short');
    }

    // if (String.fromCharCodes(bytes.sublist(0, 3)) == 'ID3') {
    //   int size = ByteData.sublistView(bytes).getInt32(6, Endian.big);
    // }

    // if (String.fromCharCodes(bytes.sublist(0, 4)) == 'OggS') {
    //   int size = ByteData.sublistView(bytes).getInt32(6, Endian.big);
    //   print(size);
    //   print('size      '+String.fromCharCodes(bytes.sublist(size, 3)));
    //   print('size + 10 '+String.fromCharCodes(bytes.sublist(size + 10, 3)));
    // }

    if (String.fromCharCodes(bytes.sublist(0, 4)) != 'RIFF') {
      return WavData(
        sampleRate: 0,
        numChannels: 0,
        channels: [],
        status: PARSE_STATUS.ERROR,
        error: 'waveform_error_parse_missing_riff_header',
      );
      // throw FormatException('Missing RIFF-Header');
    }
    if (String.fromCharCodes(bytes.sublist(8, 12)) != 'WAVE') {
      return WavData(
        sampleRate: 0,
        numChannels: 0,
        channels: [],
        status: PARSE_STATUS.ERROR,
        error: 'waveform_error_parse_missing_wav_header',
      );
      // throw FormatException('Missing WAVE-Header');
    }

    int offset = 12;
    int? audioFormat;
    int? numChannels;
    int? sampleRate;
    int? bitsPerSample;
    int? dataOffset;
    int? dataSize;

    // analyzing Chunks
    while (offset + 8 <= bytes.length) {
      final chunkId = String.fromCharCodes(bytes.sublist(offset, offset + 4));
      final chunkSize = bd.getUint32(offset + 4, Endian.little);
      final chunkDataStart = offset + 8;

      if (chunkId == 'fmt ' && chunkSize >= 16 && chunkDataStart + chunkSize <= bytes.length) {
        audioFormat = bd.getUint16(chunkDataStart + 0, Endian.little);
        // WAVE_FORMAT_EXTENSIBLE: the real format is in the extension
        if (audioFormat == 0xFFFE && chunkSize >= 26) {
          audioFormat = bd.getUint16(chunkDataStart + 24, Endian.little);
        }
        numChannels = bd.getUint16(chunkDataStart + 2, Endian.little);
        sampleRate = bd.getUint32(chunkDataStart + 4, Endian.little);
        // byteRate = bd.getUint32(chunkDataStart + 8, Endian.little);
        // blockAlign = bd.getUint16(chunkDataStart + 12, Endian.little);
        bitsPerSample = bd.getUint16(chunkDataStart + 14, Endian.little);
      } else if (chunkId == 'data') {
        dataOffset = chunkDataStart;
        // The size is 0 or too large, if the recording was interrupted.
        final rest = bytes.length - chunkDataStart;
        dataSize = chunkSize == 0 ? rest : math.min(chunkSize, rest);
        if (chunkSize == 0) break;
      }

      offset = chunkDataStart + chunkSize;
      if (offset.isOdd) offset++; // Padding
      if (offset >= bytes.length) break;
    }

    if (audioFormat == null ||
        numChannels == null ||
        sampleRate == null ||
        bitsPerSample == null ||
        dataOffset == null ||
        dataSize == null ||
        numChannels == 0 ||
        sampleRate == 0 ||
        bitsPerSample < 8) {
      return WavData(
        sampleRate: 0,
        numChannels: 0,
        channels: [],
        status: PARSE_STATUS.ERROR,
        error: 'waveform_error_parse_malformed_wav_header',
      );
      // throw FormatException('Malformed WAV-Header');
    }

    if (!(audioFormat == 1 || audioFormat == 3)) {
      return WavData(
        sampleRate: 0,
        numChannels: 0,
        channels: [],
        status: PARSE_STATUS.ERROR,
        error: 'waveform_error_parse_unsupported_format',
      );
      // throw FormatException('Unsupported Format - only PCM (1) or IEEE Float (3) are supported');
    }

    final bytesPerSample = bitsPerSample ~/ 8;
    final frameSize = bytesPerSample * numChannels;
    final totalFrames = dataSize ~/ frameSize;

    final channels = List.generate(
      numChannels,
      (_) => List<double>.filled(totalFrames, 0.0, growable: false),
    );

    int pos = dataOffset;
    for (int i = 0; i < totalFrames; i++) {
      for (int ch = 0; ch < numChannels; ch++) {
        final sample = _readSample(
          bd,
          pos,
          bitsPerSample,
          audioFormat,
        );
        if (sample.status == PARSE_STATUS.ERROR) {
          return WavData(
            sampleRate: 0,
            numChannels: 0,
            channels: [],
            status: PARSE_STATUS.ERROR,
            error: sample.error,
          );
        }
        channels[ch][i] = sample.sample;
        pos += bytesPerSample;
      }
    }

    return WavData(
      sampleRate: sampleRate,
      numChannels: numChannels,
      channels: channels,
      status: PARSE_STATUS.OK,
      error: '',
    );
  }

  static _SampleResult _readSample(
    ByteData bd,
    int offset,
    int bitsPerSample,
    int audioFormat,
  ) {
    // PCM
    if (audioFormat == 1) {
      switch (bitsPerSample) {
        case 8:
          final v = bd.getUint8(offset);
          return _SampleResult(
            sample: (v - 128) / 128.0,
            status: PARSE_STATUS.OK,
            error: '',
          );
        case 16:
          final v = bd.getInt16(offset, Endian.little);
          return _SampleResult(
            sample: v / 32768.0,
            status: PARSE_STATUS.OK,
            error: '',
          );
        case 24:
          // 24-bit little endian, sign-extend auf 32-bit
          final b0 = bd.getUint8(offset);
          final b1 = bd.getUint8(offset + 1);
          final b2 = bd.getUint8(offset + 2);
          int v = (b2 << 16) | (b1 << 8) | b0;
          if (v & 0x800000 != 0) {
            v -= 0x1000000;
          }
          return _SampleResult(
            sample: v / 8388608.0, // 2^23
            status: PARSE_STATUS.OK,
            error: '',
          );
        case 32:
          final v = bd.getInt32(offset, Endian.little);
          return _SampleResult(
            sample: v / 2147483648.0, // 2^31
            status: PARSE_STATUS.OK,
            error: '',
          );
        default:
          return _SampleResult(
              sample: 0.0,
              status: PARSE_STATUS.ERROR,
              error: 'waveform_error_parse_unsupported_pcm_bit_depth' +
                  ':' +
                  bitsPerSample.toString());
        // throw FormatException('waveform_error_unsupported_pcm_bit_depth: $bitsPerSample');
      }
    }

    // IEEE Float
    if (audioFormat == 3) {
      if (bitsPerSample == 32) {
        final v = bd.getFloat32(offset, Endian.little);
        return _SampleResult(
          sample: v.clamp(-1.0, 1.0),
          status: PARSE_STATUS.OK,
          error: '',
        );
      } else {
        return _SampleResult(
            sample: 0.0,
            status: PARSE_STATUS.ERROR,
            error: 'waveform_error_parse_unsupported_float_bit_depth' +
                ':' +
                bitsPerSample.toString());
        // throw FormatException('waveform_error_unsupported_float_bit_depth: $bitsPerSample');
      }
    }
    return _SampleResult(
        sample: 0.0,
        status: PARSE_STATUS.ERROR,
        error: 'waveform_error_parse_unsupported_audioformat' +
            ':' +
            audioFormat.toString());
    // throw FormatException('waveform_error_unsupported_audioformat: $audioFormat');
  }
}

// Painter to draw waveform
// - Multichannel: channels are stacked vertically
// - per channel: centerline
class WavWaveformPainter extends CustomPainter {
  final WavData data;
  final Color backgroundColor;
  final Color waveformColor;
  final double strokeWidth;

  WavWaveformPainter({
    required this.data,
    required this.backgroundColor,
    required this.waveformColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paintBg = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.fill;

    canvas.drawRect(Offset.zero & size, paintBg);

    if (data.length == 0 || data.numChannels == 0) return;

    final numChannels = data.numChannels;
    final channelHeight = size.height / numChannels;

    final paintWave = Paint()
      ..color = waveformColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    for (int ch = 0; ch < numChannels; ch++) {
      _drawChannel(canvas, size, ch, channelHeight, paintWave);
    }
  }

  void _drawChannel(
    Canvas canvas,
    Size size,
    int channelIndex,
    double channelHeight,
    Paint paintWave,
  ) {
    final samples = data.channels[channelIndex];
    final totalSamples = samples.length;

    if (totalSamples == 0) return;

    final top = channelIndex * channelHeight;
    final midY = top + channelHeight / 2;

    // Centerline
    final zeroPaint = Paint()
      ..color = Colors.green
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;
    canvas.drawLine(
      Offset(0, midY),
      Offset(size.width, midY),
      zeroPaint,
    );

    // Downsampling: for every pixel a Min/Max-Aggregation
    final width = size.width;
    if (width <= 0) return;

    final samplesPerPixel = math.max(1, (totalSamples / width).floor());
    final path = Path();

    for (int x = 0; x < width; x++) {
      final start = x * samplesPerPixel;
      if (start >= totalSamples) break;
      final end = math.min(start + samplesPerPixel, totalSamples);

      double minVal = 1.0;
      double maxVal = -1.0;
      for (int i = start; i < end; i++) {
        final v = samples[i];
        if (v < minVal) minVal = v;
        if (v > maxVal) maxVal = v;
      }

      final xPos = x.toDouble();
      final yMin = midY - minVal * (channelHeight / 2);
      final yMax = midY - maxVal * (channelHeight / 2);

      path.moveTo(xPos, yMin);
      path.lineTo(xPos, yMax);
    }

    canvas.drawPath(path, paintWave);
  }

  @override
  bool shouldRepaint(covariant WavWaveformPainter oldDelegate) {
    return oldDelegate.data != data ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.waveformColor != waveformColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

class MorseAnalysisResult {
  final String bits; // z.B. "111000111000000..."
  final String morse; // z.B. "... --- ..."
  final String text; // z.B. "SOS"

  MorseAnalysisResult({
    required this.bits,
    required this.morse,
    required this.text,
  });
}

// ------------------------------------------------------------
// PARAMETER-KLASSE (für GCWizard-UI einstellbar)
// ------------------------------------------------------------
class MorseParams {
  /// Lautstärke, ab der ein Ton gilt, in Prozent zwischen leise und laut
  final int threshold;

  /// Länge eines Punktes in Millisekunden, 0: selbst bestimmen
  final int dotLength;

  const MorseParams({
    this.threshold = 50,
    this.dotLength = 0,
  });
}

const Map<String, String> _morseMap = {
  '.-': 'A',
  '-...': 'B',
  '-.-.': 'C',
  '-..': 'D',
  '.': 'E',
  '..-.': 'F',
  '--.': 'G',
  '....': 'H',
  '..': 'I',
  '.---': 'J',
  '-.-': 'K',
  '.-..': 'L',
  '--': 'M',
  '-.': 'N',
  '---': 'O',
  '.--.': 'P',
  '--.-': 'Q',
  '.-.': 'R',
  '...': 'S',
  '-': 'T',
  '..-': 'U',
  '...-': 'V',
  '.--': 'W',
  '-..-': 'X',
  '-.--': 'Y',
  '--..': 'Z',
  '-----': '0',
  '.----': '1',
  '..---': '2',
  '...--': '3',
  '....-': '4',
  '.....': '5',
  '-....': '6',
  '--...': '7',
  '---..': '8',
  '----.': '9',
};

// ------------------------------------------------------------
// PCM → loudness over time
// ------------------------------------------------------------

/// Number of loudness values per second
const _LOUDNESS_RATE = 500;

/// Number of values for the smoothing
const _LOUDNESS_WINDOW = 5;

List<double> _loudness(WavData wav) {
  if (wav.length == 0 || wav.sampleRate == 0) return const [];

  final count = math.max(1, (wav.length * _LOUDNESS_RATE / wav.sampleRate).ceil());
  final sums = List<double>.filled(count, 0.0);
  final sizes = List<int>.filled(count, 0);
  for (final samples in wav.channels) {
    // a constant offset is not a sound
    final offset = samples.reduce((a, b) => a + b) / samples.length;
    for (int i = 0; i < samples.length; i++) {
      final index = math.min(count - 1, i * _LOUDNESS_RATE ~/ wav.sampleRate);
      final value = samples[i] - offset;
      sums[index] += value * value;
      sizes[index]++;
    }
  }

  return List<double>.generate(count, (i) {
    double sum = 0;
    int size = 0;
    final last = math.min(count - 1, i + _LOUDNESS_WINDOW ~/ 2);
    for (int j = math.max(0, i - _LOUDNESS_WINDOW ~/ 2); j <= last; j++) {
      sum += sums[j];
      size += sizes[j];
    }
    return size == 0 ? 0.0 : math.sqrt(sum / size);
  });
}

// ------------------------------------------------------------
// level between quiet and loud, null: there is no signal
// ------------------------------------------------------------
double? _estimateLevel(List<double> loudness, MorseParams p) {
  if (loudness.isEmpty) return null;
  final sorted = [...loudness]..sort();
  if (sorted.last < 0.001) return null;

  // ignore single clicks
  final half = sorted[(sorted.length * 0.99).floor()] / 2;
  final split = sorted.indexWhere((value) => value > half);
  if (split <= 0) return null;

  final quiet = sorted[split ~/ 2];
  final loud = sorted[(split + sorted.length) ~/ 2];
  return quiet + (loud - quiet) * p.threshold / 100;
}

// ------------------------------------------------------------
// get RUNS (0/1-Segments)
// ------------------------------------------------------------
class _Run {
  final int value; // 0 oder 1
  final int length;
  const _Run(this.value, this.length);
}

/// Runs shorter than [minLength] belong to the run before.
List<_Run> _joinShortRuns(List<_Run> runs, int minLength) {
  final joined = <_Run>[];
  for (final run in runs) {
    if (joined.isNotEmpty && (run.length < minLength || joined.last.value == run.value)) {
      joined.last = _Run(joined.last.value, joined.last.length + run.length);
    } else {
      joined.add(run);
    }
  }
  return joined;
}

// ------------------------------------------------------------
// estimate length of a dot: the shortest tones and pauses
// ------------------------------------------------------------
double _estimateDot(List<_Run> runs) {
  final lengths = runs.map((run) => run.length).toList()..sort();
  final shortest = lengths[lengths.length ~/ 20];

  double? median(int value) {
    final dots = runs
        .where((run) => run.value == value && run.length < 2 * shortest)
        .map((run) => run.length)
        .toList()
      ..sort();
    return dots.isEmpty ? null : dots[dots.length ~/ 2].toDouble();
  }

  // Smoothing makes tones longer and pauses shorter.
  final on = median(1), off = median(0);
  return on == null || off == null ? on ?? off! : (on + off) / 2;
}

/// Minimum length of a pause between words. Letters are 3 dots apart, words 7. But often both pauses are
/// longer. Then the first clear jump between the lengths counts.
double _estimateWordPause(List<_Run> runs, double dot) {
  final pauses = runs
      .where((run) => run.value == 0 && run.length >= 2 * dot)
      .map((run) => run.length)
      .toList()
    ..sort();
  for (int i = 1; i < pauses.length; i++) {
    if (pauses[i] > 1.5 * pauses[i - 1]) return math.sqrt(pauses[i] * pauses[i - 1]);
  }
  return 5 * dot;
}

// ------------------------------------------------------------
// RUNS → MORSE
// ------------------------------------------------------------
String _runsToMorse(List<_Run> allRuns, MorseParams p) {
  // Runs shorter than 10 ms are noise.
  var runs = _joinShortRuns(allRuns, 5);
  // silence before and after
  if (runs.isNotEmpty && runs.first.value == 0) runs.removeAt(0);
  if (runs.isNotEmpty && runs.last.value == 0) runs.removeLast();
  if (runs.isEmpty) return '';

  final dot = p.dotLength > 0 ? p.dotLength * _LOUDNESS_RATE / 1000 : _estimateDot(runs);
  if (p.dotLength > 0) runs = _joinShortRuns(runs, (dot / 3).ceil());
  final wordPause = _estimateWordPause(runs, dot);

  final out = StringBuffer();
  for (final run in runs) {
    if (run.value == 1) {
      out.write(run.length < 2 * dot ? '.' : '-');
    } else if (run.length >= wordPause) {
      out.write(' | ');
    } else if (run.length >= 2 * dot) {
      out.write(' ');
    }
  }
  return out.toString();
}

// ------------------------------------------------------------
// MORSE → TEXT
// ------------------------------------------------------------
String _decodeMorse(String morse) {
  if (morse.isEmpty) return "";
  final words = morse.split(" | ");
  final out = StringBuffer();

  for (int w = 0; w < words.length; w++) {
    final letters = words[w].split(" ");
    for (final l in letters) {
      if (l.isEmpty) continue;
      out.write(_morseMap[l] ?? "?");
    }
    if (w < words.length - 1) out.write(" ");
  }
  return out.toString();
}

// ------------------------------------------------------------
// Main: PCM → MORSE → TEXT
// ------------------------------------------------------------
Future<MorseAnalysisResult> analyzeMorseFromWavBytes(
  Uint8List bytes, {
  MorseParams params = const MorseParams()
}) async {
  final wav = await WavParser.parse(bytes);
  final loudness = _loudness(wav);
  final level = _estimateLevel(loudness, params);
  final bits = level == null ? <int>[] : loudness.map((v) => v > level ? 1 : 0).toList();

  final runs = _joinShortRuns(bits.map((bit) => _Run(bit, 1)).toList(), 1);

  final morse = _runsToMorse(runs, params);
  final text = _decodeMorse(morse);

  return MorseAnalysisResult(
    bits: bits.join(),
    morse: morse,
    text: text,
  );
}

Future<WavedataAndMorseResult> analyzeWav({
  required Uint8List wavBytes,
  MorseParams morseParams = const MorseParams(),
  SendPort? sendAsyncPort
}) async {
  final wavData = await WavParser.parse(wavBytes);

  if (wavData.status == PARSE_STATUS.ERROR) {
    return WavedataAndMorseResult(
      wavData: wavData,
      bits: '',
      morse: '',
      text: '',
      status: PARSE_STATUS.ERROR,
      error: wavData.error,
    );
  }

  final morse = await analyzeMorseFromWavBytes(wavBytes, params: morseParams);

  return WavedataAndMorseResult(
    wavData: wavData,
    bits: morse.bits,
    morse: morse.morse,
    text: morse.text,
    status: PARSE_STATUS.OK,
    error: '',
  );
}

Future<WavedataAndMorseResult> analyseSoundfileAsync(GCWAsyncExecuterParameters? jobData) async {
  if (jobData?.parameters is! WaveformJobData) {
    return Future.value(
      WavedataAndMorseResult(
          wavData: WavData(sampleRate: 0, numChannels: 0, channels: <List<double>>[], status: PARSE_STATUS.ERROR, error: ''),
          bits: '',
          morse: '',
          text: '',
          status: PARSE_STATUS.ERROR,
          error: ''));
  }

  var params = jobData!.parameters as WaveformJobData;
  var output = await analyzeWav(
      sendAsyncPort: jobData.sendAsyncPort,
      wavBytes: params.jobDataBytes,
      morseParams: params.jobMorseParams,
  );

  jobData.sendAsyncPort?.send(output);
  return output;
}

Future<Uint8List> renderWav({
    required WavData wavData,
    required double height,
    int? maxWidth,
    int minWidth = 300,
    Color backgroundColor = Colors.black,
    Color waveformColor = Colors.orange,
    double strokeWidth = 1.0
  }) async {

  if (wavData.status == PARSE_STATUS.ERROR) {
    return Uint8List(0);
  }
  const int webMaxTextureSize = 8192; // WebGL Limit

  final totalSamples = wavData.length;

  // Downsampling-Faktor
  // double samplesPerPixel = 1.0;
  //
  // if (totalSamples > webMaxTextureSize) {
  //   samplesPerPixel = totalSamples / webMaxTextureSize;
  // }

  int width = math.min(totalSamples, webMaxTextureSize);

  if (width < minWidth) width = minWidth;

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, width.toDouble(), height));

  final painter = WavWaveformPainter(
    data: wavData,
    backgroundColor: backgroundColor,
    waveformColor: waveformColor,
    strokeWidth: strokeWidth,
  );

  painter.paint(canvas, Size(width.toDouble(), height));

  final picture = recorder.endRecording();
  final uiImage = await picture.toImage(width, height.toInt());

  final pngData = await uiImage.toByteData(format: ui.ImageByteFormat.png);
  if (pngData == null) {
    return Uint8List(0);
  }
  return pngData.buffer.asUint8List();
}