/// Hash-Verfahren: Metadaten einer Familie (TOOL-013, EXT-015).
/// Mit Schlüssel: `hashes_hmac`.
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const hashesDefinition = ToolDefinition(
  id: 'hashes',
  aliases: [
    ToolAlias('MD2_hashes_md2', {'member': 'md2'}),
    ToolAlias('MD4_hashes_md4', {'member': 'md4'}),
    ToolAlias('MD5_hashes_md5', {'member': 'md5'}),
    ToolAlias('SHA1_hashes_sha1', {'member': 'sha1'}),
    ToolAlias('SHA224_hashes_sha224', {'member': 'sha224'}),
    ToolAlias('SHA256_hashes_sha256', {'member': 'sha256'}),
    ToolAlias('SHA384_hashes_sha384', {'member': 'sha384'}),
    ToolAlias('SHA512_hashes_sha512', {'member': 'sha512'}),
    ToolAlias('hashes_sha512.224', {'member': 'sha512_224'}),
    ToolAlias('SHA512_224_hashes_sha512.224', {'member': 'sha512_224'}),
    ToolAlias('hashes_sha512.256', {'member': 'sha512_256'}),
    ToolAlias('SHA512_256_hashes_sha512.256', {'member': 'sha512_256'}),
    ToolAlias('hashes_sha3.224', {'member': 'sha3_224'}),
    ToolAlias('SHA3_224_hashes_sha3.224', {'member': 'sha3_224'}),
    ToolAlias('hashes_sha3.256', {'member': 'sha3_256'}),
    ToolAlias('SHA3_256_hashes_sha3.256', {'member': 'sha3_256'}),
    ToolAlias('hashes_sha3.384', {'member': 'sha3_384'}),
    ToolAlias('SHA3_384_hashes_sha3.384', {'member': 'sha3_384'}),
    ToolAlias('hashes_sha3.512', {'member': 'sha3_512'}),
    ToolAlias('SHA3_512_hashes_sha3.512', {'member': 'sha3_512'}),
    ToolAlias('Keccak_128_hashes_keccak128', {'member': 'keccak128'}),
    ToolAlias('Keccak_224_hashes_keccak224', {'member': 'keccak224'}),
    ToolAlias('Keccak_256_hashes_keccak256', {'member': 'keccak256'}),
    ToolAlias('Keccak_288_hashes_keccak288', {'member': 'keccak288'}),
    ToolAlias('Keccak_384_hashes_keccak384', {'member': 'keccak384'}),
    ToolAlias('Keccak_512_hashes_keccak512', {'member': 'keccak512'}),
    ToolAlias('BLAKE2b_160_hashes_blake2b160', {'member': 'blake2b160'}),
    ToolAlias('BLAKE2b_224_hashes_blake2b224', {'member': 'blake2b224'}),
    ToolAlias('BLAKE2b_256_hashes_blake2b256', {'member': 'blake2b256'}),
    ToolAlias('BLAKE2b_384_hashes_blake2b384', {'member': 'blake2b384'}),
    ToolAlias('BLAKE2b_512_hashes_blake2b512', {'member': 'blake2b512'}),
    ToolAlias('RIPEMD_128_hashes_ripemd128', {'member': 'ripemd128'}),
    ToolAlias('RIPEMD_160_hashes_ripemd160', {'member': 'ripemd160'}),
    ToolAlias('RIPEMD_256_hashes_ripemd256', {'member': 'ripemd256'}),
    ToolAlias('RIPEMD_320_hashes_ripemd320', {'member': 'ripemd320'}),
    ToolAlias('Tiger_192_hashes_tiger192', {'member': 'tiger192'}),
    ToolAlias('Whirlpool_512_hashes_whirlpool512', {'member': 'whirlpool512'}),
  ],
  titleKey: 'tool.hashes',
  descriptionKey: 'hashes.description',
  category: 'crypto',
  body: FamilyBody(
    [
      Choice('md2', 'member.hashes_md2', keywords: ['hashes.md2.keywords']),
      Choice('md4', 'member.hashes_md4', keywords: ['hashes.md4.keywords']),
      Choice('md5', 'member.hashes_md5', keywords: ['hashes.md5.keywords']),
      Choice('sha1', 'member.hashes_sha1', keywords: ['hashes.sha1.keywords']),
      Choice(
        'sha224',
        'member.hashes_sha224',
        keywords: ['hashes.sha224.keywords'],
      ),
      Choice(
        'sha256',
        'member.hashes_sha256',
        keywords: ['hashes.sha256.keywords'],
      ),
      Choice(
        'sha384',
        'member.hashes_sha384',
        keywords: ['hashes.sha384.keywords'],
      ),
      Choice(
        'sha512',
        'member.hashes_sha512',
        keywords: ['hashes.sha512.keywords'],
      ),
      Choice(
        'sha512_224',
        'member.hashes_sha512_224',
        keywords: ['hashes.sha512_224.keywords'],
      ),
      Choice(
        'sha512_256',
        'member.hashes_sha512_256',
        keywords: ['hashes.sha512_256.keywords'],
      ),
      Choice(
        'sha3_224',
        'member.hashes_sha3_224',
        keywords: ['hashes.sha3_224.keywords'],
      ),
      Choice(
        'sha3_256',
        'member.hashes_sha3_256',
        keywords: ['hashes.sha3_256.keywords'],
      ),
      Choice(
        'sha3_384',
        'member.hashes_sha3_384',
        keywords: ['hashes.sha3_384.keywords'],
      ),
      Choice(
        'sha3_512',
        'member.hashes_sha3_512',
        keywords: ['hashes.sha3_512.keywords'],
      ),
      Choice(
        'keccak128',
        'member.hashes_keccak128',
        keywords: ['hashes.keccak128.keywords'],
      ),
      Choice(
        'keccak224',
        'member.hashes_keccak224',
        keywords: ['hashes.keccak224.keywords'],
      ),
      Choice(
        'keccak256',
        'member.hashes_keccak256',
        keywords: ['hashes.keccak256.keywords'],
      ),
      Choice(
        'keccak288',
        'member.hashes_keccak288',
        keywords: ['hashes.keccak288.keywords'],
      ),
      Choice(
        'keccak384',
        'member.hashes_keccak384',
        keywords: ['hashes.keccak384.keywords'],
      ),
      Choice(
        'keccak512',
        'member.hashes_keccak512',
        keywords: ['hashes.keccak512.keywords'],
      ),
      Choice(
        'blake2b160',
        'member.hashes_blake2b160',
        keywords: ['hashes.blake2b160.keywords'],
      ),
      Choice(
        'blake2b224',
        'member.hashes_blake2b224',
        keywords: ['hashes.blake2b224.keywords'],
      ),
      Choice(
        'blake2b256',
        'member.hashes_blake2b256',
        keywords: ['hashes.blake2b256.keywords'],
      ),
      Choice(
        'blake2b384',
        'member.hashes_blake2b384',
        keywords: ['hashes.blake2b384.keywords'],
      ),
      Choice(
        'blake2b512',
        'member.hashes_blake2b512',
        keywords: ['hashes.blake2b512.keywords'],
      ),
      Choice(
        'ripemd128',
        'member.hashes_ripemd128',
        keywords: ['hashes.ripemd128.keywords'],
      ),
      Choice(
        'ripemd160',
        'member.hashes_ripemd160',
        keywords: ['hashes.ripemd160.keywords'],
      ),
      Choice(
        'ripemd256',
        'member.hashes_ripemd256',
        keywords: ['hashes.ripemd256.keywords'],
      ),
      Choice(
        'ripemd320',
        'member.hashes_ripemd320',
        keywords: ['hashes.ripemd320.keywords'],
      ),
      Choice(
        'tiger192',
        'member.hashes_tiger192',
        keywords: ['hashes.tiger192.keywords'],
      ),
      Choice(
        'whirlpool512',
        'member.hashes_whirlpool512',
        keywords: ['hashes.whirlpool512.keywords'],
      ),
    ],
    [
      FieldSpec(
        'input',
        'hashes.input',
        TextFieldKind(multiline: true),
        defaultValue: '',
      ),
    ],
  ),
  keywords: ['hashes.keywords'],
  licenses: [
    ToolLicenseCodeLibrary(
      author: 'Legion of the Bouncy Castle Inc',
      title: 'Flutter Library: Pointy Castle',
      licenseType: ToolLicenseType.mit,
      licenseUrl: 'https://web.archive.org/web/20250630140019/https://github.com/bcgit/pc-dart/blob/master/LICENSE',
      sourceUrl: 'https://web.archive.org/web/20250619103609/https://github.com/bcgit/pc-dart',
    ),
  ],
);
