// Hashes und HMAC: Werte der alten App, geprüft gegen PHP, Python und eine
// eigene Keccak-Rechnung.
import 'package:gcw_core/all_tools.dart';
import 'package:gcw_core/domain/hashes/hashes.dart';
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

import 'support/run_tool.dart';

/// Hash von `ABC` (Werte der alten Tests).
const _abc = {
  'keccak128': 'ffc577ed66ef58d0b426fa1e8373ae70',
  'blake2b160': '4bd5cccca8d964c750542e2f144f27659cfd667d',
  'blake2b224': '6e577b4b289acc9c218b5fa56b0122eaba8d9bbff3dcb4b6289c073e',
  'blake2b256':
      '9fe8acb2641296906a8c91de51516972827e3e2aef2e2c892e5f3b1426cea920',
  'blake2b384': 'bfd5efad5187f60b33cb8ffb1e20bcc13741914dfa11a65080f538a7fbdcd1b80865e2d4e12137cafbe75ad06525ca40',
  'blake2b512': '253d75df7b1bbc7a3f98fbc975d31bf25a8f3af84a42f37f15ca326c3feab2a2647673feeb1a4746bd0c59bbfb474dd97434afd4890b00e4ee1201f8c5c9806f',
  'md2': '67c7a694b8f99396bb1946eb7950e2c4',
  'md4': '6a86685756167ca49fa5ac194f812c61',
  'md5': '902fbdd2b1df0c4f70b4a5d23525e932',
  'ripemd128': 'f1428f840d3a194eccb1b8cb7ea98f4a',
  'ripemd160': 'df62d400e51d3582d53c2d89cfeb6e10d32a3ca6',
  'ripemd256':
      'b2a837fc4b66a964abd5809333896de83b9f914d00f469e6a5d836879d32cc2e',
  'ripemd320': '6c46fb0fafd948b8477463d0eb96e1836fefc062adfc4e6a38b52bb61385eee173ce866de6c375f7',
  'sha1': '3c01bdbb26f358bab27f267924aa2c9a03fcfdb8',
  'sha224': '107c5072b799c4771f328304cfe1ebb375eb6ea7f35a3aa753836fad',
  'sha256': 'b5d4045c3f466fa91fe2cc6abe79232a1a57cdf104f7a26e716e0a1e2789df78',
  'sha384': '1e02dc92a41db610c9bcdc9b5935d1fb9be5639116f6c67e97bc1a3ac649753baba7ba021c813e1fe20c0480213ad371',
  'sha512': '397118fdac8d83ad98813c50759c85b8c47565d8268bf10da483153b747a74743a58a90e85aa9f705ce6984ffc128db567489817e4092d050d8a1cc596ddc119',
  'sha512_224': '2a2aa10c3ca33a979d6cc7d36f94425fb72a09d3d7137c8b9b5b4474',
  'sha512_256':
      '625c3e642852cb343b9b06eae14b47a7da0fd292a7be7b8a251208a65271af36',
  'sha3_224': '51e6db7cba212f1490b290e44c588e3a028c8334055c877910c3ebe6',
  'sha3_256':
      '7fb50120d9d1bc7504b4b7f1888d42ed98c0b47ab60a20bd4a2da7b2c1360efa',
  'sha3_384': '38078331baaa86dbe9b38224a0780e9661daa35b42066a804efd5215b2487b9728a19ae4940ddbcbda39b697f13ebebb',
  'sha3_512': '077aa33882b1aaf06da41c7ed3b6a40d7128dee23505ca2689c47637111c4701645fabc5ee1b9dcd039231d2d086bff9819ce2da8647432a73966494dd1a77ad',
  'keccak224': 'e751bc65acf5b088140fc76b934be15ac2caebba4d403ef60a6662a3',
  'keccak256':
      'e1629b9dda060bb30c7908346f6af189c16773fa148d3366701fbaa35d54f3c8',
  'keccak288': 'c5c7a3dd87e9a340b960e8fedf3c7741ef767c043a18116ca0a7f9e0ef5ade4aec84c2c4',
  'keccak384': 'a786995442b0677bdcde1f0187c971518a79c65b2726ed9ba0098d6227560c768258db19d9a7e2842d80dc3e50a8a630',
  'keccak512': '49a28c786e950ae7a361416c198873a40fdfd374653e396abc2c9d779c13bd786accd1d0e40374222827d6ddabc2032b698edc48e192175352340afb48e40af4',
  'tiger192': 'c7188daee93509ecce198de5a43c8db47210db7e8d8bb8dd',
  'whirlpool512': 'd6e73067f0c7f37151c283c95ff41eb4e69fbade1c8e1437a40809b2acc0b9ab0a22690e853ffe7b4a804d7238f48a4984c2e5d745ccc223420b0af5bb3dc3ed',
};

/// HMAC von `ABC` mit dem Schlüssel `abc` (Werte der alten Tests).
const _hmacAbc = {
  'md2': '5d728a928ab5cff4bdbc0a5c444cb5ce',
  'md4': '07631a6cb46fde547dc9bb543db981db',
  'md5': '14eb1aefe12f566110a492e32a910815',
  'sha1': '65407f12e70655129f1921f787d840bb862323cf',
  'sha224': '4e2f40737e2787c08db9dc00314043444e4f67746aff1f97471be38a',
  'sha256': 'f135a005a928da55166790c43fa7b18a4a82277ee8910ca72de56a2b0f0fde6a',
  'sha384': 'ccbc6e6c40bea20583ccde82255642fe8563332718c554e386df51f0ebec3e783b7f43127a8dbda3414b1d170052f89f',
  'sha512': 'ba52bef9bfa29f8a563fe365758bcb2ef5e62ae906729dfa5708e3fc2468d5608874984dce8f9a7da91e314299721c265abf608f749e364ae285531243151626',
  'sha512_224': '3a6a54b83be2671d15a6003deed7fadbc9174fcce7a7c72cc3b7f5e2',
  'sha512_256':
      'f6ad003ba2a19171e7c5103d3c991fd40ab4ad4b6fb69c044a5cf54d0c3fe538',
  'sha3_224': 'a0b6ff16b31f82f5444290c019d8932ade64c7e674095b4d03edb64c',
  'sha3_256':
      '83c0e282004c6fe46dda0fa315fb848afaee85107b3888b843dc629f638ea053',
  'sha3_384': '851bec4f15cbddb701277c68e8bb2b9d9969a38d6a60f309c257ff575c7504c3e2be2c5ec3a2d8c73a2289a8f1fad573',
  'sha3_512': '1e1b01dd4520c065b65687f2f2e2d4a8ddf4c73418ca4d488cae3141b7eb05e408c861a7d0df7f6759904ada89b3338d41eaffc1b8617a93d4505ba24e82d1ad',
  'ripemd128': 'a6c24d723a13ee63215004826d50452b',
  'ripemd160': '2c61a274d9bba24cc176b87f0d1dc8b8899bd39a',
  'ripemd256':
      '8b4e039d1c8f6bdb64709a6ec260b8dbd3019ee32c30d4b2cd2062d733e3092a',
  'ripemd320': '01bf278f97a4997d38c2e367e31cbd70238781d4a015224b9286a3ae3150738f6caf759a219bffcb',
  'tiger192': '75bc8c3bf5164a091299f3a9e9d2f47b97c6e8d744c3f041',
  'whirlpool512': 'af146523d51f512e0560a001859aa3c8424fb2023ae4a9e2ace05629b01456b3d7969cfff26db2317ee3aee14c66a2f8a6e8a3dff0365d86396c082f70483f3c',
};

Future<String> _text(String id, Map<String, Object?> values) async =>
    (await runOk(id, values) as TextOutput).value;

List<String> _members(String id) {
  final body = toolEntries.firstWhere((e) => e.id == id).definition.body;
  return [for (final m in (body as FamilyBody).members) m.id];
}

void main() {
  test('Mitglieder und Verfahren passen zusammen (EXT-037)', () {
    expect(_members('hashes'), unorderedEquals(hashNames));
    expect(_members('hashes_hmac'), unorderedEquals(hmacNames));
    expect(hashNames, hasLength(31));
    expect(hmacNames, hasLength(20));
  });

  test('Hashes wie in der alten App', () async {
    for (final MapEntry(key: member, :value) in _abc.entries) {
      expect(
        await _text('hashes', {'member': member, 'input': 'ABC'}),
        value,
        reason: member,
      );
    }
  });

  test('HMAC wie in der alten App', () async {
    for (final MapEntry(key: member, :value) in _hmacAbc.entries) {
      expect(
        await _text('hashes_hmac', {
          'member': member,
          'input': 'ABC',
          'key': 'abc',
        }),
        value,
        reason: member,
      );
    }
  });

  test('leerer Text', () async {
    expect(hashText('md5', ''), 'd41d8cd98f00b204e9800998ecf8427e');
    // pointycastle rechnet hier ohne die Sonderbehandlung falsch.
    expect(
      hashText('whirlpool512', ''),
      '19fa61d75522a4669b44e39c1d2e1726c530232130d407f89afee0964997f7a73e83be698b288febcf88e3e03c4f0757ea8964e59b63d93708b138cc42a66eb3',
    );
    expect(hmacText('md5', '', ''), '74e6f7298a9c2d168935f58c001bad88');
    expect(
      hmacText('whirlpool512', '', ''),
      '57d739903190550defa77309ff7b72406a927bbc54e8fcdc98e145fa4c36ce83a9cf1605ad01e0d1925f93ac1d12b985a26044e9fb1b9cce24301faa76eaab53',
    );
  });

  test('Umlaute als UTF-8', () {
    expect(hashText('md5', 'Grüße'), '49c5f675b49037b6044b803ac9d1a6d7');
    expect(
      hmacText('sha256', 'Grüße', 'Schlüssel'),
      '0e00b454c9ad83bc3aec77e9efee672033d81d39effcb1d35c523177cf8fa739',
    );
  });

  test('Schlüssel länger als ein Block', () {
    final key = 'x' * 200;
    expect(hmacText('md2', 'ABC', key), '8153655c9832b77597fab59f17142de4');
    expect(
      hmacText('sha3_224', 'ABC', key),
      '725362402e02d137b195fcd05b895e120186b99ab7d4227e2b7c906d',
    );
  });

  test('alte IDs führen zum richtigen Mitglied', () {
    // Je ein Beispiel für Link, Speicherschlüssel und Kurzform.
    for (final (alias, id, member) in [
      ('hashes_sha3.224', 'hashes', 'sha3_224'),
      ('hashes_sha512.224hmac', 'hashes_hmac', 'sha512_224'),
      ('SHA3_224HMac_hashes_sha3.224hmac', 'hashes_hmac', 'sha3_224'),
      ('BLAKE2b_160_hashes_blake2b160', 'hashes', 'blake2b160'),
    ]) {
      final aliases = toolEntries
          .firstWhere((e) => e.id == id)
          .definition
          .aliases;
      expect(aliases.singleWhere((a) => a.id == alias).values, {
        'member': member,
      });
    }
  });
}
