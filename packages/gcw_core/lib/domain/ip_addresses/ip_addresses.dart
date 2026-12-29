/// IPv4-Adressen und Netzmasken (ARC-027). Eine Adresse ist hier eine Zahl von
/// 0 bis 2^32 - 1.
library;

import '../../src/output.dart';
import '../../src/result.dart';

const _all = 0x100000000;

/// Vier Blöcke von 0 bis 255 oder dieselbe Adresse mit 32 Nullen und Einsen,
/// mit oder ohne Punkte.
Result<int> parseIpAddress(String text, String field) {
  final value = _parse(text.replaceAll(RegExp(r'\s'), ''));
  return value == null
      ? Err(AppException('error_ip_address', fields: {'field': field}))
      : Ok(value);
}

int? _parse(String text) {
  if (RegExp(r'^([01]{8}\.?){3}[01]{8}$').hasMatch(text)) {
    return int.parse(text.replaceAll('.', ''), radix: 2);
  }
  if (!RegExp(r'^\d{1,3}(\.\d{1,3}){3}$').hasMatch(text)) return null;
  final blocks = text.split('.').map(int.parse);
  return blocks.any((block) => block > 255)
      ? null
      : blocks.fold<int>(0, (value, block) => value * 256 + block);
}

/// Anzahl der gesetzten Bits, eingegeben als Zahl von 0 bis 32 oder als Maske
/// wie 255.255.255.0.
Result<int> parseSubnetMask(String text, String field) {
  final trimmed = text.trim().replaceFirst('/', '');
  final bits = RegExp(r'^\d{1,2}$').hasMatch(trimmed)
      ? int.parse(trimmed)
      : _maskBits(_parse(trimmed));
  return bits == null || bits > 32
      ? Err(AppException('error_subnet_mask', fields: {'field': field}))
      : Ok(bits);
}

/// `null`, wenn nach einer 0 noch eine 1 kommt.
int? _maskBits(int? mask) {
  for (var bits = 0; bits <= 32; bits++) {
    if (_mask(bits) == mask) return bits;
  }
  return null;
}

int _size(int bits) => BigInt.two.pow(32 - bits).toInt();

int _mask(int bits) => _all - _size(bits);

/// Bits der kleinsten Netzmaske, bei der [a] und [b] im selben Netz liegen.
int commonSubnetBits(int a, int b) {
  var bits = 32;
  while (a ~/ _size(bits) != b ~/ _size(bits)) {
    bits--;
  }
  return bits;
}

String ipAddressText(int ip) => _blocks(ip).join('.');

String _binary(int ip) =>
    _blocks(ip)
        .map((block) => block.toRadixString(2).padLeft(8, '0'))
        .join('.');

List<int> _blocks(int ip) => [
  ip ~/ 0x1000000,
  ip ~/ 0x10000 % 256,
  ip ~/ 0x100 % 256,
  ip % 256,
];

/// Klasse A bis E nach den ersten Bits.
String _networkClass(int ip) => switch (_blocks(ip).first) {
  < 128 => 'A',
  < 192 => 'B',
  < 224 => 'C',
  < 240 => 'D',
  _ => 'E',
};

/// Eigenschaften des Netzes mit [bits] Bits, in dem [ip] liegt.
SectionsOutput subnetOutput(int ip, int bits) {
  final size = _size(bits);
  final network = ip - ip % size;
  final last = network + size - 1;
  // Bei 31 Bits sind beide Adressen nutzbar (RFC 3021), bei 32 gibt es nur
  // die eine.
  final (first, end, usable) = switch (bits) {
    32 => (null, null, 0),
    31 => (network, last, 2),
    _ => (network + 1, last - 1, size - 2),
  };
  final addresses = <String, int?>{
    'ip_addresses.mask': _mask(bits),
    'ip_addresses.network': network,
    'ip_addresses.broadcast': bits == 32 ? null : last,
    'ip_addresses.first': first,
    'ip_addresses.last': end,
  };
  String suffix(String key) => switch (key) {
    'ip_addresses.mask' => ' ($bits)',
    'ip_addresses.network' => '/$bits',
    _ => '',
  };
  return SectionsOutput([
    (
      labelKey: 'ip_addresses.properties',
      output: TableOutput(
        const ['ip_addresses.property', 'ip_addresses.value'],
        [
          for (final MapEntry(:key, value: address) in addresses.entries)
            [key, address == null ? '-' : ipAddressText(address) + suffix(key)],
          ['ip_addresses.class', _networkClass(ip)],
          ['ip_addresses.total', '$size'],
          ['ip_addresses.usable', '$usable'],
        ],
        translatedColumns: const {0},
        sortTranslated: false,
      ),
    ),
    (
      labelKey: 'ip_addresses.binary',
      output: TableOutput(
        const ['ip_addresses.property', 'ip_addresses.value'],
        [
          for (final MapEntry(:key, value: address) in addresses.entries)
            if (address != null) [key, _binary(address)],
        ],
        translatedColumns: const {0},
        sortTranslated: false,
      ),
    ),
  ]);
}
