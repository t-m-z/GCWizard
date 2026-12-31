/// Den Text zu einem Hash suchen: Metadaten.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const hashesHashbreakerDefinition = ToolDefinition(
  id: 'hashes_hashbreaker',
  aliases: [ToolAlias('HashBreaker_hashes_hashbreaker')],
  titleKey: 'tool.hashes_hashbreaker',
  descriptionKey: 'hashes_hashbreaker.description',
  category: 'crypto',
  runMode: RunMode.manual,
  timeLimit: Duration(minutes: 10),
  body: FormBody([
    FieldSpec('hash', 'hashes_hashbreaker.hash', TextFieldKind()),
    FieldSpec(
      'algorithm',
      'hashes_hashbreaker.algorithm',
      ChoiceFieldKind([
        Choice('md2', 'member.hashes_md2'),
        Choice('md4', 'member.hashes_md4'),
        Choice('md5', 'member.hashes_md5'),
        Choice('sha1', 'member.hashes_sha1'),
        Choice('sha224', 'member.hashes_sha224'),
        Choice('sha256', 'member.hashes_sha256'),
        Choice('sha384', 'member.hashes_sha384'),
        Choice('sha512', 'member.hashes_sha512'),
        Choice('sha512_224', 'member.hashes_sha512_224'),
        Choice('sha512_256', 'member.hashes_sha512_256'),
        Choice('sha3_224', 'member.hashes_sha3_224'),
        Choice('sha3_256', 'member.hashes_sha3_256'),
        Choice('sha3_384', 'member.hashes_sha3_384'),
        Choice('sha3_512', 'member.hashes_sha3_512'),
        Choice('keccak128', 'member.hashes_keccak128'),
        Choice('keccak224', 'member.hashes_keccak224'),
        Choice('keccak256', 'member.hashes_keccak256'),
        Choice('keccak288', 'member.hashes_keccak288'),
        Choice('keccak384', 'member.hashes_keccak384'),
        Choice('keccak512', 'member.hashes_keccak512'),
        Choice('blake2b160', 'member.hashes_blake2b160'),
        Choice('blake2b224', 'member.hashes_blake2b224'),
        Choice('blake2b256', 'member.hashes_blake2b256'),
        Choice('blake2b384', 'member.hashes_blake2b384'),
        Choice('blake2b512', 'member.hashes_blake2b512'),
        Choice('ripemd128', 'member.hashes_ripemd128'),
        Choice('ripemd160', 'member.hashes_ripemd160'),
        Choice('ripemd256', 'member.hashes_ripemd256'),
        Choice('ripemd320', 'member.hashes_ripemd320'),
        Choice('tiger192', 'member.hashes_tiger192'),
        Choice('whirlpool512', 'member.hashes_whirlpool512'),
      ]),
      defaultValue: 'md5',
    ),
    FieldSpec('mask', 'hashes_hashbreaker.mask', TextFieldKind()),
    FieldSpec(
      'variables',
      'hashes_hashbreaker.variables',
      TextFieldKind(multiline: true),
      defaultValue: '',
    ),
  ]),
  keywords: ['hashes_hashbreaker.keywords'],
);
