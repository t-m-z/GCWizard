/// Bewegte Bilder lesen und als GIF schreiben.
library;

import 'dart:math';
import 'dart:typed_data';

import '../../src/files.dart';
import '../../src/result.dart';
import '../../src/run_contract.dart';
import '../files/file_type.dart';
import '../images/image_file.dart';

/// Ein gelesenes bewegtes Bild.
typedef Animation = ({
  /// Verschiedene Bilder, Punkt für Punkt in Rot, Grün, Blau.
  List<Samples> images,

  /// Einzelbilder: Nummer in `images` und Dauer in Millisekunden.
  List<Shown> frames,

  /// Durchläufe, 0 = endlos.
  int loops,
});

/// Bild mit dieser Nummer (ab 0) für so viele Millisekunden.
typedef Shown = ({int image, int duration});

Future<Result<Animation>> readAnimation(FileValue file, RunContext ctx) async {
  ctx.progressIndeterminate();
  await ctx.checkpoint();
  final read = readImage(file);
  if (read case Err(:final error)) return Err(error);
  final source = (read as Ok<Picture>).value;
  final images = <Samples>[];
  final numbers = <int, List<int>>{};
  final frames = <Shown>[];
  final count = source.numFrames;
  for (final (i, frame) in source.frames.indexed) {
    final samples = imageSamples(frame, channels: 3);
    // Gleiche Prüfsumme heißt noch nicht gleiches Bild.
    final same = numbers[_checksum(samples.data)] ??= [];
    var number = same.where((n) => _equal(images[n], samples)).firstOrNull;
    if (number == null) {
      number = images.length;
      images.add(samples);
      same.add(number);
    }
    frames.add((image: number, duration: frame.frameDuration));
    ctx.progress(i + 1, count);
    await ctx.checkpoint();
  }
  return Ok((
    images: images,
    frames: frames,
    loops: _loops(file.bytes, source.loopCount),
  ));
}

/// Im GIF steht, wie oft es nach dem ersten Durchlauf von vorn beginnt; fehlt die
/// Angabe, läuft es einmal.
int _loops(Uint8List bytes, int count) {
  if (imageTypeOf(bytes)?.extension != 'gif') return count;
  if (_find(bytes, 'NETSCAPE2.0') < 0) return 1;
  return count == 0 ? 0 : count + 1;
}

int _find(Uint8List bytes, String text) {
  final signs = text.codeUnits;
  outer:
  for (var i = 0; i + signs.length <= bytes.length; i++) {
    for (var j = 0; j < signs.length; j++) {
      if (bytes[i + j] != signs[j]) continue outer;
    }
    return i;
  }
  return -1;
}

int _checksum(Uint8List data) {
  var sum = 17;
  for (final value in data) {
    sum = (sum * 31 + value) & 0xFFFFFFF;
  }
  return sum;
}

bool _equal(Samples a, Samples b) {
  if (a.width != b.width || a.height != b.height) return false;
  for (var i = 0; i < a.data.length; i++) {
    if (a.data[i] != b.data[i]) return false;
  }
  return true;
}

/// Ein Bild aus der Datei, erst beim Aufruf gelesen.
typedef ImageSource = Picture Function();

/// Alle Bilder in [file]: ein einzelnes, die Einzelbilder einer Animation oder
/// die Bilder eines ZIP-Archivs in der Reihenfolge ihrer Namen.
Result<List<ImageSource>> imagesIn(FileValue file) {
  final type = fileTypeOf(file.bytes);
  if (type.extension != 'zip') {
    return readImage(file)
        .map((image) => [for (final frame in image.frames) () => frame]);
  }
  final content = unpack(file.bytes, type, maxBytes: _zipLimit) ?? const [];
  final images = [
    for (final (:name, size: _, :bytes) in content)
      if (bytes != null && imageTypeOf(bytes) != null) FileValue(name, bytes),
  ]..sort((a, b) => _compareNames(a.name, b.name));
  if (images.isEmpty)
    return const Err(AppException('error_animation_no_image'));
  return Ok([
    for (final image in images)
      () => switch (readImage(image)) {
        Ok(:final value) => value.frames.first,
        Err(:final error) => throw error,
      },
  ]);
}

const _zipLimit = 200000000;

/// „bild2“ steht vor „bild10“.
int _compareNames(String a, String b) {
  String key(String name) => name.toLowerCase().replaceAllMapped(
    RegExp(r'\d+'),
    (m) => m[0]!.padLeft(12, '0'),
  );
  return key(a).compareTo(key(b));
}

/// So viele Einzelbilder schreibt das Tool höchstens.
const maxFrames = 10000;

/// Größere Dateien schreibt das Tool nicht (Bytes).
const _maxGif = 100000000;

/// Schreibt [frames] als GIF, so groß wie das größte Bild mal [scale] Prozent.
/// [loops] Durchläufe, 0 = endlos.
Future<Result<FileValue>> writeAnimation(
  String name,
  List<ImageSource> sources,
  List<Shown> frames, {
  required int loops,
  required int scale,
  required RunContext ctx,
}) async {
  if (frames.length > maxFrames) {
    return const Err(
      AppException('error_animation_frames', fields: {'max': maxFrames}),
    );
  }
  final used = {for (final frame in frames) frame.image};
  var width = 1, height = 1;
  final blocks = <int, Uint8List>{};
  try {
    for (final number in used) {
      final image = sources[number]();
      width = max(width, image.width);
      height = max(height, image.height);
      await ctx.checkpoint();
    }
    width = max(1, width * scale ~/ 100);
    height = max(1, height * scale ~/ 100);
    if (width > 0xFFFF || height > 0xFFFF) return Err(_tooLarge(width, height));
    if (tooManyPixels(width * used.length, height) != null) {
      return Err(_tooLarge(width, height));
    }
    for (final (i, number) in used.indexed) {
      blocks[number] = gifFrame(fitInto(sources[number](), width, height));
      ctx.progress(i + 1, used.length);
      await ctx.checkpoint();
    }
  } on AppException catch (error) {
    return Err(error);
  }
  final size = frames.fold<int>(0, (sum, f) => sum + blocks[f.image]!.length);
  if (size > _maxGif) return Err(_tooLarge(width, height));

  void short(BytesBuilder to, int value) => to
    ..addByte(value & 0xFF)
    ..addByte(value >> 8 & 0xFF);
  final gif = BytesBuilder(copy: false)..add('GIF89a'.codeUnits);
  short(gif, width);
  short(gif, height);
  gif.add(const [0, 0, 0]); // keine gemeinsame Farbtabelle
  if (loops != 1) {
    gif
      ..add(const [0x21, 0xFF, 11])
      ..add('NETSCAPE2.0'.codeUnits)
      ..add(const [3, 1]);
    short(gif, loops == 0 ? 0 : loops - 1);
    gif.addByte(0);
  }
  // GIF kennt Hundertstelsekunden. Der Rest geht ins nächste Bild ein, damit die
  // Gesamtdauer stimmt.
  var time = 0, written = 0;
  for (final (:image, :duration) in frames) {
    time += duration;
    var left = (time / 10).round() - written;
    written += left;
    do {
      final delay = min(left, 0xFFFF);
      gif.add(const [0x21, 0xF9, 4, 4]); // Bild stehen lassen
      short(gif, delay);
      gif
        ..add(const [0, 0])
        ..add(blocks[image]!);
      left -= delay;
    } while (left > 0);
  }
  gif.addByte(0x3B);
  return Ok(FileValue(name, gif.takeBytes(), mime: 'image/gif'));
}

AppException _tooLarge(int width, int height) => AppException(
  'error_animation_size',
  fields: {'field': 'scale', 'width': width, 'height': height},
);

/// Aufeinanderfolgende gleiche Bilder werden eines.
List<Shown> joined(List<Shown> frames) {
  final result = <Shown>[];
  for (final frame in frames) {
    if (result.isNotEmpty && result.last.image == frame.image) {
      result.last = (
        image: frame.image,
        duration: result.last.duration + frame.duration,
      );
    } else {
      result.add(frame);
    }
  }
  return result;
}

final _separators = RegExp(r'[\s,;]+');
final _entry = RegExp(r'^(\d{1,5})(?:[:=](\d{1,7}))?$');

/// Liest eine Bildfolge wie `1:400 2 1:200`: Nummer des Bildes ab 1, dahinter
/// die Dauer in Millisekunden, sonst gilt [duration]. [count] Bilder gibt es.
Result<List<Shown>> readSequence(
  String text, {
  required String field,
  required int count,
  required int duration,
}) {
  final frames = <Shown>[];
  for (final part in text.split(_separators)) {
    if (part.isEmpty) continue;
    final match = _entry.firstMatch(part);
    final number = int.tryParse(match?[1] ?? '') ?? 0;
    if (match == null || number < 1 || number > count) {
      return Err(
        AppException(
          'error_animation_sequence',
          fields: {'field': field, 'entry': part, 'count': count},
        ),
      );
    }
    frames.add((
      image: number - 1,
      duration: int.parse(match[2] ?? '$duration'),
    ));
  }
  return Ok(frames);
}

/// Kleine Ansicht eines Bildes für Tabellen.
Uint8List previewPng(Samples image) => samplesPng(
  '',
  imageSamples(fitImage(samplesImage(image), 160), channels: 3),
).bytes;

/// Alle Bilder als PNG in einem ZIP-Archiv.
Uint8List imagesZip(List<Samples> images) {
  final digits = '${images.length}'.length;
  return zipFiles([
    for (final (i, image) in images.indexed)
      (
        name: '${'${i + 1}'.padLeft(digits, '0')}.png',
        bytes: samplesPng('', image).bytes,
      ),
  ]);
}
