/// Bilddateien lesen, umformen und als PNG schreiben. Einzige Datei, die das
/// Paket `image` kennt (Wrapper-Pflicht, Q4).
library;

import 'dart:math';
import 'dart:typed_data';

import 'package:image/image.dart';

import '../../src/files.dart';
import '../../src/result.dart';
import '../../src/run_contract.dart';

/// Formate wie in der alten App. Das Paket kann mehr, erkennt manche davon
/// (z. B. TGA) aber so ungenau, dass auch andere Dateien durchgingen.
const _formats = {
  ImageFormat.jpg,
  ImageFormat.png,
  ImageFormat.gif,
  ImageFormat.bmp,
  ImageFormat.tiff,
  ImageFormat.webp,
};

/// Ab dieser Größe zählt Tempo mehr als Dateigröße: Ein Foto mit 12 Megapixeln
/// ist mit Stufe 1 etwa viermal so schnell gepackt und höchstens ein Fünftel
/// größer.
const _fastPixels = 2000000;

/// MIME-Typ und Endung, wenn [bytes] ein Bild sind. Ein Text wie „BMW“ beginnt
/// wie eine BMP-Datei; anders als ein Bild enthält er aber kein Nullbyte.
({String mime, String extension})? imageTypeOf(Uint8List bytes) {
  if (!bytes.contains(0)) return null;
  return switch (findFormatForData(bytes)) {
    ImageFormat.jpg => (mime: 'image/jpeg', extension: 'jpg'),
    ImageFormat.png => (mime: 'image/png', extension: 'png'),
    ImageFormat.gif => (mime: 'image/gif', extension: 'gif'),
    ImageFormat.bmp => (mime: 'image/bmp', extension: 'bmp'),
    ImageFormat.tiff => (mime: 'image/tiff', extension: 'tiff'),
    ImageFormat.webp => (mime: 'image/webp', extension: 'webp'),
    _ => null,
  };
}

/// Liest [file] mit allen Einzelbildern. Die Aufnahmerichtung eines Fotos
/// (EXIF) ist danach schon angewendet.
Result<Image> readImage(FileValue file) {
  if (!_formats.contains(findFormatForData(file.bytes))) {
    return const Err(AppException('error_file_type'));
  }
  final Image? image;
  try {
    image = decodeImage(file.bytes);
  } on Object {
    // Beschädigte Dateien lösen im Paket verschiedene Fehler aus, auch
    // `RangeError`.
    return const Err(AppException('error_image_damaged'));
  }
  return image == null
      ? const Err(AppException('error_image_damaged'))
      : Ok(image);
}

/// Größe und Zahl der Einzelbilder, ohne das ganze Bild zu lesen. `null`, wenn
/// [bytes] kein lesbares Bild sind.
({int width, int height, int frames})? imageSize(Uint8List bytes) {
  if (!_formats.contains(findFormatForData(bytes))) return null;
  try {
    final info = findDecoderForData(bytes)?.startDecode(bytes);
    return info == null
        ? null
        : (width: info.width, height: info.height, frames: info.numFrames);
  } on Object {
    return null;
  }
}

/// Verkleinert [image] unter Beibehaltung der Seiten auf höchstens [width] mal
/// [height] Punkte und sagt je Punkt, Zeile für Zeile, ob er dunkel ist.
/// Durchsichtiges zählt als weiß.
({int width, int height, List<bool> dark}) darkPixels(
  Image image,
  int width,
  int height,
) {
  final wide = image.width * height > image.height * width;
  final source = image.convert(
    format: Format.uint8,
    numChannels: 4,
    noAnimation: true,
  );
  final small = width == image.width && height == image.height
      ? source
      : copyResize(
          source,
          width: wide ? width : max(1, image.width * height ~/ image.height),
          height: wide ? max(1, image.height * width ~/ image.width) : height,
          interpolation: Interpolation.average,
        );
  return (
    width: small.width,
    height: small.height,
    dark: [
      for (final pixel in small)
        255 - (255 - pixel.luminance) * pixel.a / 255 < 128,
    ],
  );
}

/// Rohe Farbwerte, Punkt für Punkt, [channels] Werte je Punkt: 3 für Rot, Grün,
/// Blau, 4 mit Deckkraft, 1 oder 2 bei Bildern in Graustufen.
typedef Samples = ({int width, int height, int channels, Uint8List data});

/// Farbwerte von [image] mit 8 Bit, bei Animationen vom ersten Bild. Ohne
/// [channels] so viele, wie das Bild hat; Farbtabellen werden aufgelöst.
Samples imageSamples(Image image, {int? channels}) {
  final wanted = channels ?? image.numChannels;
  final plain = image.convert(
    format: Format.uint8,
    numChannels: wanted,
    noAnimation: true,
  );
  return (
    width: plain.width,
    height: plain.height,
    channels: plain.numChannels,
    data: plain.getBytes(),
  );
}

/// Ein Bild, für Dateien, die das Paket `image` nicht kennen.
typedef Picture = Image;

Image samplesImage(Samples samples) => Image.fromBytes(
  width: samples.width,
  height: samples.height,
  bytes: samples.data.buffer,
  bytesOffset: samples.data.offsetInBytes,
  numChannels: samples.channels,
);

/// Schreibt [samples] ohne Verlust als PNG.
FileValue samplesPng(String name, Samples samples) => _png(
  name,
  PngEncoder(level: samples.width * samples.height > _fastPixels ? 1 : null)
      .encode(samplesImage(samples)),
);

/// Hebt Kanten hervor (Sobel-Filter), [amount] von 0 bis 1.
Image detectEdges(Image image, double amount) => sobel(image, amount: amount);

/// Verkleinert [image], wenn eine Seite länger als [size] Punkte ist.
Image fitImage(Image image, int size) => max(image.width, image.height) <= size
    ? image
    : image.width > image.height
    ? copyResize(image, width: size, interpolation: Interpolation.average)
    : copyResize(image, height: size, interpolation: Interpolation.average);

/// Größere Bilder schreiben die Tools nicht (Punkte).
const maxImagePixels = 25000000;

/// Ein Fehler, wenn ein Bild mit [width] mal [height] Punkten zu groß wäre.
AppException? tooManyPixels(int width, int height) =>
    width * height <= maxImagePixels
    ? null
    : AppException(
        'error_image_size',
        fields: {'width': width, 'height': height},
      );

/// Zeichnet Kästchen, Zeile für Zeile, als PNG. [cells] sind Nummern in
/// [colors] (`0xRRGGBB`), ein Kästchen ist [scale] Punkte groß. Der Rand hat die
/// erste Farbe.
FileValue cellsPng(
  String name,
  int width,
  int height,
  List<int> cells,
  List<int> colors, {
  required int scale,
  int border = 0,
}) {
  final palette = PaletteUint8(colors.length, 3);
  for (final (i, color) in colors.indexed) {
    palette.setRgb(i, color >> 16 & 0xFF, color >> 8 & 0xFF, color & 0xFF);
  }
  final image = Image(
    width: width * scale + 2 * border,
    height: height * scale + 2 * border,
    numChannels: 1,
    withPalette: true,
    palette: palette,
  );
  final points = image.toUint8List();
  for (var y = 0; y < height * scale; y++) {
    final row = (y + border) * image.width + border, from = y ~/ scale * width;
    for (var x = 0; x < width * scale; x++) {
      points[row + x] = cells[from + x ~/ scale];
    }
  }
  return _png(
    name,
    PngEncoder(
      level: image.width * image.height > _fastPixels ? 1 : null,
      filter: PngFilter.none,
    ).encode(image),
  );
}

/// Kästchengröße, mit der auch kleine Bilder gut zu sehen sind.
int cellScale(int width, int height) =>
    (600 ~/ max(width, height)).clamp(1, 20);

/// Dehnt oder staucht [image] auf [width] mal [height] Punkte, ohne Farben zu
/// mischen.
Image stretchImage(Image image, int width, int height) =>
    copyResize(image, width: width, height: height, maintainAspect: false);

/// Spiegelt [image], dann dreht es um [rotate] Grad im Uhrzeigersinn (ein
/// Vielfaches von 90, also ohne Verlust). [image] selbst kann sich ändern.
Image flipRotate(
  Image image, {
  required bool horizontal,
  required bool vertical,
  required int rotate,
}) {
  if (horizontal) flipHorizontal(image);
  if (vertical) flipVertical(image);
  return rotate == 0 ? image : copyRotate(image, angle: rotate);
}

/// Passt [image] ohne Verzerrung in [width] mal [height] Punkte ein, der Rest
/// wird weiß, auch hinter Durchsichtigem.
Image fitInto(Image image, int width, int height) {
  final wide = image.width * height > image.height * width;
  final w = wide
      ? width
      : max(1, (image.width * height / image.height).round());
  final h = wide
      ? max(1, (image.height * width / image.width).round())
      : height;
  final fitted = w == image.width && h == image.height
      ? image
      : copyResize(
          image,
          width: w,
          height: h,
          maintainAspect: false,
          interpolation: w < image.width
              ? Interpolation.average
              : Interpolation.nearest,
        );
  return compositeImage(
    fill(
      Image(width: width, height: height),
      color: ColorRgb8(255, 255, 255),
    ),
    fitted.convert(format: Format.uint8, numChannels: 4, noAnimation: true),
    dstX: (width - w) ~/ 2,
    dstY: (height - h) ~/ 2,
  );
}

/// [image] als einzelner Abschnitt einer GIF-Datei: Lage, eigene Farbtabelle und
/// Punkte. Bis 256 Farben bleiben erhalten, mehr werden gerastert.
Uint8List gifFrame(Image image) {
  final bytes = GifEncoder().encode(
    _paletted(image) ?? quantize(image, dither: DitherKernel.floydSteinberg),
    singleFrame: true,
  );
  // Kopf (13), Wiederholung (19) und Steuerblock (8) schreibt der Aufrufer.
  return Uint8List.sublistView(bytes, 40, bytes.length - 1);
}

/// [image] mit genau seinen Farben als Palette, `null` bei mehr als 256.
Image? _paletted(Image image) {
  final numbers = <int, int>{};
  final points = Uint8List(image.width * image.height);
  var i = 0;
  for (final p in image) {
    final color = p.r.toInt() << 16 | p.g.toInt() << 8 | p.b.toInt();
    final number = numbers[color] ??= numbers.length;
    if (number > 255) return null;
    points[i++] = number;
  }
  final palette = PaletteUint8(256, 3);
  for (final MapEntry(key: color, value: number) in numbers.entries) {
    palette.setRgb(number, color >> 16, color >> 8 & 0xFF, color & 0xFF);
  }
  return Image.fromBytes(
    width: image.width,
    height: image.height,
    bytes: points.buffer,
    numChannels: 1,
    withPalette: true,
    palette: palette,
  );
}

/// Schreibt [image] als PNG, Animationen als animiertes PNG. Das dauert bei
/// großen Bildern am längsten, deshalb kommt [ctx] nach jedem Einzelbild dran.
Future<FileValue> writePng(Image image, String name, RunContext ctx) async {
  final level = image.width * image.height > _fastPixels ? 1 : null;
  if (!_isAnimation(image)) {
    return _png(name, PngEncoder(level: level).encode(image));
  }
  // Ohne Filter bleiben Bilder mit wenigen Farben etwa halb so groß.
  final palette = image.hasPalette;
  final encoder = palette
      ? PngEncoder(level: level, filter: PngFilter.none)
      : PngEncoder(level: level);
  encoder
    ..start(image.numFrames)
    ..repeat = image.loopCount;
  for (final (i, frame) in image.frames.indexed) {
    // Ein PNG speichert die Dauer in 16 Bit. Längere Pausen (über 65 Sekunden)
    // würden sonst zu zufällig kurzen.
    frame.frameDuration = min(frame.frameDuration, 0xFFFF);
    // Jedes Einzelbild darf eine eigene Palette haben, ein PNG nur eine. In
    // Echtfarben bleibt jede Farbe erhalten.
    encoder.addFrame(
      palette
          ? frame.convert(
              format: Format.uint8,
              numChannels: 4,
              noAnimation: true,
            )
          : frame,
    );
    ctx.progress(i + 1, image.numFrames);
    await ctx.checkpoint();
  }
  return _png(name, encoder.finish()!);
}

/// Mehrere gleich große Bilder. Ungleich große (Seiten einer TIFF-Datei) sind
/// keine Animation; von ihnen schreibt das Paket nur das größte.
bool _isAnimation(Image image) =>
    image.hasAnimation &&
    image.frames.every(
      (f) => f.width == image.width && f.height == image.height,
    );

FileValue _png(String name, Uint8List bytes) =>
    FileValue(name, bytes, mime: 'image/png');
