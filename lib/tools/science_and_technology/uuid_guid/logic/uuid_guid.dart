// UUID (Universally Unique Identifier) / GUID (Globally Unique Identifier)
//
// RFC 9562: https://www.rfc-editor.org/rfc/rfc9562.html (obsoletes RFC 4122)
// Version 2 (DCE Security): https://pubs.opengroup.org/onlinepubs/9696989899/chap5.htm

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

const UUID_GUID_ERROR_INTEGER = 'uuid_guid_error_integer';
const UUID_GUID_ERROR_TIMESTAMP = 'uuid_guid_error_timestamp';
const UUID_GUID_ERROR_CLOCKSEQUENCE = 'uuid_guid_error_clocksequence';
const UUID_GUID_ERROR_NODE = 'uuid_guid_error_node';
const UUID_GUID_ERROR_LOCALID = 'uuid_guid_error_localid';
const UUID_GUID_ERROR_NAMESPACE = 'uuid_guid_error_namespace';
const UUID_GUID_ERROR_CUSTOMDATA = 'uuid_guid_error_customdata';

/// Predefined namespaces for name based UUIDs (version 3 and 5)
const Map<String, String> UUID_GUID_NAMESPACES = {
  'DNS': '6ba7b810-9dad-11d1-80b4-00c04fd430c8',
  'URL': '6ba7b811-9dad-11d1-80b4-00c04fd430c8',
  'OID': '6ba7b812-9dad-11d1-80b4-00c04fd430c8',
  'X500': '6ba7b814-9dad-11d1-80b4-00c04fd430c8',
};

/// Local domains for version 2; the values are i18n keys
const Map<int, String> UUID_GUID_DOMAINS = {
  0: 'uuid_guid_domain_person',
  1: 'uuid_guid_domain_group',
  2: 'uuid_guid_domain_organization',
};

const UUID_GUID_MAX_CLOCKSEQUENCE = 0x3FFF;
const UUID_GUID_MAX_CLOCKSEQUENCE_V2 = 0x3F;

enum UUIDGUIDVariant { NCS, RFC9562, MICROSOFT, RESERVED }

// BigInt is used for all values with more than 32 bit, because integers are limited to 53 bit in the web version
final BigInt _MAX_VALUE = _mask(128);

// Number of 100 ns intervals between 1582-10-15 (start of the Gregorian calendar) and 1970-01-01
final BigInt _GREGORIAN_OFFSET = BigInt.parse('01b21dd213814000', radix: 16);
final BigInt _TICKS_PER_MILLISECOND = BigInt.from(10000);

final BigInt _MULTICAST_BIT = BigInt.one << 40;

BigInt _mask(int bits) => (BigInt.one << bits) - BigInt.one;

String _toHex(BigInt value, int digits) => value.toRadixString(16).padLeft(digits, '0');

class UUIDGUIDData {
  final BigInt integer;

  const UUIDGUIDData(this.integer);

  /// Extracts [length] bits. [offset] counts from the least significant bit.
  BigInt _bits(int offset, int length) => (integer >> offset) & _mask(length);

  String get hex => _toHex(integer, 32);

  String get uuid => [
        hex.substring(0, 8),
        hex.substring(8, 12),
        hex.substring(12, 16),
        hex.substring(16, 20),
        hex.substring(20),
      ].join('-');

  /// Notation of the Windows registry
  String get guid => '{' + uuid.toUpperCase() + '}';

  String get urn => 'urn:uuid:' + uuid;

  /// Memory layout of the Microsoft GUID struct: the first three fields are stored little endian
  String get guidBytes {
    var bytes = [for (var i = 0; i < 32; i += 2) hex.substring(i, i + 2)];

    return [
      ...bytes.sublist(0, 4).reversed,
      ...bytes.sublist(4, 6).reversed,
      ...bytes.sublist(6, 8).reversed,
      ...bytes.sublist(8),
    ].join(' ');
  }

  bool get isNil => integer == BigInt.zero;

  bool get isMax => integer == _MAX_VALUE;

  UUIDGUIDVariant get variant {
    var bits = _bits(61, 3).toInt();
    if (bits < 4) return UUIDGUIDVariant.NCS; // 0xx
    if (bits < 6) return UUIDGUIDVariant.RFC9562; // 10x
    if (bits == 6) return UUIDGUIDVariant.MICROSOFT; // 110
    return UUIDGUIDVariant.RESERVED; // 111
  }

  /// The version is only defined for the RFC 9562 variant
  int? get version => variant == UUIDGUIDVariant.RFC9562 ? _bits(76, 4).toInt() : null;

  // The three data blocks around version and variant
  /// 48 bit before the version
  String get dataA => _toHex(_bits(80, 48), 12);

  /// 12 bit between version and variant
  String get dataB => _toHex(_bits(64, 12), 3);

  /// 62 bit after the variant
  String get dataC => _toHex(_bits(0, 62), 16);

  bool get _hasNode => const [1, 2, 6].contains(version);

  /// Version 1, 2, 6: number of 100 ns intervals since 1582-10-15.
  /// For version 2 the lowest 32 bit are lost, i.e. the accuracy is about 7 minutes.
  BigInt? get gregorianTimestamp {
    switch (version) {
      case 1:
        return (_bits(64, 12) << 48) | (_bits(80, 16) << 32) | _bits(96, 32);
      case 2:
        return (_bits(64, 12) << 48) | (_bits(80, 16) << 32);
      case 6:
        return (_bits(80, 48) << 12) | _bits(64, 12);
      default:
        return null;
    }
  }

  /// Version 7: milliseconds since 1970-01-01
  BigInt? get unixTimestamp => version == 7 ? _bits(80, 48) : null;

  /// UTC, accuracy: milliseconds
  DateTime? get dateTime {
    var ticks = _unixTicks;
    if (ticks == null) return null;

    // % is never negative, so this rounds down for dates before 1970, too
    var milliseconds = (ticks - ticks % _TICKS_PER_MILLISECOND) ~/ _TICKS_PER_MILLISECOND;
    return DateTime.fromMillisecondsSinceEpoch(milliseconds.toInt(), isUtc: true);
  }

  BigInt? get _unixTicks {
    var gregorian = gregorianTimestamp;
    if (gregorian != null) return gregorian - _GREGORIAN_OFFSET;

    var unix = unixTimestamp;
    return unix == null ? null : unix * _TICKS_PER_MILLISECOND;
  }

  /// yyyy-MM-dd HH:mm:ss.fffffff UTC (version 7: only milliseconds)
  String? get formattedDateTime {
    var ticks = _unixTicks;
    var date = dateTime;
    if (ticks == null || date == null) return null;

    String pad(int value, [int length = 2]) => value.toString().padLeft(length, '0');

    var fraction = pad((ticks % BigInt.from(10000000)).toInt(), 7);
    if (version == 7) fraction = fraction.substring(0, 3);

    return '${pad(date.year, 4)}-${pad(date.month)}-${pad(date.day)} '
        '${pad(date.hour)}:${pad(date.minute)}:${pad(date.second)}.$fraction UTC';
  }

  /// Version 1, 6: 14 bit; version 2: 6 bit
  int? get clockSequence {
    if (!_hasNode) return null;
    return version == 2 ? _bits(56, 6).toInt() : _bits(48, 14).toInt();
  }

  /// Version 2
  int? get localDomain => version == 2 ? _bits(48, 8).toInt() : null;

  /// Version 2: e.g. POSIX UID or GID
  int? get localId => version == 2 ? _bits(96, 32).toInt() : null;

  /// Version 1, 2, 6: usually the MAC address
  String? get node {
    if (!_hasNode) return null;

    var nodeHex = _toHex(_bits(0, 48), 12);
    return [for (var i = 0; i < 12; i += 2) nodeHex.substring(i, i + 2)].join(':');
  }

  /// A set multicast bit marks a random node ID instead of a real MAC address
  bool get isRandomNode => _hasNode && (integer & _MULTICAST_BIT) != BigInt.zero;
}

/// Accepts notations with or without hyphens, with braces and as URN.
/// Returns null if the input is not a valid UUID/GUID.
UUIDGUIDData? uuidGuidDecode(String input) {
  var text = input.trim().toLowerCase();
  if (text.startsWith('urn:uuid:')) text = text.substring(9);
  if ((text.startsWith('{') && text.endsWith('}')) || (text.startsWith('(') && text.endsWith(')'))) {
    text = text.substring(1, text.length - 1);
  }
  text = text.replaceAll(RegExp(r'[\s-]'), '');

  if (!RegExp(r'^[0-9a-f]{32}$').hasMatch(text)) return null;

  return UUIDGUIDData(BigInt.parse(text, radix: 16));
}

/// Writes any 128 bit integer as UUID/GUID
UUIDGUIDData uuidGuidEncode(BigInt input) {
  if (input.isNegative || input > _MAX_VALUE) throw const FormatException(UUID_GUID_ERROR_INTEGER);

  return UUIDGUIDData(input);
}

/// Version 1: Gregorian timestamp, clock sequence and node.
/// Clock sequence and node are random if they are not given.
UUIDGUIDData uuidGuidCreateV1(DateTime dateTime, {int? clockSequence, String? node, Random? random}) {
  var ticks = _gregorianTicks(dateTime);

  return _build(
    version: 1,
    a: ((ticks & _mask(32)) << 16) | ((ticks >> 32) & _mask(16)),
    b: ticks >> 48,
    c: (_clockSequence(clockSequence, UUID_GUID_MAX_CLOCKSEQUENCE, random) << 48) | _node(node, random),
  );
}

/// Version 2: like version 1, but with a local ID and its domain
UUIDGUIDData uuidGuidCreateV2(DateTime dateTime, int localDomain, int localId,
    {int? clockSequence, String? node, Random? random}) {
  if (localId < 0 || localId > 0xFFFFFFFF) throw const FormatException(UUID_GUID_ERROR_LOCALID);

  var ticks = _gregorianTicks(dateTime);

  return _build(
    version: 2,
    a: (BigInt.from(localId) << 16) | ((ticks >> 32) & _mask(16)),
    b: ticks >> 48,
    c: (_clockSequence(clockSequence, UUID_GUID_MAX_CLOCKSEQUENCE_V2, random) << 56) |
        (BigInt.from(localDomain & 0xFF) << 48) |
        _node(node, random),
  );
}

/// Version 3: MD5 hash of namespace and name
UUIDGUIDData uuidGuidCreateV3(String namespace, String name) => _createFromName(3, MD5Digest(), namespace, name);

/// Version 4: random
UUIDGUIDData uuidGuidCreateV4({Random? random}) => _buildFromInteger(4, _randomBits(128, random));

/// Version 5: SHA-1 hash of namespace and name
UUIDGUIDData uuidGuidCreateV5(String namespace, String name) => _createFromName(5, SHA1Digest(), namespace, name);

/// Version 6: same data as version 1, but sortable by time
UUIDGUIDData uuidGuidCreateV6(DateTime dateTime, {int? clockSequence, String? node, Random? random}) {
  var ticks = _gregorianTicks(dateTime);

  return _build(
    version: 6,
    a: ticks >> 12,
    b: ticks & _mask(12),
    c: (_clockSequence(clockSequence, UUID_GUID_MAX_CLOCKSEQUENCE, random) << 48) | _node(node, random),
  );
}

/// Version 7: Unix timestamp in milliseconds and random data
UUIDGUIDData uuidGuidCreateV7(DateTime dateTime, {Random? random}) {
  var milliseconds = BigInt.from(dateTime.millisecondsSinceEpoch);
  if (milliseconds.isNegative || milliseconds > _mask(48)) throw const FormatException(UUID_GUID_ERROR_TIMESTAMP);

  return _build(version: 7, a: milliseconds, b: _randomBits(12, random), c: _randomBits(62, random));
}

/// Version 8: custom data, up to 32 hexadecimal digits. The bits of version and variant are overwritten.
/// The data is random if it is not given.
UUIDGUIDData uuidGuidCreateV8({String? customData, Random? random}) {
  var data = (customData ?? '').replaceAll(RegExp(r'[\s-]'), '');
  if (data.isEmpty) return _buildFromInteger(8, _randomBits(128, random));

  if (!RegExp(r'^[0-9A-Fa-f]{1,32}$').hasMatch(data)) throw const FormatException(UUID_GUID_ERROR_CUSTOMDATA);

  return _buildFromInteger(8, BigInt.parse(data, radix: 16));
}

/// a: 48 bit, version: 4 bit, b: 12 bit, variant: 2 bit (10), c: 62 bit
UUIDGUIDData _build({required int version, required BigInt a, required BigInt b, required BigInt c}) {
  return UUIDGUIDData((a << 80) | (BigInt.from(version) << 76) | (b << 64) | (BigInt.two << 62) | c);
}

UUIDGUIDData _buildFromInteger(int version, BigInt value) {
  return _build(version: version, a: value >> 80, b: (value >> 64) & _mask(12), c: value & _mask(62));
}

UUIDGUIDData _createFromName(int version, Digest digest, String namespace, String name) {
  var namespaceData = uuidGuidDecode(namespace);
  if (namespaceData == null) throw const FormatException(UUID_GUID_ERROR_NAMESPACE);

  var namespaceHex = namespaceData.hex;
  var data = Uint8List.fromList([
    for (var i = 0; i < 32; i += 2) int.parse(namespaceHex.substring(i, i + 2), radix: 16),
    ...utf8.encode(name),
  ]);

  // SHA-1 has 20 bytes, only the first 16 are used
  var hash = digest.process(data).take(16).fold<BigInt>(BigInt.zero, (value, byte) => (value << 8) | BigInt.from(byte));

  return _buildFromInteger(version, hash);
}

BigInt _gregorianTicks(DateTime dateTime) {
  var ticks = BigInt.from(dateTime.millisecondsSinceEpoch) * _TICKS_PER_MILLISECOND +
      BigInt.from(dateTime.microsecond * 10) +
      _GREGORIAN_OFFSET;
  if (ticks.isNegative || ticks > _mask(60)) throw const FormatException(UUID_GUID_ERROR_TIMESTAMP);

  return ticks;
}

BigInt _clockSequence(int? clockSequence, int max, Random? random) {
  if (clockSequence == null) return _randomBits(max.bitLength, random);
  if (clockSequence < 0 || clockSequence > max) throw const FormatException(UUID_GUID_ERROR_CLOCKSEQUENCE);

  return BigInt.from(clockSequence);
}

BigInt _node(String? node, Random? random) {
  var data = (node ?? '').replaceAll(RegExp(r'[\s:.-]'), '');
  if (data.isEmpty) return _randomBits(48, random) | _MULTICAST_BIT;

  if (!RegExp(r'^[0-9A-Fa-f]{12}$').hasMatch(data)) throw const FormatException(UUID_GUID_ERROR_NODE);

  return BigInt.parse(data, radix: 16);
}

BigInt _randomBits(int bits, Random? random) {
  random ??= Random.secure();

  var result = BigInt.zero;
  for (var i = 0; i < bits; i += 8) {
    result = (result << 8) | BigInt.from(random.nextInt(256));
  }
  return result & _mask(bits);
}
