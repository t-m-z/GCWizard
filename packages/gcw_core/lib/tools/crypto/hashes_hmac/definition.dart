/// HMAC, ein Hash mit Schlüssel: Metadaten einer Familie (TOOL-013, EXT-015).
library;

import '../../../src/fields.dart';
import '../../../src/tool.dart';

const hashesHmacDefinition = ToolDefinition(
  id: 'hashes_hmac',
  aliases: [
    ToolAlias('hashes_md2hmac', {'member': 'md2'}),
    ToolAlias('MD2HMac_hashes_md2hmac', {'member': 'md2'}),
    ToolAlias('hashes_md4hmac', {'member': 'md4'}),
    ToolAlias('MD4HMac_hashes_md4hmac', {'member': 'md4'}),
    ToolAlias('hashes_md5hmac', {'member': 'md5'}),
    ToolAlias('MD5HMac_hashes_md5hmac', {'member': 'md5'}),
    ToolAlias('hashes_sha1hmac', {'member': 'sha1'}),
    ToolAlias('SHA1HMac_hashes_sha1hmac', {'member': 'sha1'}),
    ToolAlias('hashes_sha224hmac', {'member': 'sha224'}),
    ToolAlias('SHA224HMac_hashes_sha224hmac', {'member': 'sha224'}),
    ToolAlias('hashes_sha256hmac', {'member': 'sha256'}),
    ToolAlias('SHA256HMac_hashes_sha256hmac', {'member': 'sha256'}),
    ToolAlias('hashes_sha384hmac', {'member': 'sha384'}),
    ToolAlias('SHA384HMac_hashes_sha384hmac', {'member': 'sha384'}),
    ToolAlias('hashes_sha512hmac', {'member': 'sha512'}),
    ToolAlias('SHA512HMac_hashes_sha512hmac', {'member': 'sha512'}),
    ToolAlias('hashes_sha512_224hmac', {'member': 'sha512_224'}),
    ToolAlias('hashes_sha512.224hmac', {'member': 'sha512_224'}),
    ToolAlias('SHA512_224HMac_hashes_sha512.224hmac', {'member': 'sha512_224'}),
    ToolAlias('hashes_sha512_256hmac', {'member': 'sha512_256'}),
    ToolAlias('hashes_sha512.256hmac', {'member': 'sha512_256'}),
    ToolAlias('SHA512_256HMac_hashes_sha512.256hmac', {'member': 'sha512_256'}),
    ToolAlias('hashes_sha3_224hmac', {'member': 'sha3_224'}),
    ToolAlias('hashes_sha3.224hmac', {'member': 'sha3_224'}),
    ToolAlias('SHA3_224HMac_hashes_sha3.224hmac', {'member': 'sha3_224'}),
    ToolAlias('hashes_sha3_256hmac', {'member': 'sha3_256'}),
    ToolAlias('hashes_sha3.256hmac', {'member': 'sha3_256'}),
    ToolAlias('SHA3_256HMac_hashes_sha3.256hmac', {'member': 'sha3_256'}),
    ToolAlias('hashes_sha3_384hmac', {'member': 'sha3_384'}),
    ToolAlias('hashes_sha3.384hmac', {'member': 'sha3_384'}),
    ToolAlias('SHA3_384HMac_hashes_sha3.384hmac', {'member': 'sha3_384'}),
    ToolAlias('hashes_sha3_512hmac', {'member': 'sha3_512'}),
    ToolAlias('hashes_sha3.512hmac', {'member': 'sha3_512'}),
    ToolAlias('SHA3_512HMac_hashes_sha3.512hmac', {'member': 'sha3_512'}),
    ToolAlias('hashes_ripemd128hmac', {'member': 'ripemd128'}),
    ToolAlias('RIPEMD_128HMac_hashes_ripemd128hmac', {'member': 'ripemd128'}),
    ToolAlias('hashes_ripemd160hmac', {'member': 'ripemd160'}),
    ToolAlias('RIPEMD_160HMac_hashes_ripemd160hmac', {'member': 'ripemd160'}),
    ToolAlias('hashes_ripemd256hmac', {'member': 'ripemd256'}),
    ToolAlias('RIPEMD_256HMac_hashes_ripemd256hmac', {'member': 'ripemd256'}),
    ToolAlias('hashes_ripemd320hmac', {'member': 'ripemd320'}),
    ToolAlias('RIPEMD_320HMac_hashes_ripemd320hmac', {'member': 'ripemd320'}),
    ToolAlias('hashes_tiger192hmac', {'member': 'tiger192'}),
    ToolAlias('Tiger_192HMac_hashes_tiger192hmac', {'member': 'tiger192'}),
    ToolAlias('hashes_whirlpool512hmac', {'member': 'whirlpool512'}),
    ToolAlias('Whirlpool_512HMac_hashes_whirlpool512hmac', {
      'member': 'whirlpool512',
    }),
  ],
  titleKey: 'tool.hashes_hmac',
  category: 'crypto',
  body: FamilyBody(
    [
      Choice(
        'md2',
        'member.hashes_hmac_md2',
        keywords: ['hashes_hmac.md2.keywords'],
      ),
      Choice(
        'md4',
        'member.hashes_hmac_md4',
        keywords: ['hashes_hmac.md4.keywords'],
      ),
      Choice(
        'md5',
        'member.hashes_hmac_md5',
        keywords: ['hashes_hmac.md5.keywords'],
      ),
      Choice(
        'sha1',
        'member.hashes_hmac_sha1',
        keywords: ['hashes_hmac.sha1.keywords'],
      ),
      Choice(
        'sha224',
        'member.hashes_hmac_sha224',
        keywords: ['hashes_hmac.sha224.keywords'],
      ),
      Choice(
        'sha256',
        'member.hashes_hmac_sha256',
        keywords: ['hashes_hmac.sha256.keywords'],
      ),
      Choice(
        'sha384',
        'member.hashes_hmac_sha384',
        keywords: ['hashes_hmac.sha384.keywords'],
      ),
      Choice(
        'sha512',
        'member.hashes_hmac_sha512',
        keywords: ['hashes_hmac.sha512.keywords'],
      ),
      Choice(
        'sha512_224',
        'member.hashes_hmac_sha512_224',
        keywords: ['hashes_hmac.sha512_224.keywords'],
      ),
      Choice(
        'sha512_256',
        'member.hashes_hmac_sha512_256',
        keywords: ['hashes_hmac.sha512_256.keywords'],
      ),
      Choice(
        'sha3_224',
        'member.hashes_hmac_sha3_224',
        keywords: ['hashes_hmac.sha3_224.keywords'],
      ),
      Choice(
        'sha3_256',
        'member.hashes_hmac_sha3_256',
        keywords: ['hashes_hmac.sha3_256.keywords'],
      ),
      Choice(
        'sha3_384',
        'member.hashes_hmac_sha3_384',
        keywords: ['hashes_hmac.sha3_384.keywords'],
      ),
      Choice(
        'sha3_512',
        'member.hashes_hmac_sha3_512',
        keywords: ['hashes_hmac.sha3_512.keywords'],
      ),
      Choice(
        'ripemd128',
        'member.hashes_hmac_ripemd128',
        keywords: ['hashes_hmac.ripemd128.keywords'],
      ),
      Choice(
        'ripemd160',
        'member.hashes_hmac_ripemd160',
        keywords: ['hashes_hmac.ripemd160.keywords'],
      ),
      Choice(
        'ripemd256',
        'member.hashes_hmac_ripemd256',
        keywords: ['hashes_hmac.ripemd256.keywords'],
      ),
      Choice(
        'ripemd320',
        'member.hashes_hmac_ripemd320',
        keywords: ['hashes_hmac.ripemd320.keywords'],
      ),
      Choice(
        'tiger192',
        'member.hashes_hmac_tiger192',
        keywords: ['hashes_hmac.tiger192.keywords'],
      ),
      Choice(
        'whirlpool512',
        'member.hashes_hmac_whirlpool512',
        keywords: ['hashes_hmac.whirlpool512.keywords'],
      ),
    ],
    [
      FieldSpec(
        'input',
        'hashes_hmac.input',
        TextFieldKind(multiline: true),
        defaultValue: '',
      ),
      FieldSpec('key', 'hashes_hmac.key', TextFieldKind(), defaultValue: ''),
    ],
  ),
  keywords: ['hashes_hmac.keywords'],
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
