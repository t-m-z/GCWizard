part of 'package:gc_wizard/tools/images_and_files/jabcode/logic_new/jabcode.dart';

// ---------------------------------------------------------------------------
// Konstanten (#define in jabcode.h)
// ---------------------------------------------------------------------------

const String jabVersion = '2.0.0';

const int maxSymbolNumber = 61;
const int maxColorNumber = 256;
const int maxSizeEncodingMode = 256;
const int jabEncodingModes = 6;
const int encMax = 1000000;
const int numberOfMaskPatterns = 8; // NUMBER_OF_MASK_PATTERNS

const int defaultSymbolNumber = 1;
const int defaultModuleSize = 12;
const int defaultColorNumber = 8;
const int defaultModuleColorMode = 2;
const int defaultEccLevel = 3;
const int defaultMaskingReference = 7;

const int distanceToBorder = 4;
const int maxAlignmentNumber = 9;
const int colorPaletteNumber = 4;

const int bitmapBitsPerPixel = 32;
const int bitmapBitsPerChannel = 8;
const int bitmapChannelCount = 4;

const int jabSuccess = 1;
const int jabFailure = 0;

const int normalDecode = 0;
const int compatibleDecode = 1;

/// `VERSION2SIZE(x) (x * 4 + 17)`
int version2size(int x) => x * 4 + 17;

/// `SIZE2VERSION(x) ((x - 17) / 4)`
int size2version(int x) => (x - 17) ~/ 4;

// ---------------------------------------------------------------------------
// Structs
// ---------------------------------------------------------------------------

/// `jab_vector2d` – 2D-Integer-Vektor
class JabVector2d {
  int x;
  int y;
  JabVector2d(this.x, this.y);

  @override
  String toString() => 'JabVector2d($x, $y)';
}

/// `jab_point` – 2D-Float-Vektor
class JabPoint {
  double x;
  double y;
  JabPoint(this.x, this.y);
}

/// `jab_data` – Nutzdaten-Struktur (`length` + flexibles `char data[]`)
class JabData {
  int length;
  Uint8List data;

  JabData(this.length, this.data);

  factory JabData.fromBytes(Uint8List bytes) => JabData(bytes.length, bytes);
}

/// `jab_bitmap` – Code-Bitmap (RGBA-Pixelbuffer)
class JabBitmap {
  int width;
  int height;
  int bitsPerPixel;
  int bitsPerChannel;
  int channelCount;
  Uint8List pixel;

  JabBitmap({
    required this.width,
    required this.height,
    this.bitsPerPixel = bitmapBitsPerPixel,
    this.bitsPerChannel = bitmapBitsPerChannel,
    this.channelCount = bitmapChannelCount,
    Uint8List? pixel,
  }) : pixel = pixel ?? Uint8List(width * height * channelCount);
}

/// `jab_symbol` – interne Repräsentation eines JAB-Code-Symbols
class JabSymbol {
  int index = 0;
  JabVector2d sideSize = JabVector2d(0, 0);
  int host = -1;
  List<int> slaves = List.filled(4, -1);
  List<int> wcwr = List.filled(2, 0);
  JabData? data;
  Uint8List? dataMap;
  JabData? metadata;
  Uint8List? matrix;
}

/// `jab_encode` – Encoder-Parameter (entspricht dem Rückgabewert von `createEncode`)
class JabEncode {
  int colorNumber;
  int symbolNumber;
  int moduleSize = defaultModuleSize;
  int masterSymbolWidth = 0;
  int masterSymbolHeight = 0;

  /// Palette der genutzten Modulfarben im Format RGB (3 Byte je Farbe)
  Uint8List? palette;

  List<JabVector2d> symbolVersions = [];
  List<int> symbolEccLevels = [];
  List<int> symbolPositions = [];
  List<JabSymbol> symbols = [];
  JabBitmap? bitmap;

  JabEncode({required this.colorNumber, required this.symbolNumber});
}

/// `jab_metadata` – dekodierte Metadaten eines Symbols
class JabMetadata {
  bool defaultMode = false;
  int nc = 0;
  int maskType = 0;
  int dockedPosition = 0;
  JabVector2d sideVersion = JabVector2d(0, 0);
  JabVector2d ecl = JabVector2d(0, 0);
}

/// `jab_decoded_symbol` – Ergebnis der Dekodierung eines Symbols
class JabDecodedSymbol {
  int index = 0;
  int hostIndex = -1;
  int hostPosition = -1;
  JabVector2d sideSize = JabVector2d(0, 0);
  double moduleSize = 0;
  List<JabPoint> patternPositions =
      List.generate(4, (_) => JabPoint(0, 0));
  JabMetadata metadata = JabMetadata();
  List<JabMetadata> slaveMetadata = List.generate(4, (_) => JabMetadata());
  Uint8List? palette;
  JabData? data;
}
