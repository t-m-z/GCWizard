/// Bytes einer Datei mit Prüfung der Grenzen: Die fertige Web-App liest sonst
/// einfach über das Ende hinaus.
library;

import 'dart:convert';
import 'dart:typed_data';

final class ImageBytes {
  const ImageBytes(this.data, {this.little = false});

  final Uint8List data;

  /// Niedrigstes Byte zuerst.
  final bool little;

  int get length => data.length;

  /// Zahl aus [size] Bytes ab [at]; [FormatException] hinter dem Ende.
  int number(int at, int size) {
    if (at < 0 || at + size > data.length) {
      throw const FormatException('end of file');
    }
    var value = 0;
    for (var i = 0; i < size; i++) {
      value = value * 256 + data[little ? at + size - 1 - i : at + i];
    }
    return value;
  }

  Uint8List part(int from, int to) {
    if (from < 0 || from > to || to > data.length) {
      throw const FormatException('end of file');
    }
    return Uint8List.sublistView(data, from, to);
  }

  bool has(int at, String text) {
    if (at < 0 || at + text.length > data.length) return false;
    for (var i = 0; i < text.length; i++) {
      if (data[at + i] != text.codeUnitAt(i)) return false;
    }
    return true;
  }

  /// Stelle des nächsten Nullbytes ab [at], höchstens [end].
  int zero(int at, int end) {
    for (var i = at; i < end; i++) {
      if (number(i, 1) == 0) return i;
    }
    return end;
  }
}

/// UTF-8, wenn es passt, sonst Latin-1. Nullbytes am Ende fallen weg.
String textOf(List<int> bytes) {
  var end = bytes.length;
  while (end > 0 && bytes[end - 1] == 0) {
    end--;
  }
  final text = bytes.sublist(0, end);
  try {
    return utf8.decode(text);
  } on FormatException {
    return latin1.decode(text);
  }
}
