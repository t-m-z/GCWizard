/// Länge einer Datei aus ihrem eigenen Aufbau. Steht danach noch etwas, ist es
/// angehängt.
library;

import 'dart:math';
import 'dart:typed_data';

/// Länge der Datei am Anfang von [bytes]. `null`, wenn der Dateityp seine Länge
/// nicht verrät, unbekannt ist oder die Datei beschädigt ist.
int? fileLength(Uint8List bytes) {
  if (bytes.length < 12) return null;
  final b = _Bytes(bytes);
  final int? length;
  try {
    length =
        switch (bytes[0]) {
          0x89 => _png(b),
          0xFF => bytes[1] == 0xD8 ? _jpeg(b) : _mp3(b),
          0x47 => _gif(b),
          0x42 => _bmp(b),
          0x50 => _zip(b),
          0x49 => _mp3(b),
          0x52 => _has(b, 0, 'RIFF') ? _riff(b) : _rar(b),
          0x37 => _sevenZip(b),
          _ => null,
        } ??
        _tar(b);
  } on FormatException {
    return null; // Datei bricht mitten im Aufbau ab
  }
  return length == null || length > bytes.length ? null : length;
}

/// Bytes mit Prüfung der Grenzen: Die fertige Web-App liest sonst einfach über
/// das Ende hinaus.
final class _Bytes {
  _Bytes(this._bytes);
  final Uint8List _bytes;

  int get length => _bytes.length;

  int operator [](int at) => at < _bytes.length
      ? _bytes[at]
      : throw const FormatException('end of file');

  String text(int from, int to) => String.fromCharCodes(_bytes, from, to);
}

/// Stellen in [bytes], an denen eine Datei mit bekannter Länge anfangen kann,
/// frühestens an der Stelle [from].
Iterable<int> possibleStarts(Uint8List data, int from) sync* {
  final bytes = _Bytes(data);
  final end = bytes.length - 12;
  for (var i = from; i < end; i++) {
    final hit = switch (bytes[i]) {
      0x89 => _has(bytes, i + 1, 'PNG'),
      0xFF =>
        bytes[i + 1] == 0xD8 ? bytes[i + 2] == 0xFF : bytes[i + 1] >= 0xE0,
      0x47 => _has(bytes, i, 'GIF8'),
      0x42 => _has(bytes, i, 'BM'),
      0x50 => _has(bytes, i, 'PK\x03\x04'),
      0x49 => _has(bytes, i, 'ID3'),
      0x52 => _has(bytes, i, 'RIFF') || _has(bytes, i, 'Rar!'),
      0x37 => _has(bytes, i, "7z\xBC\xAF'\x1C"),
      _ => false,
    };
    if (hit) yield i;
    // „ustar“ steht im TAR-Format nicht am Anfang.
    if (bytes[i] == 0x75 && i - 257 >= from && _has(bytes, i, 'ustar')) {
      yield i - 257;
    }
  }
}

bool _has(_Bytes b, int at, String sign) {
  if (at + sign.length > b.length) return false;
  for (var i = 0; i < sign.length; i++) {
    if (b[at + i] != sign.codeUnitAt(i)) return false;
  }
  return true;
}

int _le16(_Bytes b, int at) => b[at] | b[at + 1] << 8;
int _le32(_Bytes b, int at) =>
    _le16(b, at) +
    _le16(b, at + 2) * 0x10000; // auch im Browser ohne Vorzeichen
int _be32(_Bytes b, int at) =>
    (b[at] << 8 | b[at + 1]) * 0x10000 + (b[at + 2] << 8 | b[at + 3]);

/// https://www.w3.org/TR/png-3/#5Chunk-layout
int? _png(_Bytes b) {
  if (!_has(b, 1, 'PNG\r\n\x1A\n')) return null;
  var at = 8;
  while (true) {
    final end = at + 12 + _be32(b, at);
    if (_has(b, at + 4, 'IEND')) return end;
    at = end;
  }
}

/// https://www.w3.org/Graphics/JPEG/itu-t81.pdf, Anhang B
int? _jpeg(_Bytes b) {
  var at = 2;
  while (b[at] == 0xFF) {
    final marker = b[at + 1];
    if (marker == 0xFF) {
      at++; // Füllbyte
    } else if (marker == 0xD9) {
      return at + 2;
    } else if (marker == 0x01 || marker >= 0xD0 && marker <= 0xD7) {
      at += 2;
    } else {
      at += 2 + (b[at + 2] << 8 | b[at + 3]);
      // Nach „Start of Scan“ kommen Bilddaten bis zum nächsten echten Marker.
      while (marker == 0xDA &&
          (b[at] != 0xFF ||
              b[at + 1] == 0 ||
              b[at + 1] >= 0xD0 && b[at + 1] <= 0xD7)) {
        at++;
      }
    }
  }
  return null;
}

/// https://www.w3.org/Graphics/GIF/spec-gif89a.txt
int? _gif(_Bytes b) {
  if (!_has(b, 0, 'GIF87a') && !_has(b, 0, 'GIF89a')) return null;
  int colors(int flags) => flags & 0x80 == 0 ? 0 : 3 << (flags & 7) + 1;
  var at = 13 + colors(b[10]);
  while (true) {
    switch (b[at]) {
      case 0x3B:
        return at + 1;
      case 0x21:
        at += 2;
      case 0x2C:
        at += 11 + colors(b[at + 9]);
      default:
        return null;
    }
    while (b[at] != 0) {
      at += b[at] + 1;
    }
    at++;
  }
}

/// https://learn.microsoft.com/en-us/windows/win32/gdi/bitmap-storage
int? _bmp(_Bytes b) {
  if (!_has(b, 0, 'BM')) return null;
  final size = _le32(b, 2), header = _le32(b, 14);
  const headers = {12, 40, 52, 56, 64, 108, 124};
  return headers.contains(header) && _le32(b, 10) < size ? size : null;
}

int _riff(_Bytes b) {
  final size = 8 + _le32(b, 4);
  // Bei ungerader Länge folgt ein Füllbyte, das am Dateiende oft fehlt.
  return size.isOdd && size < b.length && b[size] == 0 ? size + 1 : size;
}

/// Sucht das Inhaltsverzeichnis am Ende des Archivs:
/// https://pkware.cachefly.net/webdocs/casestudies/APPNOTE.TXT, 4.3.16
int? _zip(_Bytes b) {
  if (!_has(b, 0, 'PK\x03\x04')) return null;
  for (var at = 30; at + 22 <= b.length; at++) {
    if (b[at] == 0x50 &&
        _has(b, at, 'PK\x05\x06') &&
        _le32(b, at + 12) + _le32(b, at + 16) == at) {
      return at + 22 + _le16(b, at + 20);
    }
  }
  return null;
}

/// https://github.com/ip7z/7zip/blob/main/DOC/7zFormat.txt
int? _sevenZip(_Bytes b) => _has(b, 0, "7z\xBC\xAF'\x1C\x00")
    ? 32 +
          _le32(b, 12) +
          _le32(b, 16) * 0x100000000 +
          _le32(b, 20) +
          _le32(b, 24) * 0x100000000
    : null;

/// RAR 5: https://www.rarlab.com/technote.htm. RAR 1.5 bis 4: technote.txt aus
/// WinRAR 4.
int? _rar(_Bytes b) {
  if (!_has(b, 0, 'Rar!\x1A\x07')) return null;
  if (b[6] == 0) {
    var at = 7;
    while (true) {
      final type = b[at + 2], flags = _le16(b, at + 3), size = _le16(b, at + 5);
      if (type < 0x72 || type > 0x7B || size < 7) return null;
      final data = flags & 0x8000 == 0 ? 0 : _le32(b, at + 7);
      at += size + data;
      if (type == 0x7B || at == b.length) return at;
    }
  }
  var at = 8;
  int number() {
    var value = 0, factor = 1;
    while (true) {
      final byte = b[at++];
      value += (byte & 0x7F) * factor;
      if (byte < 0x80 || factor > 0x1000000000) return value;
      factor *= 0x80;
    }
  }

  while (true) {
    at += 4; // Prüfsumme
    final size = number(), start = at;
    final type = number(), flags = number();
    if (type < 1 || type > 5) return null;
    if (flags & 1 != 0) number(); // Länge der Zusatzfelder, steckt in size
    final data = flags & 2 != 0 ? number() : 0;
    at = start + size + data;
    if (type == 5) return at;
  }
}

/// Datenraten in kbit/s: MPEG 1 mit Layer I, II, III, dann MPEG 2 mit Layer I
/// und mit Layer II und III. Quelle: ISO/IEC 11172-3 und 13818-3, 2.4.2.3
const _bitRates = [
  [32, 64, 96, 128, 160, 192, 224, 256, 288, 320, 352, 384, 416, 448],
  [32, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320, 384],
  [32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320],
  [32, 48, 56, 64, 80, 96, 112, 128, 144, 160, 176, 192, 224, 256],
  [8, 16, 24, 32, 40, 48, 56, 64, 80, 96, 112, 128, 144, 160],
];

/// Länge des Tonblocks an der Stelle [at], 0 ohne Tonblock.
int _frame(_Bytes b, int at) {
  if (at + 4 > b.length || b[at] != 0xFF || b[at + 1] < 0xE0) return 0;
  final version = b[at + 1] >> 3 & 3, layer = 4 - (b[at + 1] >> 1 & 3);
  final rate = b[at + 2] >> 4, sample = b[at + 2] >> 2 & 3;
  if (version == 1 || layer == 4 || rate == 0 || rate == 15 || sample == 3) {
    return 0;
  }
  final row = version == 3 ? layer - 1 : (layer == 1 ? 3 : 4);
  final bits = _bitRates[row][rate - 1] * 1000;
  final hertz =
      const [44100, 48000, 32000][sample] ~/ const [4, 1, 2, 1][version];
  final padding = b[at + 2] >> 1 & 1;
  if (layer == 1) return (12 * bits ~/ hertz + padding) * 4;
  return (layer == 3 && version != 3 ? 72 : 144) * bits ~/ hertz + padding;
}

/// Tonblöcke, davor und dahinter Angaben zum Titel (https://id3.org).
int? _mp3(_Bytes b) {
  var at = 0;
  final tagged = _has(b, 0, 'ID3');
  if (tagged) {
    if (b[6] | b[7] | b[8] | b[9] > 0x7F) return null;
    at = 10 + (b[6] << 21 | b[7] << 14 | b[8] << 7 | b[9]);
    if (b[5] & 0x10 != 0) at += 10; // noch einmal am Ende
    // Manche Programme lassen danach Platz.
    while (at < b.length && b[at] == 0) {
      at++;
    }
  }
  var frames = 0;
  while (true) {
    final length = _frame(b, at);
    if (length == 0) break;
    at = min(at + length, b.length);
    frames++;
  }
  // Drei Blöcke hintereinander kommen nicht zufällig zustande.
  if (frames < 3 && at < b.length) return null;
  if (_has(b, at, 'APETAGEX')) at += 32 + _le32(b, at + 12);
  if (_has(b, at, 'TAG')) at += 128;
  return at;
}

/// https://www.gnu.org/software/tar/manual/html_node/Standard.html
int? _tar(_Bytes b) {
  var at = 0;
  while (at + 512 <= b.length && _has(b, at + 257, 'ustar')) {
    final size = b.text(at + 124, at + 136).replaceAll(RegExp(r'[\x00 ]'), '');
    final bytes = size.isEmpty ? 0 : int.tryParse(size, radix: 8);
    if (bytes == null) return null;
    at += 512 + (bytes / 512).ceil() * 512;
  }
  if (at == 0) return null;
  // Das Ende sind leere Blöcke, je nach Programm zwei oder mehr.
  while (at < b.length && b[at] == 0) {
    at++;
  }
  return at;
}
