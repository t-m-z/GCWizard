/// Schlüsselstrom von Rabbit (RFC 4503), mit den Bytes in der Reihenfolge des
/// Projekts eSTREAM.
///
/// Alle Zwischenwerte bleiben unter 2^53, damit im Browser dasselbe
/// herauskommt.
library;

import 'dart:math';
import 'dart:typed_data';

const _constants = [
  0x4D34D34D, 0xD34D34D3, 0x34D34D34, 0x4D34D34D, //
  0xD34D34D3, 0x34D34D34, 0x4D34D34D, 0xD34D34D3,
];

int _rotate(int x, int bits) =>
    ((x << bits) & 0xFFFFFFFF) | (x >>> (32 - bits));

/// Quadrat von [x], obere und untere 32 Bit verknüpft.
int _g(int x) {
  final low = x & 0xFFFF, high = x >>> 16;
  final middle = ((low * low) >>> 17) + low * high;
  final upper = (middle >>> 15) + high * high;
  final lower =
      (low * low + ((2 * low * high) & 0xFFFF) * 0x10000) & 0xFFFFFFFF;
  return (upper ^ lower) & 0xFFFFFFFF;
}

final class _Rabbit {
  final state = Uint32List(8), counters = Uint32List(8);
  int carry = 0;

  void next() {
    for (var i = 0; i < 8; i++) {
      final sum = counters[i] + _constants[i] + carry;
      counters[i] = sum & 0xFFFFFFFF;
      carry = sum > 0xFFFFFFFF ? 1 : 0;
    }
    final g = [
      for (var i = 0; i < 8; i++) _g((state[i] + counters[i]) & 0xFFFFFFFF),
    ];
    for (var i = 0; i < 8; i++) {
      final a = g[(i + 7) % 8], b = g[(i + 6) % 8];
      final sum = i.isEven
          ? g[i] + _rotate(a, 16) + _rotate(b, 16)
          : g[i] + _rotate(a, 8) + b;
      state[i] = sum & 0xFFFFFFFF;
    }
  }
}

/// Wie in der alten App: Ein Schlüssel hat 16 Byte, ein Vektor 8. Kürzere werden
/// mit Nullen aufgefüllt, längere abgeschnitten.
Uint8List rabbitKeyStream(Uint8List key, Uint8List? iv, int length) {
  Uint32List words(Uint8List bytes, int count) {
    final data = ByteData(count * 4);
    for (var i = 0; i < min(bytes.length, count * 4); i++) {
      data.setUint8(i, bytes[i]);
    }
    return Uint32List.fromList([
      for (var i = 0; i < count; i++) data.getUint32(i * 4, Endian.little),
    ]);
  }

  int join(int high, int low) => (high & 0xFFFF) * 0x10000 + (low & 0xFFFF);

  final rabbit = _Rabbit();
  final k = words(key, 4);
  for (var i = 0; i < 4; i++) {
    rabbit.state[2 * i] = k[i];
    rabbit.state[2 * i + 1] = join(k[(i + 3) % 4], k[(i + 2) % 4] >>> 16);
    rabbit.counters[2 * i] = _rotate(k[(i + 2) % 4], 16);
    rabbit.counters[2 * i + 1] = join(k[i] >>> 16, k[(i + 1) % 4]);
  }
  void warmUp() {
    for (var i = 0; i < 4; i++) {
      rabbit.next();
    }
  }

  warmUp();
  for (var i = 0; i < 8; i++) {
    rabbit.counters[i] ^= rabbit.state[(i + 4) % 8];
  }

  // Die alte App rechnete ohne Vektor mit acht Nullen, wie viele Programme.
  final v = words(iv ?? Uint8List(0), 2);
  final parts = [v[0], join(v[1] >>> 16, v[0] >>> 16), v[1], join(v[1], v[0])];
  for (var i = 0; i < 8; i++) {
    rabbit.counters[i] ^= parts[i % 4];
  }
  warmUp();

  final stream = Uint8List(length);
  for (var start = 0; start < length; start += 16) {
    rabbit.next();
    final s = rabbit.state;
    for (var i = 0; i < 4; i++) {
      final word =
          s[2 * i] ^
          (s[(2 * i + 5) % 8] >>> 16) ^
          ((s[(2 * i + 3) % 8] << 16) & 0xFFFFFFFF);
      for (var byte = 0; byte < 4 && start + 4 * i + byte < length; byte++) {
        stream[start + 4 * i + byte] = (word >>> (8 * byte)) & 0xFF;
      }
    }
  }
  return stream;
}
