/// Hash-Verfahren und HMAC (ARC-027). Außer `aes.dart` die einzige Datei, die
/// das Paket `pointycastle` kennt (Wrapper-Pflicht, Q4).
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

typedef _Hash = ({Digest Function() create, int? blockSize});

/// Verfahren nach ihrem Namen. `blockSize` in Byte braucht nur HMAC; ohne sie
/// gibt es für das Verfahren keinen HMAC.
final Map<String, _Hash> _hashes = {
  'md2': (create: MD2Digest.new, blockSize: 16),
  'md4': (create: MD4Digest.new, blockSize: 64),
  'md5': (create: MD5Digest.new, blockSize: 64),
  'sha1': (create: SHA1Digest.new, blockSize: 64),
  'sha224': (create: SHA224Digest.new, blockSize: 64),
  'sha256': (create: SHA256Digest.new, blockSize: 64),
  'sha384': (create: SHA384Digest.new, blockSize: 128),
  'sha512': (create: SHA512Digest.new, blockSize: 128),
  'sha512_224': (create: () => SHA512tDigest(28), blockSize: 128),
  'sha512_256': (create: () => SHA512tDigest(32), blockSize: 128),
  'sha3_224': (create: () => SHA3Digest(224), blockSize: 144),
  'sha3_256': (create: () => SHA3Digest(256), blockSize: 136),
  'sha3_384': (create: () => SHA3Digest(384), blockSize: 104),
  'sha3_512': (create: () => SHA3Digest(512), blockSize: 72),
  'keccak128': (create: () => KeccakDigest(128), blockSize: null),
  'keccak224': (create: () => KeccakDigest(224), blockSize: null),
  'keccak256': (create: () => KeccakDigest(256), blockSize: null),
  'keccak288': (create: () => KeccakDigest(288), blockSize: null),
  'keccak384': (create: () => KeccakDigest(384), blockSize: null),
  'keccak512': (create: () => KeccakDigest(512), blockSize: null),
  'blake2b160': (create: () => Blake2bDigest(digestSize: 20), blockSize: null),
  'blake2b224': (create: () => Blake2bDigest(digestSize: 28), blockSize: null),
  'blake2b256': (create: () => Blake2bDigest(digestSize: 32), blockSize: null),
  'blake2b384': (create: () => Blake2bDigest(digestSize: 48), blockSize: null),
  'blake2b512': (create: () => Blake2bDigest(digestSize: 64), blockSize: null),
  'ripemd128': (create: RIPEMD128Digest.new, blockSize: 64),
  'ripemd160': (create: RIPEMD160Digest.new, blockSize: 64),
  'ripemd256': (create: RIPEMD256Digest.new, blockSize: 64),
  'ripemd320': (create: RIPEMD320Digest.new, blockSize: 64),
  'tiger192': (create: TigerDigest.new, blockSize: 64),
  'whirlpool512': (create: WhirlpoolDigest.new, blockSize: 64),
};

/// Namen aller Verfahren.
Iterable<String> get hashNames => _hashes.keys;

/// Namen der Verfahren mit HMAC.
Iterable<String> get hmacNames =>
    _hashes.keys.where((name) => _hashes[name]!.blockSize != null);

/// Hash von [text] (als UTF-8), hexadezimal in Kleinbuchstaben.
String hashText(String name, String text) {
  final digest = _hashes[name]!.create();
  final bytes = utf8.encode(text);
  // Ohne Daten kein `update`: Whirlpool aus pointycastle 4.0.0 verzählt sich
  // bei einem Aufruf mit 0 Byte und liefert dann einen falschen Hash.
  if (bytes.isNotEmpty) digest.update(bytes, 0, bytes.length);
  final out = Uint8List(digest.digestSize);
  digest.doFinal(out, 0);
  return _hex(out);
}

/// HMAC von [text] mit [key], beide als UTF-8.
String hmacText(String name, String text, String key) {
  final (:create, :blockSize) = _hashes[name]!;
  final hmac = HMac(create(), blockSize!)..init(KeyParameter(utf8.encode(key)));
  return _hex(hmac.process(utf8.encode(text)));
}

String _hex(List<int> bytes) =>
    bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
