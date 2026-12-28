// Quellenangaben: Zeilen, Reihenfolge, Archivlinks und die Angaben aller Tools.
import 'package:gcw_core/gcw_core.dart';
import 'package:test/test.dart';

List<String> _rows(ToolLicense license) => [
  for (final f in license.fields())
    '${f.labelKey.substring('license.'.length)}=${f.value}'
        '${f.url == null ? '' : ' <${f.url}>'}',
];

void main() {
  test('alle Angaben in fester Reihenfolge', () {
    expect(
      _rows(
        const ToolLicenseImage(
          author: 'A',
          title: 'T',
          version: '2',
          sourceUrl:
              'https://web.archive.org/web/2024/http://x.org/?u=http://y',
          year: 2006,
          month: 4,
          day: 1,
          licenseType: ToolLicenseType.freeToUse,
          licenseUrl: 'https://x.org/l',
          useType: ToolLicenseUseType.copy,
          privatePermission: ToolLicensePrivatePermission(
            medium: 'E-Mail',
            author: 'B',
            year: 2020,
            month: 3,
          ),
          customComment: 'C',
        ),
      ),
      [
        'author=A',
        'title=T (2) <http://x.org/?u=http://y>',
        'archived=Web Archive '
            '<https://web.archive.org/web/2024/http://x.org/?u=http://y>',
        'date=2006-04-01',
        'permission=E-Mail, B, 2020-03',
        'license=license.type_free_to_use <https://x.org/l>',
        'use=license.use_copy',
        'comment=C',
      ],
    );
  });

  test('fehlende Angaben fehlen', () {
    expect(
      _rows(const ToolLicenseOfflineBook(author: 'A', title: 'T', year: 2006)),
      ['author=A', 'title=T', 'date=2006'],
    );
    expect(
      _rows(
        const ToolLicenseOnlineArticle(author: '', title: 'T', sourceUrl: ''),
      ),
      ['title=T'],
    );
    expect(_rows(const ToolLicensePrivatePermission()), [
      'permission=license.permission_granted',
    ]);
  });

  test('jeder Textschlüssel hat einen englischen Text', () {
    for (final key in [
      for (final type in ToolLicenseType.values)
        if (type.isKey) type.label,
      for (final use in ToolLicenseUseType.values) use.textKey,
    ]) {
      expect(englishTexts, contains(key));
    }
  });

  test('Angaben aller Tools: Texte vorhanden, Adressen gültig', () {
    for (final tool in toolDefinitions) {
      for (final license in tool.licenses) {
        expect(englishTexts, contains(license.kindKey), reason: tool.id);
        for (final field in license.fields()) {
          expect(englishTexts, contains(field.labelKey), reason: tool.id);
          expect(field.value.trim(), isNotEmpty, reason: tool.id);
          if (field.url case final url?) {
            final uri = Uri.tryParse(url);
            expect(uri?.scheme, startsWith('http'), reason: url);
            expect(uri?.host, isNotEmpty, reason: url);
          }
        }
      }
    }
  });
}
