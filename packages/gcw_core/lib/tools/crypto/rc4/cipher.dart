/// Schlüsselstrom von RC4.
library;

import 'dart:typed_data';

Uint8List rc4KeyStream(Uint8List key, Uint8List? iv, int length) {
  final state = [for (var i = 0; i < 256; i++) i];
  void swap(int a, int b) {
    final value = state[a];
    state[a] = state[b];
    state[b] = value;
  }

  for (var i = 0, j = 0; i < 256; i++) {
    j = (j + state[i] + key[i % key.length]) % 256;
    swap(i, j);
  }
  final stream = Uint8List(length);
  for (var n = 0, i = 0, j = 0; n < length; n++) {
    i = (i + 1) % 256;
    j = (j + state[i]) % 256;
    swap(i, j);
    stream[n] = state[(state[i] + state[j]) % 256];
  }
  return stream;
}
